#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# test_vehicle_positions.sh
# Integration test for the Flask vehicle positions API (liveServer.py)
# which proxies live bus data from the PassioGo API for TXST system 5078.
# Requires: curl, jq
# Usage:   ./test_vehicle_positions.sh [BASE_URL]
# Example: ./test_vehicle_positions.sh http://localhost:5001
# ─────────────────────────────────────────────────────────────

BASE_URL="${1:-http://localhost:5001}"
PASS=0
FAIL=0

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

pass() { echo -e "${GREEN}  ✔ PASS${NC}  $1"; ((PASS++)); }
fail() { echo -e "${RED}  ✗ FAIL${NC}  $1"; ((FAIL++)); }
info() { echo -e "${YELLOW}  ─${NC} $1"; }

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  vehicle positions — Integration Test"
echo "  Flask server (PassioGo / TXST system 5078)"
echo "  $BASE_URL"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ════════════════════════════════════════════════════
# TEST 1 — Health check: GET /
# ════════════════════════════════════════════════════
info "GET / — health check..."
HEALTH_RESPONSE=$(curl --silent --write-out "HTTPSTATUS:%{http_code}" \
  --max-time 10 "$BASE_URL/")
HEALTH_BODY=$(echo "$HEALTH_RESPONSE" | sed -e 's/HTTPSTATUS:.*//g')
HEALTH_STATUS=$(echo "$HEALTH_RESPONSE" | tr -d '\n' | sed -e 's/.*HTTPSTATUS://')

if [ "$HEALTH_STATUS" -eq 200 ]; then
  pass "GET /  →  HTTP 200 OK"
else
  fail "GET /  →  Expected HTTP 200, got $HEALTH_STATUS — is liveServer.py running?"
  echo "  Start with: python liveServer.py"
  exit 1
fi

if echo "$HEALTH_BODY" | jq empty 2>/dev/null; then
  pass "Health response is valid JSON"
else
  fail "Health response is not valid JSON"
  exit 1
fi

SERVICE=$(echo "$HEALTH_BODY" | jq -r '.service')
STATUS=$(echo "$HEALTH_BODY" | jq -r '.status')
[ "$STATUS" = "running" ] && pass "Service status is \"running\"" || fail "Expected \"running\", got \"$STATUS\""
[ -n "$SERVICE" ] && pass "Service name present (\"$SERVICE\")" || fail "Missing .service"
[ "$(echo "$HEALTH_BODY" | jq '.endpoints | type == "array"')" = "true" ] \
  && pass ".endpoints array present" || fail "Missing .endpoints array"

# ════════════════════════════════════════════════════
# TEST 2 — Active vehicles: GET /vehicles/active
# ════════════════════════════════════════════════════
echo ""
info "GET /vehicles/active — fetching live bus positions..."
HTTP_RESPONSE=$(curl --silent --write-out "HTTPSTATUS:%{http_code}" \
  --max-time 15 "$BASE_URL/vehicles/active")
HTTP_BODY=$(echo "$HTTP_RESPONSE" | sed -e 's/HTTPSTATUS:.*//g')
HTTP_STATUS=$(echo "$HTTP_RESPONSE" | tr -d '\n' | sed -e 's/.*HTTPSTATUS://')

if [ "$HTTP_STATUS" -eq 200 ]; then
  pass "GET /vehicles/active  →  HTTP 200 OK"
else
  fail "Expected HTTP 200, got $HTTP_STATUS"
  [ "$HTTP_STATUS" -eq 503 ] && info "503 — PassioGo upstream may be unavailable"
  exit 1
fi

if echo "$HTTP_BODY" | jq empty 2>/dev/null; then
  pass "Response is valid JSON"
else
  fail "Response is not valid JSON"
  exit 1
fi

# ── Top-level shape ───────────────────────────────────────────
for field in "vehicles" "count" "lastUpdated"; do
  [ "$(echo "$HTTP_BODY" | jq "has(\"$field\")")" = "true" ] \
    && pass "Response has .$field" || fail "Response missing .$field"
done

[ "$(echo "$HTTP_BODY" | jq '.vehicles | type == "array"')" = "true" ] \
  && pass ".vehicles is an array" || fail ".vehicles is not an array"

COUNT=$(echo "$HTTP_BODY" | jq '.count')
ACTUAL=$(echo "$HTTP_BODY" | jq '.vehicles | length')
[ "$COUNT" -eq "$ACTUAL" ] \
  && pass ".count ($COUNT) matches .vehicles length" \
  || fail ".count ($COUNT) does not match .vehicles length ($ACTUAL)"

LAST_UPDATED=$(echo "$HTTP_BODY" | jq -r '.lastUpdated')
if echo "$LAST_UPDATED" | grep -qE '^[0-9]{1,2}:[0-9]{2}:[0-9]{2}$'; then
  pass ".lastUpdated is a valid time string (\"$LAST_UPDATED\")"
else
  fail ".lastUpdated wrong format (got \"$LAST_UPDATED\", expected HH:MM:SS)"
fi

# ── Per-vehicle field validation ──────────────────────────────
echo ""
if [ "$COUNT" -gt 0 ]; then
  info "$COUNT active vehicle(s) — validating fields on first vehicle..."
  V=$(echo "$HTTP_BODY" | jq '.vehicles[0]')

  check_field() {
    local label="$1" jq_expr="$2" val
    val=$(echo "$V" | jq "$jq_expr" 2>/dev/null)
    if [ -n "$val" ] && [ "$val" != "null" ]; then
      pass "Vehicle has $label (= $val)"
    else
      fail "Vehicle missing $label"
    fi
  }

  check_field ".vehicle_id"   '.vehicle_id | strings'
  check_field ".vehicle_name" '.vehicle_name | strings'
  check_field ".route_id"     '.route_id | strings'
  check_field ".route_name"   '.route_name | strings'
  check_field ".latitude"     '.latitude | numbers'
  check_field ".longitude"    '.longitude | numbers'
  check_field ".heading"      '.heading | numbers'
  check_field ".status"       '.status | strings'
  check_field ".timestamp"    '.timestamp | strings'
  check_field ".color"        '.color | strings'

  # active_only=True must filter to IN_SERVICE only
  VSTATUS=$(echo "$V" | jq -r '.status')
  [ "$VSTATUS" = "IN_SERVICE" ] \
    && pass "Vehicle status is IN_SERVICE (active_only filter working)" \
    || fail "Expected IN_SERVICE on /vehicles/active, got \"$VSTATUS\""

  # coordinates must be near San Marcos, TX
  VLAT=$(echo "$V" | jq '.latitude')
  VLON=$(echo "$V" | jq '.longitude')
  LAT_OK=$(echo "$VLAT >= 29.7 && $VLAT <= 30.1" | bc -l 2>/dev/null)
  LON_OK=$(echo "$VLON >= -98.1 && $VLON <= -97.7" | bc -l 2>/dev/null)
  if [ "$LAT_OK" = "1" ] && [ "$LON_OK" = "1" ]; then
    pass "Coordinates within San Marcos, TX bounding box (lat=$VLAT, lon=$VLON)"
  else
    fail "Coordinates outside expected area — lat=$VLAT lon=$VLON"
  fi

  # heading 0–360
  VHEADING=$(echo "$V" | jq '.heading')
  [ "$(echo "$VHEADING >= 0 && $VHEADING <= 360" | bc -l 2>/dev/null)" = "1" ] \
    && pass "Heading within 0–360° (= $VHEADING°)" \
    || fail "Heading out of range: $VHEADING"

  # color must be 6-char hex
  VCOLOR=$(echo "$V" | jq -r '.color')
  if echo "$VCOLOR" | grep -qE '^[0-9A-Fa-f]{6}$'; then
    pass "Route color is valid 6-char hex (\"$VCOLOR\")"
  else
    fail "Route color is not valid hex (got \"$VCOLOR\")"
  fi

  # all vehicles must be IN_SERVICE
  echo ""
  NOT_ACTIVE=$(echo "$HTTP_BODY" | jq '[.vehicles[] | select(.status != "IN_SERVICE")] | length')
  [ "$NOT_ACTIVE" -eq 0 ] \
    && pass "All $COUNT vehicles have status IN_SERVICE" \
    || fail "$NOT_ACTIVE vehicle(s) have unexpected status on /vehicles/active"
else
  info "No active vehicles right now — vehicle field checks skipped"
  info "(Run during shuttle operating hours to fully validate)"
  pass "Empty vehicles array with count=0 is valid outside service hours"
fi

# ── Summary ───────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  Results:  ${GREEN}$PASS passed${NC}  |  ${RED}$FAIL failed${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0
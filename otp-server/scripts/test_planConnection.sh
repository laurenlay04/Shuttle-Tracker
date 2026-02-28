#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# test_plan_connection.sh
# Integration test for the OTP2 planConnection GraphQL query.
# Tests a trip between two known Bobcat Shuttle stops.
# Requires: curl, jq
# Usage:   ./test_plan_connection.sh [BASE_URL]
# Example: ./test_plan_connection.sh http://localhost:8080
# ─────────────────────────────────────────────────────────────

BASE_URL="${1:-http://localhost:8080}"
ENDPOINT="$BASE_URL/otp/routers/default/index/graphql"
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
echo "  planConnection — Integration Test"
echo "  $ENDPOINT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ── Query ────────────────────────────────────────────────────
# Origin:      LBJ Student Center (29.8895, -97.9449)
# Destination: Bobcat Village     (29.8943, -97.9209)
QUERY='{
  "query": "{ planConnection(origin: {location: {coordinate: {latitude: 29.8895, longitude: -97.9449}}}, destination: {location: {coordinate: {latitude: 29.8943, longitude: -97.9209}}}, first: 3) { edges { node { duration numberOfTransfers start { scheduledTime } end { scheduledTime } legs { mode distance duration from { name lat lon } to { name lat lon } route { gtfsId shortName color textColor } legGeometry { points length } } } } } }"
}'

# ── HTTP Request ─────────────────────────────────────────────
info "Sending planConnection query..."
HTTP_RESPONSE=$(curl --silent --write-out "HTTPSTATUS:%{http_code}" \
  --max-time 15 \
  -X POST "$ENDPOINT" \
  -H "Content-Type: application/json" \
  -d "$QUERY")

HTTP_BODY=$(echo "$HTTP_RESPONSE" | sed -e 's/HTTPSTATUS:.*//g')
HTTP_STATUS=$(echo "$HTTP_RESPONSE" | tr -d '\n' | sed -e 's/.*HTTPSTATUS://')

# ── HTTP + JSON ───────────────────────────────────────────────
if [ "$HTTP_STATUS" -eq 200 ]; then
  pass "HTTP 200 OK"
else
  fail "Expected HTTP 200, got $HTTP_STATUS"
  echo "$HTTP_BODY"
  exit 1
fi

if echo "$HTTP_BODY" | jq empty 2>/dev/null; then
  pass "Response is valid JSON"
else
  fail "Response is not valid JSON"
  exit 1
fi

ERRORS=$(echo "$HTTP_BODY" | jq '.errors // empty')
if [ -z "$ERRORS" ]; then
  pass "No GraphQL errors"
else
  fail "GraphQL errors present: $ERRORS"
  exit 1
fi

# ── Top-level shape ───────────────────────────────────────────
HAS_DATA=$(echo "$HTTP_BODY" | jq 'has("data")')
[ "$HAS_DATA" = "true" ] && pass "Response has .data" || fail "Missing .data"

HAS_PLAN=$(echo "$HTTP_BODY" | jq 'has("data") and (.data | has("planConnection"))')
[ "$HAS_PLAN" = "true" ] && pass "Response has .data.planConnection" || fail "Missing .data.planConnection"

HAS_EDGES=$(echo "$HTTP_BODY" | jq '.data.planConnection | has("edges")')
[ "$HAS_EDGES" = "true" ] && pass ".planConnection has .edges array" || fail "Missing .data.planConnection.edges"

EDGE_COUNT=$(echo "$HTTP_BODY" | jq '.data.planConnection.edges | length')
if [ "$EDGE_COUNT" -gt 0 ]; then
  pass "Got $EDGE_COUNT itinerary/itineraries"
else
  fail "No itineraries returned"
  exit 1
fi

# ── Itinerary fields ──────────────────────────────────────────
ITINERARY=$(echo "$HTTP_BODY" | jq '.data.planConnection.edges[0].node')

check_field() {
  local label="$1" jq_expr="$2" val
  val=$(echo "$ITINERARY" | jq "$jq_expr" 2>/dev/null)
  if [ -n "$val" ] && [ "$val" != "null" ]; then
    pass "Itinerary has $label (= $val)"
  else
    fail "Itinerary missing $label"
  fi
}

check_field ".duration"            '.duration | numbers'
check_field ".numberOfTransfers"   '.numberOfTransfers | numbers'
check_field ".start.scheduledTime" '.start.scheduledTime'
check_field ".end.scheduledTime"   '.end.scheduledTime'
check_field ".legs array"          '(.legs | length) | select(. > 0)'

# ── Leg fields ────────────────────────────────────────────────
LEG=$(echo "$HTTP_BODY" | jq '.data.planConnection.edges[0].node.legs[0]')

check_leg_field() {
  local label="$1" jq_expr="$2" val
  val=$(echo "$LEG" | jq "$jq_expr" 2>/dev/null)
  if [ -n "$val" ] && [ "$val" != "null" ]; then
    pass "Leg[0] has $label (= $val)"
  else
    fail "Leg[0] missing $label"
  fi
}

check_leg_field ".mode"               '.mode | strings'
check_leg_field ".distance"           '.distance | numbers'
check_leg_field ".duration"           '.duration | numbers'
check_leg_field ".from.name"          '.from.name | strings'
check_leg_field ".from.lat"           '.from.lat | numbers'
check_leg_field ".from.lon"           '.from.lon | numbers'
check_leg_field ".to.name"            '.to.name | strings'
check_leg_field ".legGeometry.points" '.legGeometry.points | strings'
check_leg_field ".legGeometry.length" '.legGeometry.length | numbers'

# ── Mode values ───────────────────────────────────────────────
UNEXPECTED_MODE=false
while IFS= read -r mode; do
  if [ "$mode" != "WALK" ] && [ "$mode" != "BUS" ]; then
    fail "Unexpected mode: '$mode' (feed is BUS-only)"
    UNEXPECTED_MODE=true
  fi
done <<< "$(echo "$HTTP_BODY" | jq -r '[.data.planConnection.edges[].node.legs[].mode] | unique | .[]')"
[ "$UNEXPECTED_MODE" = false ] && pass "All leg modes are WALK or BUS"

# ── BUS leg route fields ──────────────────────────────────────
BUS_LEG=$(echo "$HTTP_BODY" | jq 'first(.data.planConnection.edges[].node.legs[] | select(.mode == "BUS")) // empty')
if [ -n "$BUS_LEG" ] && [ "$BUS_LEG" != "null" ]; then
  for field in ".route.gtfsId" ".route.shortName" ".route.color" ".route.textColor"; do
    val=$(echo "$BUS_LEG" | jq "$field" 2>/dev/null)
    if [ -n "$val" ] && [ "$val" != "null" ]; then
      pass "BUS leg has $field (= $val)"
    else
      fail "BUS leg missing $field"
    fi
  done
  GTFS_ID=$(echo "$BUS_LEG" | jq -r '.route.gtfsId')
  if echo "$GTFS_ID" | grep -q ":"; then
    pass "route.gtfsId contains feedId prefix (\"$GTFS_ID\")"
  else
    fail "route.gtfsId missing feedId prefix — got \"$GTFS_ID\""
  fi
else
  info "No BUS leg in first itinerary — skipping route field checks"
fi

# ── Summary ───────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  Results:  ${GREEN}$PASS passed${NC}  |  ${RED}$FAIL failed${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0
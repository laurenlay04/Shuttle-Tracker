#!/usr/bin/env bash
# test_vehicle_positions.sh
# Integration test for the Flask vehicle positions API (liveServer.py)
# Requires: curl, jq
# Usage: ./test_vehicle_positions.sh [BASE_URL]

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

# ── TEST 1: GET / health check ────────────────────────────────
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

STATUS=$(echo "$HEALTH_BODY" | jq -r '.status')
[ "$STATUS" = "running" ] && pass "Service status is \"running\"" || fail "Expected \"running\", got \"$STATUS\""

# ── TEST 2: GET /vehicles/active ──────────────────────────────
echo ""
info "GET /vehicles/active..."
HTTP_RESPONSE=$(curl --silent --write-out "HTTPSTATUS:%{http_code}" \
  --max-time 15 "$BASE_URL/vehicles/active")
HTTP_BODY=$(echo "$HTTP_RESPONSE" | sed -e 's/HTTPSTATUS:.*//g')
HTTP_STATUS=$(echo "$HTTP_RESPONSE" | tr -d '\n' | sed -e 's/.*HTTPSTATUS://')

if [ "$HTTP_STATUS" -eq 200 ]; then
  pass "GET /vehicles/active  →  HTTP 200 OK"
else
  fail "Expected HTTP 200, got $HTTP_STATUS"
  [ "$HTTP_STATUS" -eq 503 ] && info "503 — PassioGo upstream may be down"
  exit 1
fi

if echo "$HTTP_BODY" | jq empty 2>/dev/null; then
  pass "Response is valid JSON"
else
  fail "Response is not valid JSON"
  exit 1
fi

for field in "vehicles" "count" "lastUpdated"; do
  HAS=$(echo "$HTTP_BODY" | jq "has(\"$field\")")
  [ "$HAS" = "true" ] && pass "Response has .$field" || fail "Response missing .$field"
done

COUNT=$(echo "$HTTP_BODY" | jq '.count')
info "$COUNT active vehicle(s) reported"

# TODO: add per-vehicle field checks
# TODO: add coordinate bounding box check
# TODO: add IN_SERVICE status check

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  Results:  ${GREEN}$PASS passed${NC}  |  ${RED}$FAIL failed${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0
#!/usr/bin/env bash
# test_nearest_stops.sh
# Integration test for the OTP2 nearest stops GraphQL query.
# Requires: curl, jq
# Usage: ./test_nearest_stops.sh [BASE_URL]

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
echo "  nearest stops — Integration Test"
echo "  $ENDPOINT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 300m radius around LBJ Student Center — should return LBJ Bay 1 & 2
QUERY='{
  "query": "{ nearest(lat: 29.8895, lon: -97.9449, maxDistance: 300, filterByPlaceTypes: [STOP]) { edges { distance node { place { __typename ... on Stop { gtfsId name lat lon code vehicleMode } } } } } }"
}'

info "Sending nearest stops query (300m radius around LBJ Student Center)..."
HTTP_RESPONSE=$(curl --silent --write-out "HTTPSTATUS:%{http_code}" \
  --max-time 15 \
  -X POST "$ENDPOINT" \
  -H "Content-Type: application/json" \
  -d "$QUERY")

HTTP_BODY=$(echo "$HTTP_RESPONSE" | sed -e 's/HTTPSTATUS:.*//g')
HTTP_STATUS=$(echo "$HTTP_RESPONSE" | tr -d '\n' | sed -e 's/.*HTTPSTATUS://')

if [ "$HTTP_STATUS" -eq 200 ]; then
  pass "HTTP 200 OK"
else
  fail "Expected HTTP 200, got $HTTP_STATUS"
  exit 1
fi

if echo "$HTTP_BODY" | jq empty 2>/dev/null; then
  pass "Response is valid JSON"
else
  fail "Response is not valid JSON"
  exit 1
fi

ERRORS=$(echo "$HTTP_BODY" | jq '.errors // empty')
[ -z "$ERRORS" ] && pass "No GraphQL errors" || { fail "GraphQL errors: $ERRORS"; exit 1; }

HAS_DATA=$(echo "$HTTP_BODY" | jq 'has("data")')
[ "$HAS_DATA" = "true" ] && pass "Response has .data" || fail "Missing .data"

EDGE_COUNT=$(echo "$HTTP_BODY" | jq '.data.nearest.edges | length')
if [ "$EDGE_COUNT" -gt 0 ]; then
  pass "Got $EDGE_COUNT stop(s) within 300m"
else
  fail "No stops returned within 300m of LBJ Student Center"
  exit 1
fi

# TODO: add __typename check
# TODO: add StopPlace field checks
# TODO: add distance radius check
# TODO: add vehicleMode BUS check

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  Results:  ${GREEN}$PASS passed${NC}  |  ${RED}$FAIL failed${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0
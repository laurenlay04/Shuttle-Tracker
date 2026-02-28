#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
# test_nearest_stops.sh
# Integration test for the OTP2 nearest stops GraphQL query.
# Queries stops near LBJ Student Center and verifies response.
# Requires: curl, jq
# Usage:   ./test_nearest_stops.sh [BASE_URL]
# Example: ./test_nearest_stops.sh http://localhost:8080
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
echo "  nearest stops — Integration Test"
echo "  $ENDPOINT"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ── Query ────────────────────────────────────────────────────
# 300m radius around LBJ Student Center — should return LBJ Bay 1 & 2
QUERY='{
  "query": "{ nearest(lat: 29.8895, lon: -97.9449, maxDistance: 300, filterByPlaceTypes: [STOP]) { edges { distance node { place { __typename ... on Stop { gtfsId name lat lon code vehicleMode } } } } } }"
}'

# ── HTTP Request ─────────────────────────────────────────────
info "Sending nearest stops query (300m radius around LBJ Student Center)..."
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
[ -z "$ERRORS" ] && pass "No GraphQL errors" || { fail "GraphQL errors: $ERRORS"; exit 1; }

# ── Top-level shape ───────────────────────────────────────────
[ "$(echo "$HTTP_BODY" | jq 'has("data")')" = "true" ] \
  && pass "Response has .data" || fail "Missing .data"
[ "$(echo "$HTTP_BODY" | jq '.data | has("nearest")')" = "true" ] \
  && pass "Response has .data.nearest" || fail "Missing .data.nearest"
[ "$(echo "$HTTP_BODY" | jq '.data.nearest | has("edges")')" = "true" ] \
  && pass ".nearest has .edges array" || fail "Missing .data.nearest.edges"

EDGE_COUNT=$(echo "$HTTP_BODY" | jq '.data.nearest.edges | length')
if [ "$EDGE_COUNT" -gt 0 ]; then
  pass "Got $EDGE_COUNT stop(s) within 300m"
else
  fail "No stops returned within 300m of LBJ Student Center"
  exit 1
fi

# ── NearestEdge fields ────────────────────────────────────────
EDGE=$(echo "$HTTP_BODY" | jq '.data.nearest.edges[0]')
DISTANCE=$(echo "$EDGE" | jq '.distance | numbers')
[ -n "$DISTANCE" ] && pass "Edge[0] has .distance (= $DISTANCE metres)" || fail "Edge[0] missing .distance"
[ "$(echo "$EDGE" | jq 'has("node")')" = "true" ] && pass "Edge[0] has .node" || fail "Edge[0] missing .node"
[ "$(echo "$EDGE" | jq '.node | has("place")')" = "true" ] && pass "Edge[0].node has .place" || fail "Edge[0].node missing .place"

# ── __typename fragment check ─────────────────────────────────
TYPENAME=$(echo "$HTTP_BODY" | jq -r '.data.nearest.edges[0].node.place.__typename')
if [ -n "$TYPENAME" ] && [ "$TYPENAME" != "null" ]; then
  pass "place.__typename is present (= \"$TYPENAME\")"
else
  fail "place.__typename missing — needed to handle ... on Stop fragment"
fi

STOP_COUNT=$(echo "$HTTP_BODY" | jq '[.data.nearest.edges[] | select(.node.place.__typename == "Stop")] | length')
if [ "$STOP_COUNT" -gt 0 ]; then
  pass "$STOP_COUNT Stop result(s) with __typename == \"Stop\""
else
  fail "No results with __typename == \"Stop\""
  exit 1
fi

# ── StopPlace fields ──────────────────────────────────────────
STOP=$(echo "$HTTP_BODY" | jq 'first(.data.nearest.edges[] | select(.node.place.__typename == "Stop")).node.place')

check_stop_field() {
  local label="$1" jq_expr="$2" val
  val=$(echo "$STOP" | jq "$jq_expr" 2>/dev/null)
  if [ -n "$val" ] && [ "$val" != "null" ]; then
    pass "Stop has $label (= $val)"
  else
    fail "Stop missing $label"
  fi
}

check_stop_field ".gtfsId"      '.gtfsId | strings'
check_stop_field ".name"        '.name | strings'
check_stop_field ".lat"         '.lat | numbers'
check_stop_field ".lon"         '.lon | numbers'
check_stop_field ".vehicleMode" '.vehicleMode | strings'

# gtfsId must contain feedId prefix
STOP_GTFS=$(echo "$STOP" | jq -r '.gtfsId')
if echo "$STOP_GTFS" | grep -q ":"; then
  pass "stop.gtfsId contains feedId prefix (\"$STOP_GTFS\")"
else
  fail "stop.gtfsId missing feedId prefix — got \"$STOP_GTFS\""
fi

# code is blank in this feed — should be null
STOP_CODE=$(echo "$STOP" | jq '.code')
if [ "$STOP_CODE" = "null" ] || [ -z "$STOP_CODE" ]; then
  pass "stop.code is null (expected — stop_code blank in this feed)"
else
  info "stop.code has a value: $STOP_CODE (feed may have been updated)"
fi

# vehicleMode must be BUS
STOP_MODE=$(echo "$STOP" | jq -r '.vehicleMode')
[ "$STOP_MODE" = "BUS" ] && pass "stop.vehicleMode is BUS" || fail "Expected BUS, got \"$STOP_MODE\""

# distance must be within requested radius
DIST_VAL=$(echo "$HTTP_BODY" | jq '.data.nearest.edges[0].distance')
if [ "$(echo "$DIST_VAL <= 300" | bc -l 2>/dev/null)" = "1" ]; then
  pass "Nearest stop within 300m radius (distance = ${DIST_VAL}m)"
else
  fail "Stop distance ${DIST_VAL}m exceeds requested 300m radius"
fi

# ── Summary ───────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "  Results:  ${GREEN}$PASS passed${NC}  |  ${RED}$FAIL failed${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0
#!/usr/bin/env bash
# test_nearest_stops.sh
# Integration test for the OTP2 nearest stops GraphQL query.
# Requires: curl, jq
# Usage: ./test_nearest_stops.sh [BASE_URL]

BASE_URL="${1:-http://localhost:8080}"
ENDPOINT="$BASE_URL/otp/routers/default/index/graphql"
PASS=0
FAIL=0

pass() { echo "  PASS  $1"; ((PASS++)); }
fail() { echo "  FAIL  $1"; ((FAIL++)); }

echo ""
echo "nearest stops — Integration Test"
echo "$ENDPOINT"
echo ""

# TODO: add query
# TODO: add HTTP request
# TODO: add __typename fragment checks
# TODO: add StopPlace field checks

echo "Results: $PASS passed | $FAIL failed"
if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0





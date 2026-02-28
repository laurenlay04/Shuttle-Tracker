#!/usr/bin/env bash
# test_vehicle_positions.sh
# Integration test for the Flask vehicle positions API (liveServer.py)
# Requires: curl, jq
# Usage: ./test_vehicle_positions.sh [BASE_URL]

BASE_URL="${1:-http://localhost:5001}"
PASS=0
FAIL=0

pass() { echo "  PASS  $1"; ((PASS++)); }
fail() { echo "  FAIL  $1"; ((FAIL++)); }

echo ""
echo "vehicle positions — Integration Test"
echo "Flask server (PassioGo / TXST system 5078)"
echo "$BASE_URL"
echo ""

# TODO: test GET / health check
# TODO: test GET /vehicles/active
# TODO: add vehicle field checks

echo "Results: $PASS passed | $FAIL failed"
if [ "$FAIL" -gt 0 ]; then exit 1; fi
exit 0





#!/bin/bash

# Test script for your real API endpoint
echo "=== Testing Real API Endpoint ==="

# Configure for your API
export EXTERNAL_API_BASE=""

# Your auth token (pass this with each request)
YOUR_TOKEN=""

# The actual endpoint path (no need to configure this)
ENDPOINT_PATH=""

# JSON payload for POST request
JSON_DATA='{
	"branchCode": 5001,
	"accountType": 1112,
	"customerNumber": 33203,
	"runNumber": 1,
	"checkDigit": 0,
	"machineIp": "",
	"loginUserId": "ZA02443",
	"currentDate": "2022-10-04",
	"internalMultipleAccountTypes": "2060",
	"internalAccountRunNumber": 1
}'

echo "Configuration:"
./scripts/simple-proxy.sh config

echo ""
echo "Starting proxy with your configuration..."
./scripts/simple-proxy.sh start

echo ""
echo "Setting up chaos proxy..."
./scripts/simple-proxy.sh setup

echo ""
echo "=== Testing POST Request ==="

echo "1. Test direct API call:"
echo "curl --request POST \\"
echo "  --url \"$EXTERNAL_API_BASE/$ENDPOINT_PATH\" \\"
echo "  --header \"Authorization: Bearer $YOUR_TOKEN\" \\"
echo "  --header \"Content-Type: application/json\" \\"
echo "  --data '$JSON_DATA'"

echo ""
echo "2. Test via proxy (no chaos):"
echo "curl --request POST \\"
echo "  --url \"http://localhost:8090/$ENDPOINT_PATH\" \\"
echo "  --header \"Authorization: Bearer $YOUR_TOKEN\" \\"
echo "  --header \"Content-Type: application/json\" \\"
echo "  --data '$JSON_DATA'"

echo ""
echo "3. Test via chaos proxy:"
echo "curl --request POST \\"
echo "  --url \"http://localhost:8091/$ENDPOINT_PATH\" \\"
echo "  --header \"Authorization: Bearer $YOUR_TOKEN\" \\"
echo "  --header \"Content-Type: application/json\" \\"
echo "  --data '$JSON_DATA'"

echo ""
echo "=== Chaos Testing ==="
echo "Add 2 second latency:"
echo "./scripts/simple-proxy.sh chaos latency 2000"

echo ""
echo "Test with latency:"
echo "curl --request POST \\"
echo "  --url \"http://localhost:8091/$ENDPOINT_PATH\" \\"
echo "  --header \"Authorization: Bearer $YOUR_TOKEN\" \\"
echo "  --header \"Content-Type: application/json\" \\"
echo "  --data '$JSON_DATA'"

echo ""
echo "Clear chaos:"
echo "./scripts/simple-proxy.sh clear"

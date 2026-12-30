#!/usr/bin/env bash

set -euo pipefail

PROJECT_ID="strong-pursuit-519305-r8"
SERVICE_ACCOUNT="citypulse-analytics@${PROJECT_ID}.iam.gserviceaccount.com"

# Generate temporary access token
TOKEN=$(gcloud auth print-access-token \
    --impersonate-service-account="$SERVICE_ACCOUNT")

trap 'unset TOKEN' EXIT

echo "SUCCESS: Access token generated"

run_query() {
    curl -sS -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    "https://bigquery.googleapis.com/bigquery/v2/projects/${PROJECT_ID}/queries" \
    -d "$1" | python3 -m json.tool
}

# Test 1: Authorized mart access
echo "TEST 1: Mart dataset read access"

run_query '{
    "query": "SELECT * FROM `strong-pursuit-519305-r8.citypulse_mart.iam_test_mart`",
    "useLegacySql": false,
    "location": "US"
}'

# Test 2: Restricted raw data access
echo "TEST 2: Raw dataset read restriction"

run_query '{
    "query": "SELECT * FROM `strong-pursuit-519305-r8.citypulse_raw.iam_test_raw`",
    "useLegacySql": false,
    "location": "US"
}'

# Test 3: Restricted write access
echo "TEST 3: Raw dataset write restriction"

run_query '{
    "query": "CREATE TABLE `strong-pursuit-519305-r8.citypulse_raw.iam_write_test` AS SELECT 1 AS test_id",
    "useLegacySql": false,
    "location": "US"
}'

echo "IAM validation requests completed."
echo "Review responses for authorized access and permission denials."

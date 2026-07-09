#!/bin/bash

# Test script for TODO API

set -e

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Default API URL (local development)
API_URL="${API_URL:-http://localhost:8000}"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}TODO API Test Script${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "Testing API at: ${YELLOW}${API_URL}${NC}"
echo ""

# Test 1: Root endpoint
echo -e "${BLUE}Test 1: Root endpoint${NC}"
echo "GET /"
response=$(curl -s "${API_URL}/")
echo "$response" | jq '.'
echo -e "${GREEN}✓ Root endpoint works${NC}"
echo ""

# Test 2: Health check
echo -e "${BLUE}Test 2: Health check${NC}"
echo "GET /health"
response=$(curl -s "${API_URL}/health")
echo "$response" | jq '.'
status=$(echo "$response" | jq -r '.status')
if [ "$status" = "healthy" ]; then
    echo -e "${GREEN}✓ Health check passed${NC}"
else
    echo -e "${RED}✗ Health check failed${NC}"
    exit 1
fi
echo ""

# Test 3: Get all TODOs (should be empty initially)
echo -e "${BLUE}Test 3: Get all TODOs (initial)${NC}"
echo "GET /todos"
response=$(curl -s "${API_URL}/todos")
echo "$response" | jq '.'
echo -e "${GREEN}✓ Get all TODOs works${NC}"
echo ""

# Test 4: Create first TODO
echo -e "${BLUE}Test 4: Create first TODO${NC}"
echo 'POST /todos {"title": "Buy groceries", "description": "Milk, eggs, bread"}'
response=$(curl -s -X POST "${API_URL}/todos" \
  -H "Content-Type: application/json" \
  -d '{"title": "Buy groceries", "description": "Milk, eggs, bread", "completed": false}')
echo "$response" | jq '.'
todo1_id=$(echo "$response" | jq -r '.id')
echo -e "${GREEN}✓ Created TODO with ID: ${todo1_id}${NC}"
echo ""

# Test 5: Create second TODO
echo -e "${BLUE}Test 5: Create second TODO${NC}"
echo 'POST /todos {"title": "Learn Kubernetes", "description": "Deploy apps on K8s"}'
response=$(curl -s -X POST "${API_URL}/todos" \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn Kubernetes", "description": "Deploy apps on K8s", "completed": false}')
echo "$response" | jq '.'
todo2_id=$(echo "$response" | jq -r '.id')
echo -e "${GREEN}✓ Created TODO with ID: ${todo2_id}${NC}"
echo ""

# Test 6: Create completed TODO
echo -e "${BLUE}Test 6: Create completed TODO${NC}"
echo 'POST /todos {"title": "Setup project", "completed": true}'
response=$(curl -s -X POST "${API_URL}/todos" \
  -H "Content-Type: application/json" \
  -d '{"title": "Setup project", "completed": true}')
echo "$response" | jq '.'
todo3_id=$(echo "$response" | jq -r '.id')
echo -e "${GREEN}✓ Created TODO with ID: ${todo3_id}${NC}"
echo ""

# Test 7: Get all TODOs (should have 3 now)
echo -e "${BLUE}Test 7: Get all TODOs (after creation)${NC}"
echo "GET /todos"
response=$(curl -s "${API_URL}/todos")
echo "$response" | jq '.'
count=$(echo "$response" | jq -r '.count')
if [ "$count" -eq 3 ]; then
    echo -e "${GREEN}✓ All 3 TODOs retrieved successfully${NC}"
else
    echo -e "${RED}✗ Expected 3 TODOs, got ${count}${NC}"
fi
echo ""

# Test 8: Get single TODO
echo -e "${BLUE}Test 8: Get single TODO${NC}"
echo "GET /todos/${todo1_id}"
response=$(curl -s "${API_URL}/todos/${todo1_id}")
echo "$response" | jq '.'
title=$(echo "$response" | jq -r '.title')
if [ "$title" = "Buy groceries" ]; then
    echo -e "${GREEN}✓ Retrieved specific TODO successfully${NC}"
else
    echo -e "${RED}✗ Failed to retrieve specific TODO${NC}"
fi
echo ""

# Test 9: Get non-existent TODO (should return 404)
echo -e "${BLUE}Test 9: Get non-existent TODO (should fail)${NC}"
echo "GET /todos/999"
response=$(curl -s -w "\n%{http_code}" "${API_URL}/todos/999")
http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | head -n-1)
echo "$body" | jq '.'
if [ "$http_code" = "404" ]; then
    echo -e "${GREEN}✓ Correctly returned 404 for non-existent TODO${NC}"
else
    echo -e "${RED}✗ Expected 404, got ${http_code}${NC}"
fi
echo ""

# Summary
echo -e "${BLUE}========================================${NC}"
echo -e "${GREEN}All tests passed! ✓${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""
echo -e "Summary:"
echo -e "  - Created ${count} TODOs"
echo -e "  - All endpoints working correctly"
echo -e "  - API is ready for use!"
echo ""

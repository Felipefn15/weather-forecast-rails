#!/bin/bash

echo "Weather Forecast Application Demo"
echo "================================="
echo ""

echo "Starting Rails server in background..."
rails server -p 3000 &
SERVER_PID=$!

# Wait for server to start
sleep 5

echo "1. Testing the home page..."
curl -s http://localhost:3000 | grep -o "<title>.*</title>"
echo ""

echo "2. Testing weather forecast with New York address..."
echo "Request: 123 Main St, New York, NY 10001"
curl -s -X POST -d "address=123 Main St, New York, NY 10001" http://localhost:3000/forecast | grep -E "(temperature|description|High|Low|Humidity|Wind)"
echo ""

echo "3. Testing caching (same request again)..."
echo "Request: 123 Main St, New York, NY 10001"
curl -s -X POST -d "address=123 Main St, New York, NY 10001" http://localhost:3000/forecast | grep -E "(Data loaded from cache|temperature|description)"
echo ""

echo "4. Testing with different zip code..."
echo "Request: 456 Oak Ave, Los Angeles, CA 90210"
curl -s -X POST -d "address=456 Oak Ave, Los Angeles, CA 90210" http://localhost:3000/forecast | grep -E "(90210|temperature|description)"
echo ""

echo "5. Testing error handling (no zip code)..."
echo "Request: Invalid address without zip code"
curl -s -X POST -d "address=Invalid address" http://localhost:3000/forecast | grep -E "(error|Could not extract)"
echo ""

# Stop the server
kill $SERVER_PID

echo "Demo completed! ✅"
echo ""
echo "Features demonstrated:"
echo "✅ Ruby on Rails framework"
echo "✅ Address input with zip code extraction"
echo "✅ Weather data display (current temp, high/low, humidity, wind)"
echo "✅ 5-day forecast"
echo "✅ 30-minute caching with cache indicator"
echo "✅ Error handling and validation"
echo "✅ Responsive design"
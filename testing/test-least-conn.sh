#!/bin/bash
# Tests Least Connections load balancing algorithm

# Configuration
LOAD_BALANCER_IP="13.221.58.92"
NUM_REQUESTS=20

echo "============================================"
echo "Testing Least Connections Load Balancing Algorithm"
echo "============================================"
echo "Load Balancer IP: $LOAD_BALANCER_IP"
echo "Number of Requests: $NUM_REQUESTS (concurrent)"
echo "Expected: Requests distributed to servers with fewest active connections"
echo "============================================"
echo ""

# Create temporary file for results
TEMP_FILE=$(mktemp)

# Launch concurrent requests
echo "Launching concurrent requests..."
for i in $(seq 1 $NUM_REQUESTS); do
    (
        RESULT=$(curl -s http://$LOAD_BALANCER_IP | grep "Server ID" | sed 's/<[^>]*>//g' | xargs)
        echo "Request $i: $RESULT" >> $TEMP_FILE
    ) &
done

# Wait for all requests to complete
wait

echo ""
echo "Results:"
echo "----------------------------------------"
cat $TEMP_FILE | sort -V

echo ""
echo "Distribution Summary:"
echo "----------------------------------------"
echo "Backend-01: $(grep -c "BACKEND-01" $TEMP_FILE) requests"
echo "Backend-02: $(grep -c "BACKEND-02" $TEMP_FILE) requests"
echo "Backend-03: $(grep -c "BACKEND-03" $TEMP_FILE) requests"

# Cleanup
rm $TEMP_FILE

echo ""
echo "============================================"
echo "Test Complete!"
echo "============================================"
echo "Note: Distribution should be relatively even"
echo "Servers with faster response times may receive slightly more requests"
echo ""
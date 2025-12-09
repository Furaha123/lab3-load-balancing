#!/bin/bash
# Tests Round Robin load balancing algorithm

# Configuration
LOAD_BALANCER_IP="13.221.58.92"
NUM_REQUESTS=12

echo "============================================"
echo "Testing Round Robin Load Balancing Algorithm"
echo "============================================"
echo "Load Balancer IP: $LOAD_BALANCER_IP"
echo "Number of Requests: $NUM_REQUESTS"
echo "Expected: Sequential distribution across all 3 servers"
echo "============================================"
echo ""

# Make requests and display results
for i in $(seq 1 $NUM_REQUESTS); do
    echo "Request $i:"
    curl -s http://$LOAD_BALANCER_IP | grep "Server ID" | sed 's/<[^>]*>//g' | xargs
    sleep 1
done

echo ""
echo "============================================"
echo "Test Complete!"
echo "============================================"
echo "Expected Pattern: Server 1 → Server 2 → Server 3 → Server 1..."
echo ""
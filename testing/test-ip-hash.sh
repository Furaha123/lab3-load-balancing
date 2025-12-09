#!/bin/bash
# Tests IP Hash load balancing algorithm (session persistence)

# Configuration
LOAD_BALANCER_IP="13.221.58.92"
NUM_REQUESTS=10

echo "============================================"
echo "Testing IP Hash Load Balancing Algorithm"
echo "============================================"
echo "Load Balancer IP: $LOAD_BALANCER_IP"
echo "Number of Requests: $NUM_REQUESTS"
echo "Expected: All requests from same IP go to SAME backend server"
echo "============================================"
echo ""

# Variable to track which server we hit
FIRST_SERVER=""
ALL_SAME=true

# Make requests and check consistency
for i in $(seq 1 $NUM_REQUESTS); do
    echo "Request $i:"
    RESULT=$(curl -s http://$LOAD_BALANCER_IP | grep "Server ID" | sed 's/<[^>]*>//g' | xargs)
    echo "  $RESULT"
    
    # Extract server number
    SERVER=$(echo $RESULT | grep -o "BACKEND-[0-9]*")
    
    # Check if first server
    if [ -z "$FIRST_SERVER" ]; then
        FIRST_SERVER=$SERVER
    else
        # Compare with first server
        if [ "$SERVER" != "$FIRST_SERVER" ]; then
            ALL_SAME=false
        fi
    fi
    
    sleep 1
done

echo ""
echo "============================================"
echo "Test Results:"
echo "============================================"
if [ "$ALL_SAME" = true ]; then
    echo "✓ SUCCESS: All requests went to $FIRST_SERVER"
    echo "✓ Session persistence is working correctly!"
else
    echo "✗ FAILED: Requests were distributed to different servers"
    echo "✗ IP Hash may not be configured correctly"
fi

echo ""
echo "Note: This is expected behavior for IP Hash algorithm"
echo "Different client IPs will be distributed across servers"
echo ""
#!/bin/bash
# Tests Weighted Round Robin load balancing algorithm

# Configuration
LOAD_BALANCER_IP="13.221.58.92"
NUM_REQUESTS=18

echo "============================================"
echo "Testing Weighted Round Robin Load Balancing Algorithm"
echo "============================================"
echo "Load Balancer IP: $LOAD_BALANCER_IP"
echo "Number of Requests: $NUM_REQUESTS"
echo "Expected Distribution:"
echo "  Server 1 (weight 3): 50% = 9 requests"
echo "  Server 2 (weight 2): 33% = 6 requests"
echo "  Server 3 (weight 1): 17% = 3 requests"
echo "============================================"
echo ""

# Create temporary file for results
TEMP_FILE=$(mktemp)

# Make requests
for i in $(seq 1 $NUM_REQUESTS); do
    echo "Request $i:"
    RESULT=$(curl -s http://$LOAD_BALANCER_IP | grep "Server ID" | sed 's/<[^>]*>//g' | xargs)
    echo "  $RESULT"
    echo "$RESULT" >> $TEMP_FILE
    sleep 1
done

echo ""
echo "============================================"
echo "Distribution Results:"
echo "============================================"

# Count requests per server
SERVER1_COUNT=$(grep -c "BACKEND-01" $TEMP_FILE)
SERVER2_COUNT=$(grep -c "BACKEND-02" $TEMP_FILE)
SERVER3_COUNT=$(grep -c "BACKEND-03" $TEMP_FILE)

# Calculate percentages
SERVER1_PERCENT=$(echo "scale=1; $SERVER1_COUNT * 100 / $NUM_REQUESTS" | bc)
SERVER2_PERCENT=$(echo "scale=1; $SERVER2_COUNT * 100 / $NUM_REQUESTS" | bc)
SERVER3_PERCENT=$(echo "scale=1; $SERVER3_COUNT * 100 / $NUM_REQUESTS" | bc)

echo "Backend-01 (weight 3): $SERVER1_COUNT requests ($SERVER1_PERCENT%)"
echo "Backend-02 (weight 2): $SERVER2_COUNT requests ($SERVER2_PERCENT%)"
echo "Backend-03 (weight 1): $SERVER3_COUNT requests ($SERVER3_PERCENT%)"

echo ""
echo "Expected vs Actual:"
echo "----------------------------------------"
printf "%-15s %-12s %-12s %-10s\n" "Server" "Expected" "Actual" "Status"
echo "----------------------------------------"

# Server 1 check (should be ~9)
if [ $SERVER1_COUNT -ge 8 ] && [ $SERVER1_COUNT -le 10 ]; then
    STATUS1="✓ PASS"
else
    STATUS1="✗ FAIL"
fi
printf "%-15s %-12s %-12s %-10s\n" "Backend-01" "9 (50%)" "$SERVER1_COUNT ($SERVER1_PERCENT%)" "$STATUS1"

# Server 2 check (should be ~6)
if [ $SERVER2_COUNT -ge 5 ] && [ $SERVER2_COUNT -le 7 ]; then
    STATUS2="✓ PASS"
else
    STATUS2="✗ FAIL"
fi
printf "%-15s %-12s %-12s %-10s\n" "Backend-02" "6 (33%)" "$SERVER2_COUNT ($SERVER2_PERCENT%)" "$STATUS2"

# Server 3 check (should be ~3)
if [ $SERVER3_COUNT -ge 2 ] && [ $SERVER3_COUNT -le 4 ]; then
    STATUS3="✓ PASS"
else
    STATUS3="✗ FAIL"
fi
printf "%-15s %-12s %-12s %-10s\n" "Backend-03" "3 (17%)" "$SERVER3_COUNT ($SERVER3_PERCENT%)" "$STATUS3"

# Cleanup
rm $TEMP_FILE

echo ""
echo "============================================"
echo "Test Complete!"
echo "============================================"
echo ""
```

---


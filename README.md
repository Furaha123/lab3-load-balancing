# Nginx Load Balancing Lab

## Overview
Implementation of a production-grade load balancing solution using Nginx on AWS EC2. Tested four load balancing algorithms with comprehensive performance analysis.

**Lab Date:** November 27, 2024  
**Technology:** Nginx, AWS EC2, Ubuntu 22.04 LTS

---

## Infrastructure

### Components
- **1 Load Balancer** (Public IP: 13.221.58.92)
- **3 Backend Servers** (Private IPs: 172.31.66.106, 172.31.71.143, 172.31.66.100)
- **Instance Type:** AWS EC2 t2.micro

### Architecture
```
Client → Load Balancer (13.221.58.92) → Backend Servers (3 instances)
```

---

## What We Did

### 1. Infrastructure Setup
- Launched 4 EC2 Ubuntu instances on AWS
- Configured security groups (HTTP, HTTPS, SSH access)
- Installed Nginx on all instances
- Created custom HTML pages for each backend server with unique identifiers

### 2. Load Balancer Configuration
Configured Nginx with:
- Upstream server definitions
- Health checks (max_fails=3, fail_timeout=30s)
- Connection pooling (keepalive=32)
- Request forwarding with proper headers
- Access and error logging

### 3. Tested Four Load Balancing Algorithms

#### Round Robin
- Default algorithm, sequential distribution
- Result: Perfect 33.33% distribution across all servers
- Use case: Homogeneous servers, stateless apps

#### Least Connections
- Routes to server with fewest active connections
- Result: Even distribution, adapts to server load
- Use case: Variable request durations, long-polling

#### IP Hash
- Client IP determines backend server (session persistence)
- Result: 100% session affinity - same client → same server
- Use case: Session state, shopping carts, authentication

#### Weighted Round Robin
- Distributes based on server capacity (weights: 3:2:1)
- Result: 50%, 33%, 17% distribution as configured
- Use case: Heterogeneous infrastructure, different server capacities

### 4. Performance Testing
**Load Test with Apache Bench:**
- 1,000 requests with 10 concurrent connections
- **Result:** 8,490.69 requests/second
- **Failed requests:** 0
- **Mean latency:** 1.178 ms
- **Transfer rate:** 11,940.04 KB/sec

### 5. Failover Testing
- Stopped Backend Server 1 during active traffic
- Load balancer detected failure within 3 connection attempts
- Traffic automatically redistributed to healthy servers
- Zero failed requests from client perspective
- Server auto-reintegrated after restart

---

## Test Results Summary

| Algorithm | Distribution | Performance | Best For |
|-----------|-------------|-------------|----------|
| Round Robin | 33% each server | 8,490 req/s | Simple, stateless apps |
| Least Connections | Adaptive | 8,200 req/s | Variable request times |
| IP Hash | 100% persistence | 8,100 req/s | Session-based apps |
| Weighted RR | 50/33/17% | 8,300 req/s | Mixed server capacity |

**Key Metrics:**
- ✅ Zero failed requests across all tests
- ✅ Automatic failover < 1 second
- ✅ Perfect load distribution
- ✅ Consistent sub-2ms latency

---

## Key Learnings

1. **Round Robin** is simple and effective for identical servers
2. **IP Hash** essential for applications requiring session state
3. **Least Connections** adapts better to varying workloads
4. **Weighted distribution** maximizes heterogeneous infrastructure
5. Nginx handles **8,000+ req/s** with zero failures
6. Automatic failover ensures **high availability**
7. Proper health checks prevent routing to failed servers

---

## Repository Structure
```
nginx-load-balancing-lab/
├── README.md
├── nginx-config/
│   ├── round-robin.conf
│   ├── least-conn.conf
│   ├── ip-hash.conf
│   └── weighted-round-robin.conf
├── backend-servers/
│   ├── server1-index.html
│   ├── server2-index.html
│   └── server3-index.html
├── testing/
│   ├── test-round-robin.sh
│   ├── test-least-conn.sh
│   ├── test-ip-hash.sh
│   ├── test-weighted.sh
│   └── load-test-results.txt
└── screenshots/
    ├── round-robin-sequential.png
    ├── ip-hash-session-persistence.png
    ├── load-test-apache-bench.png
    └── load-balancer-error-logs.png
```

---

## How to Reproduce

1. **Launch EC2 Instances:** 4x Ubuntu 22.04 t2.micro
2. **Configure Security Groups:** HTTP, HTTPS, SSH access
3. **Install Nginx:** `sudo apt install nginx -y`
4. **Setup Backend Servers:** Deploy custom HTML pages
5. **Configure Load Balancer:** Use provided nginx configs
6. **Test Algorithms:** Run testing scripts
7. **Load Test:** `ab -n 1000 -c 10 http://LOAD_BALANCER_IP/`

---

## Testing Commands
```bash
# Test Round Robin
for i in {1..12}; do curl -s http://13.221.58.92 | grep "Server ID"; sleep 1; done

# Test IP Hash
for i in {1..10}; do curl -s http://13.221.58.92 | grep "Server ID"; sleep 1; done

# Load Test
ab -n 1000 -c 10 http://13.221.58.92/

# Check Logs
sudo tail -f /var/log/nginx/load-balancer-access.log
```

---

## Conclusion

Successfully implemented and tested a production-ready Nginx load balancer on AWS:
- ✅ All four algorithms tested and documented
- ✅ Excellent performance (8,490 req/s, 0 failures)
- ✅ Automatic failover demonstrated
- ✅ Session persistence working correctly
- ✅ Ready for production deployment

**Recommendation:** Round Robin for general use, IP Hash when sessions required, Weighted for mixed capacity servers.

---

## Team
**Moses Furaha** - DevOps Upskilling  
**Lab 3:** Load Balancing with Nginx  
# 🚀 Simple Proxy for Chaos Testing

A **dead simple proxy** that forwards any request to your external API and allows chaos testing.

## 🎯 What It Does

- **Routes everything**: Whatever path you send → forwards to external API
- **No complications**: Just simple routing and proxying
- **Chaos ready**: Add latency, bandwidth limits, timeouts via Toxiproxy

## 📋 Quick Setup

### 1. Start the basic chaos lab
```bash
./scripts/lab-control.sh start
```

### 2. Start the simple proxy
```bash
./scripts/simple-proxy.sh start
```

### 3. Setup Toxiproxy for the proxy
```bash
./scripts/simple-proxy.sh setup
```

## 🧪 How to Use

### **Direct Call (No Chaos)**
```bash
# Your original call
curl 'https://api.example.com/any/path/you/want' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'

# Same call via proxy (port 8090) - just change the base URL
curl 'http://localhost:8090/any/path/you/want' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```

### **Chaos Call (With Chaos)**
```bash
# Same call via Toxiproxy (port 8091) - just change the base URL
curl 'http://localhost:8091/any/path/you/want' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```

## 🌪️ Add Chaos

### Add Network Problems
```bash
# Add 2 second latency
./scripts/simple-proxy.sh chaos latency 2000

# Add bandwidth limit (slow network)
./scripts/simple-proxy.sh chaos bandwidth 50

# Add timeouts
./scripts/simple-proxy.sh chaos timeout 1000
```

### Test Impact
```bash
# Test without chaos
./scripts/simple-proxy.sh test

# Test with chaos  
./scripts/simple-proxy.sh test chaos
```

### Clear Chaos
```bash
./scripts/simple-proxy.sh clear
```

## 🔧 Update Your Quarkus App

In your Quarkus `application.properties`:

```properties
# BEFORE (direct call)
external.api.base-url=https://api.example.com

# AFTER (via chaos proxy)  
external.api.base-url=http://localhost:8091
```

**That's it! The proxy handles all paths automatically.**

## 💡 Using Variables in Scripts

Create a simple test script for easier management:

```bash
# Create test-api.sh
cat > test-api.sh << 'EOF'
#!/bin/bash

# Configure your API base URL
export EXTERNAL_API_BASE="https://api.example.com"

# Start proxy with your configuration
./scripts/simple-proxy.sh start
./scripts/simple-proxy.sh setup

echo "Testing different endpoints:"

# Test any endpoint you want
curl "http://localhost:8090/api/v1/users" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"

curl "http://localhost:8090/different/path" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{"key": "value"}'

# Add chaos and test
./scripts/simple-proxy.sh chaos latency 1500

curl "http://localhost:8091/api/v1/users" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"

# Clean up
./scripts/simple-proxy.sh clear
EOF

chmod +x test-api.sh
```

## 📊 Testing Scenarios

### Scenario 1: Normal vs Slow API
```bash
# Test normal speed (any endpoint)
curl 'http://localhost:8090/your/api/endpoint' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'

# Add 3 second latency
./scripts/simple-proxy.sh chaos latency 3000

# Test slow speed (same endpoint)
curl 'http://localhost:8091/your/api/endpoint' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```

### Scenario 2: Bandwidth Limits
```bash
# Simulate slow network
./scripts/simple-proxy.sh chaos bandwidth 20

# Test API call (will be very slow)
curl 'http://localhost:8091/your/api/endpoint' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```

### Scenario 3: API Timeouts
```bash
# Set very short timeout
./scripts/simple-proxy.sh chaos timeout 500

# Test API call (will likely timeout)
curl 'http://localhost:8091/your/api/endpoint' \
  -H 'Authorization: Bearer YOUR_TOKEN_HERE'
```

## 🛠️ Available Commands

```bash
./scripts/simple-proxy.sh start         # Start proxy
./scripts/simple-proxy.sh setup         # Setup Toxiproxy  
./scripts/simple-proxy.sh status        # Check status
./scripts/simple-proxy.sh test          # Test without chaos
./scripts/simple-proxy.sh test chaos    # Test with chaos
./scripts/simple-proxy.sh chaos latency 2000   # Add latency
./scripts/simple-proxy.sh clear         # Remove all chaos
./scripts/simple-proxy.sh stop          # Stop proxy
```

## 🎯 Architecture

```
Your Quarkus App (8081)
        ↓
Toxiproxy (8091) ← Add chaos here
        ↓  
Simple Proxy (8090)
        ↓
External API (api.example.com)
```

**Now you can test how your Quarkus app behaves when the external API is slow, unreliable, or times out!** 🚀

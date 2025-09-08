# 🌪️ Chaos Engineering Lab with Toxiproxy

A beginner-friendly chaos engineering simulat## 📚 Learn More

- **[GETTING-STARTED.md](GETTING-STARTED.md)** - Detailed tutorial for beginners
- **[QUICK-START.md](QUICK-START.md)** - Command reference sheet  
- **[SIMPLE-PROXY.md](SIMPLE-PROXY.md)** - Guide for testing external APIs with chaos

## 🏗️ What's Inside?

```
chaos-lab/
├── api/                    # Python Flask app (connects to database)
├── proxy/                  # Simple proxy for external APIs
├── toxiproxy/             # Chaos injection service
├── scripts/               # Automation scripts
│   ├── lab-control.sh     # Start/stop everything
│   ├── chaos-test.sh      # Run chaos experiments
│   ├── simple-proxy.sh    # Simple proxy management
│   └── check-setup.sh     # Check if you're ready
├── GETTING-STARTED.md     # Beginner tutorial
├── QUICK-START.md         # Quick reference
└── SIMPLE-PROXY.md        # External API chaos testing
```Toxiproxy, and PostgreSQL. **Plus a Simple Proxy for testing external APIs with chaos injection!**

## What is This?

This lab helps you learn **chaos engineering** - the practice of deliberately breaking things in controlled ways to build stronger systems. You'll use **Toxiproxy** to inject network problems (like slow connections or timeouts) and see how your application responds.

**🚀 NEW: Simple Proxy** - Route any external API call through a proxy with chaos injection capabilities!

## 🚀 Quick Start (5 minutes)

### Option A: Database Chaos Testing

### 1. Check if you're ready
```bash
./scripts/check-setup.sh
```

### 2. Start the lab
```bash
./scripts/lab-control.sh start
```

### 3. Test everything works
```bash
./scripts/lab-control.sh test
```

### 4. Try your first chaos experiment
```bash
# Test normal response
./scripts/chaos-test.sh test ping-db

# Add 2 second delay
./scripts/chaos-test.sh latency 2000

# Test again (should be slower)
./scripts/chaos-test.sh test ping-db

# Remove the chaos
./scripts/chaos-test.sh clear
```

### 5. Stop when done
```bash
./scripts/lab-control.sh stop
```

### Option B: External API Chaos Testing (Simple Proxy)

### 1. Start the chaos lab
```bash
./scripts/lab-control.sh start
```

### 2. Configure your external API
```bash
export EXTERNAL_API_BASE="https://your-api.com"
./scripts/simple-proxy.sh config
```

### 3. Start the simple proxy
```bash
./scripts/simple-proxy.sh start
./scripts/simple-proxy.sh setup
```

### 4. Test your API (change localhost:8090 to your API base)
```bash
# Direct proxy (no chaos)
curl 'http://localhost:8090/your/api/path' -H 'Authorization: Bearer YOUR_TOKEN'

# Chaos proxy (with chaos capabilities)
curl 'http://localhost:8091/your/api/path' -H 'Authorization: Bearer YOUR_TOKEN'
```

### 5. Add chaos and test again
```bash
./scripts/simple-proxy.sh chaos latency 2000
curl 'http://localhost:8091/your/api/path' -H 'Authorization: Bearer YOUR_TOKEN'
```

## 📚 What You Need

- **Docker** (to run containers)
- **PostgreSQL** running on your machine
- **Linux/Mac** terminal

## 📖 Learn More

- **[GETTING-STARTED.md](GETTING-STARTED.md)** - Detailed tutorial for beginners
- **[QUICK-START.md](QUICK-START.md)** - Command reference sheet

## 🏗️ What's Inside?

```
chaos-lab/
├── api/                    # Python Flask app (connects to database)
├── toxiproxy/             # Chaos injection service
├── scripts/               # Automation scripts
│   ├── lab-control.sh     # Start/stop everything
│   ├── chaos-test.sh      # Run chaos experiments
│   └── check-setup.sh     # Check if you're ready
├── GETTING-STARTED.md     # Beginner tutorial
└── QUICK-START.md         # Quick reference
```

## 🎯 What You'll Learn

- How to **inject network problems** (latency, timeouts, connection loss)
- How applications **respond to failures**
- How to **measure the impact** of chaos
- **Docker** and **container orchestration**
- **Monitoring** and **observability** basics
- **External API testing** with proxy-based chaos injection

## 🆘 Need Help?

1. Run `./scripts/check-setup.sh` to diagnose issues
2. Check `GETTING-STARTED.md` for detailed troubleshooting
3. For external API testing, see `SIMPLE-PROXY.md`
4. Look at the scripts - they're commented and easy to understand

## 🧪 Chaos Tests You Can Run

### **🌐 Simple Proxy Chaos (External API Testing):**

**Quick Setup:**
```bash
# 1. Configure your API
export EXTERNAL_API_BASE="https://your-api.com"
./scripts/simple-proxy.sh config

# 2. Start proxy
./scripts/simple-proxy.sh start
./scripts/simple-proxy.sh setup

# 3. Test normal (replace with your endpoint)
curl 'http://localhost:8090/your/api/path' -H 'Auth: TOKEN'

# 4. Test with chaos
./scripts/simple-proxy.sh chaos latency 2000
curl 'http://localhost:8091/your/api/path' -H 'Auth: TOKEN'

# 5. Clear chaos
./scripts/simple-proxy.sh clear
```

**Available Chaos:**
```bash
# Latency (slow responses)
./scripts/simple-proxy.sh chaos latency 3000

# Bandwidth throttling (slow network)
./scripts/simple-proxy.sh chaos bandwidth 1024

# Timeouts (connection failures)
./scripts/simple-proxy.sh chaos timeout 5000

# Check what chaos is active
./scripts/simple-proxy.sh status

# Remove all chaos
./scripts/simple-proxy.sh clear
```

### **📊 Database Chaos (Internal Testing):**
```bash
# Check current status
./scripts/chaos-test.sh status

# Test normal database connection (baseline)
./scripts/chaos-test.sh test ping-db

# Test API health
./scripts/chaos-test.sh test health

# Run stress test (5 database operations)
./scripts/chaos-test.sh stress 5
```

### **2. 🐌 Latency Chaos (Slow Connections):**
```bash
# Add 1 second delay
./scripts/chaos-test.sh latency 1000

# Add 3 second delay with random jitter
./scripts/chaos-test.sh latency 3000 500

# Test how slow it gets
./scripts/chaos-test.sh test ping-db

# Clear the chaos
./scripts/chaos-test.sh clear
```

### **3. 🚦 Bandwidth Chaos (Slow Network):**
```bash
# Limit to 100 KB/s (very slow)
./scripts/chaos-test.sh bandwidth 100

# Limit to 10 KB/s (extremely slow)
./scripts/chaos-test.sh bandwidth 10

# Test the slowness
./scripts/chaos-test.sh test ping-db

# Clear the chaos
./scripts/chaos-test.sh clear
```

### **4. ⏱️ Timeout Chaos (Connection Timeouts):**
```bash
# 5 second timeout (very short)
./scripts/chaos-test.sh timeout 5000

# 1 second timeout (extreme)
./scripts/chaos-test.sh timeout 1000

# Test if connections time out
./scripts/chaos-test.sh test ping-db

# Clear the chaos
./scripts/chaos-test.sh clear
```

### **5. 🔥 Real Chaos Scenarios:**

#### **Scenario A: Slow Database Day**
```bash
./scripts/chaos-test.sh latency 2000        # 2 second delays
./scripts/chaos-test.sh test ping-db        # See the impact
./scripts/chaos-test.sh stress 3            # Run multiple operations
./scripts/chaos-test.sh clear               # Restore normal
```

#### **Scenario B: Network Problems**
```bash
./scripts/chaos-test.sh bandwidth 50        # Very slow network
./scripts/chaos-test.sh test ping-db        # See the slowness
./scripts/chaos-test.sh clear               # Restore normal
```

#### **Scenario C: Database Timeouts**
```bash
./scripts/chaos-test.sh timeout 2000        # 2 second timeout
./scripts/chaos-test.sh stress 5            # Multiple operations
./scripts/chaos-test.sh clear               # Restore normal
```

### **6. 📈 Monitoring Commands:**
```bash
# See what chaos is active
./scripts/chaos-test.sh list

# Check proxy status
./scripts/chaos-test.sh status

# Remove all chaos
./scripts/chaos-test.sh clear
```

### **🎯 Try This Learning Sequence:**

1. **Baseline Test:**
   ```bash
   ./scripts/chaos-test.sh test ping-db
   ```

2. **Add Some Chaos:**
   ```bash
   ./scripts/chaos-test.sh latency 1500
   ```

3. **Test Again:**
   ```bash
   ./scripts/chaos-test.sh test ping-db
   ```

4. **See The Impact:** Compare response times!

5. **Clean Up:**
   ```bash
   ./scripts/chaos-test.sh clear
   ```

## 🎉 What's Next?

After mastering the basics:
- **Test your own external APIs** with the Simple Proxy
- Try combining multiple chaos types (latency + bandwidth)
- Test both internal (database) and external (API) dependencies
- Build monitoring dashboards
- Explore advanced Toxiproxy features

---

**Remember**: Chaos engineering is about learning, not breaking things! Start small, be curious, and have fun! 🎪

**Two ways to chaos test:**
- 🏠 **Internal**: Database chaos with `./scripts/chaos-test.sh`  
- 🌐 **External**: API chaos with `./scripts/simple-proxy.sh`

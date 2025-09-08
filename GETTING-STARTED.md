# 🚀 Getting Started - New Developer Guide

Welcome! You've just cloned a **Chaos Engineering Lab** that helps you test how applications handle database problems. This guide will get you up and running in minutes.

## 🤔 What is This?

This project creates a safe environment to **break things on purpose** and see how your applications handle database failures. It's like a flight simulator for testing database connectivity issues.

**Simple Flow:**
```
Your App → API → Chaos Proxy → Database
                  ↑
            (We inject problems here)
```

## 📋 What You Need Before Starting

### 1. **Docker** (Required)
Check if you have Docker:
```bash
docker --version
```
If you see a version number, you're good! If not, [install Docker](https://docs.docker.com/get-docker/).

### 2. **PostgreSQL Database** (Required)
You need a PostgreSQL database running. Check if you have one:
```bash
# Test if PostgreSQL is running on port 5432
nc -zv localhost 5432
```

**If you DON'T have PostgreSQL:**
```bash
# Install PostgreSQL (Ubuntu/Debian)
sudo apt update
sudo apt install postgresql postgresql-contrib

# Start PostgreSQL
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Set password for postgres user
sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'admin123/?';"
```

### 3. **Basic Tools** (Usually pre-installed)
```bash
# Check if you have these
curl --version
python3 --version
```

## 🎯 Step-by-Step Setup (5 Minutes)

### Step 1: Navigate to Project
```bash
cd toxyproxy-simulation
```

### Step 2: Check What's Here
```bash
ls -la
```
You should see:
```
api/          # API service that connects to database
toxiproxy/    # Chaos injection service
scripts/      # Management scripts
README.md     # This file
```

### Step 3: Make Scripts Executable
```bash
chmod +x scripts/*.sh
```

### Step 4: Start Everything
```bash
./scripts/lab-control.sh start
```

**What happens here:**
1. ✅ Checks your PostgreSQL database
2. 🔗 Creates Docker network
3. 🚀 Starts chaos proxy
4. 🚀 Starts API service
5. ⚙️ Connects everything together

**Expected output:**
```
✓ PostgreSQL is accessible on localhost:5432
✓ PostgreSQL credentials verified
✓ Network 'chaos_network' created
✓ Toxiproxy configured!
✓ API is ready!
🚀 Chaos Engineering Lab is ready!
```

### Step 5: Test Everything Works
```bash
./scripts/lab-control.sh test
```

**Expected output:**
```
✓ PostgreSQL is accessible
✓ API is healthy
✓ Database connectivity works
```

## 🎮 Your First Chaos Test (2 Minutes)

Now let's break things safely!

### Test 1: Normal Database Connection
```bash
./scripts/chaos-test.sh test ping-db
```

**You should see:** Fast response (~10-50ms)
```json
{
  "status": "success",
  "response_time_ms": 25.3
}
```

### Test 2: Add Network Delay
```bash
./scripts/chaos-test.sh latency 2000
```
This adds a 2-second delay to all database connections.

### Test 3: Test With Chaos
```bash
./scripts/chaos-test.sh test ping-db
```

**You should see:** Slow response or timeout
```json
{
  "status": "error",
  "message": "timeout expired",
  "response_time_ms": 5000
}
```

### Test 4: Remove Chaos
```bash
./scripts/chaos-test.sh clear
```

### Test 5: Confirm Back to Normal
```bash
./scripts/chaos-test.sh test ping-db
```

**You should see:** Fast response again!

## 🛠️ Available Commands

### Management Commands (`./scripts/lab-control.sh`)

| Command | What It Does |
|---------|--------------|
| `start` | Start the lab |
| `stop` | Stop the lab |
| `test` | Check if everything works |
| `status` | Show what's running |
| `clean` | Remove everything |

### Chaos Commands (`./scripts/chaos-test.sh`)

| Command | What It Does | Example |
|---------|--------------|---------|
| `test ping-db` | Test database connection | Basic connectivity test |
| `stress 5` | Run 5 database operations | Test under load |
| `latency 1000` | Add 1-second delay | Slow network simulation |
| `bandwidth 100` | Limit to 100 KB/s | Slow connection simulation |
| `timeout 3000` | Force 3-second timeout | Connection failure simulation |
| `list` | Show active problems | See what chaos is active |
| `clear` | Remove all problems | Back to normal |

## 🧪 Easy Test Scenarios

### Scenario 1: Slow Network
```bash
# Add delay
./scripts/chaos-test.sh latency 1500

# Test impact
./scripts/chaos-test.sh test ping-db

# Run multiple operations
./scripts/chaos-test.sh stress 3

# Remove delay
./scripts/chaos-test.sh clear
```

### Scenario 2: Slow Connection
```bash
# Limit bandwidth
./scripts/chaos-test.sh bandwidth 50

# Test impact
./scripts/chaos-test.sh stress 5

# Remove limit
./scripts/chaos-test.sh clear
```

### Scenario 3: Connection Failures
```bash
# Force timeouts
./scripts/chaos-test.sh timeout 2000

# Test impact
./scripts/chaos-test.sh test ping-db

# Remove timeouts
./scripts/chaos-test.sh clear
```

## 🔍 Understanding the Results

### Good Response (No Chaos)
```json
{
  "status": "success",
  "response_time_ms": 25.3,
  "database_time": "2025-09-08 10:30:15"
}
```
**Meaning:** Database connection is fast and working.

### Slow Response (With Latency)
```json
{
  "status": "success", 
  "response_time_ms": 2025.7
}
```
**Meaning:** Database works but is slow due to network delay.

### Failed Response (With Timeout)
```json
{
  "status": "error",
  "message": "timeout expired"
}
```
**Meaning:** Database connection failed due to network problems.

## 🚨 Troubleshooting

### Problem: "PostgreSQL is not accessible"
**Solution:**
```bash
# Check if PostgreSQL is running
sudo systemctl status postgresql

# Start if stopped
sudo systemctl start postgresql

# Test connection
psql -h localhost -U postgres -d postgres
```

### Problem: "Docker command not found"
**Solution:** Install Docker from [docker.com](https://docs.docker.com/get-docker/)

### Problem: "Permission denied"
**Solution:**
```bash
chmod +x scripts/*.sh
```

### Problem: Services won't start
**Solution:**
```bash
# Clean everything
./scripts/lab-control.sh clean

# Try again
./scripts/lab-control.sh start
```

## 🎓 What You're Learning

By using this lab, you'll understand:

1. **How network problems affect applications**
2. **Why timeout settings matter**
3. **How to test application resilience**
4. **What happens when databases are slow**
5. **How to simulate real-world issues safely**

## 🔄 When You're Done

Always clean up:
```bash
./scripts/lab-control.sh stop
```

## 🎯 Next Steps

1. **Try different chaos combinations**
2. **Build your own applications** that connect to databases
3. **Test them** using this lab
4. **Improve your code** based on what breaks

## 📚 Key Concepts

- **Chaos Engineering:** Breaking things on purpose to find weaknesses
- **Resilience:** How well your app handles problems
- **Toxiproxy:** Tool that injects network problems
- **Latency:** Network delay/slowness
- **Timeout:** When connections take too long and fail

## 🆘 Need Help?

If something isn't working:

1. **Check the logs:**
   ```bash
   docker logs chaos_toxiproxy
   docker logs chaos_api
   ```

2. **Restart everything:**
   ```bash
   ./scripts/lab-control.sh clean
   ./scripts/lab-control.sh start
   ```

3. **Check your setup:**
   ```bash
   ./scripts/lab-control.sh test
   ```

---

**🎉 You're ready to start breaking things safely!**

Remember: The goal is to find problems in a controlled environment so you can fix them before they happen in production.

**Happy Chaos Testing! 🌪️**

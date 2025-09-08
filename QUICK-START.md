# 🚀 Quick Start Cheat Sheet

**Just cloned this repo? Start here! ⬇️**

## ✅ Prerequisites Check
```bash
# Check you have these
docker --version          # Need Docker
nc -zv localhost 5432     # Need PostgreSQL running
```

## ⚡ 30-Second Setup
```bash
# 1. Make scripts executable
chmod +x scripts/*.sh

# 2. Start everything
./scripts/lab-control.sh start

# 3. Test it works
./scripts/lab-control.sh test
```

## 🎮 Try Your First Chaos Test
```bash
# Test normal speed
./scripts/chaos-test.sh test ping-db

# Add 2-second delay
./scripts/chaos-test.sh latency 2000

# Test with delay (should be slow/fail)
./scripts/chaos-test.sh test ping-db

# Remove delay
./scripts/chaos-test.sh clear

# Test normal again
./scripts/chaos-test.sh test ping-db
```

## 📋 Most Used Commands

### Start/Stop Lab
```bash
./scripts/lab-control.sh start    # Start everything
./scripts/lab-control.sh stop     # Stop everything
./scripts/lab-control.sh test     # Check if working
```

### Add Chaos
```bash
./scripts/chaos-test.sh latency 1000      # Add 1s delay
./scripts/chaos-test.sh bandwidth 100     # Limit to 100 KB/s
./scripts/chaos-test.sh timeout 3000      # Force 3s timeout
```

### Test Impact
```bash
./scripts/chaos-test.sh test ping-db      # Single test
./scripts/chaos-test.sh stress 5          # Multiple tests
```

### Remove Chaos
```bash
./scripts/chaos-test.sh clear             # Remove all chaos
./scripts/chaos-test.sh list              # Show what's active
```

## 🆘 If Something Breaks
```bash
# Try this first
./scripts/lab-control.sh clean
./scripts/lab-control.sh start

# Check logs if still broken
docker logs chaos_toxiproxy
docker logs chaos_api
```

## 🎯 What's Happening?
```
Your Test → API (port 5000) → Toxiproxy (port 8666) → PostgreSQL (port 5432)
                                   ↑
                           (Chaos injected here)
```

**That's it! You're ready to break things safely! 🌪️**

Read `GETTING-STARTED.md` for detailed explanations.

#!/bin/bash
# healthcheck.sh - CloudGuard health check (Linux Task 3)
# Run with: sudo ./healthcheck.sh

logfile="healthcheck.log"
containers=("gateway" "findings-api" "scanner" "mysql")   # on EC2 remove "mysql" (RDS is used there)

# Report header
echo "==========================================" | tee $logfile
echo " CLOUDGUARD HEALTH CHECK" | tee -a $logfile
echo " Date: $(date)" | tee -a $logfile
echo "==========================================" | tee -a $logfile

# 1. Containers
echo "===== Containers =====" | tee -a $logfile
for c in "${containers[@]}"; do
    if docker ps | grep -qw "$c"; then
        echo "OK: $c is running" | tee -a $logfile
    else
        echo "FAIL: $c is NOT running" | tee -a $logfile
    fi
done

# 2. API (findings-api through the nginx gateway)
echo "===== API =====" | tee -a $logfile
if curl -s -f http://localhost:8080/api/health > /dev/null; then
    echo "OK: findings-api /health answers" | tee -a $logfile
else
    echo "FAIL: findings-api /health does not answer" | tee -a $logfile
fi

# 3. Database (GET /findings reads from MySQL/RDS, so it works only if the DB is connected)
echo "===== Database =====" | tee -a $logfile
if curl -s -f http://localhost:8080/api/findings > /dev/null; then
    echo "OK: database connection works" | tee -a $logfile
else
    echo "FAIL: database connection does not work" | tee -a $logfile
fi

# 4. Disk and memory
echo "===== Disk Usage =====" | tee -a $logfile
df -h / | tee -a $logfile
echo "===== Memory Usage =====" | tee -a $logfile
free -h | tee -a $logfile

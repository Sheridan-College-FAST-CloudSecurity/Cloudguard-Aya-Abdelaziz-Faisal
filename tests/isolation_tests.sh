#!/bin/bash

# CloudGuard isolation tests (Task 7)
# Run from the cloudguard folder: bash tests/isolation_tests.sh

# On Windows Git Bash, stop path conversion (/dev/null, /proc). No effect on Linux.
export MSYS_NO_PATHCONV=1

ALL_CONTAINERS=("gateway" "findings-api" "scanner")
# mysql runs only in the local stack (RDS on EC2)
if [ -n "$(docker ps -q -f name=^mysql$)" ]; then
    ALL_CONTAINERS+=("mysql")
fi
SECCOMP_CONTAINERS=("gateway" "findings-api" "scanner")

echo "=== Test 1: every container runs as non-root ==="
for container in "${ALL_CONTAINERS[@]}"; do
    # A distroless image has no id command, so we ask Python instead
    uid=$(docker exec $container id -u 2>/dev/null)
    name=$(docker exec $container id -un 2>/dev/null)
    if ! [[ "$uid" =~ ^[0-9]+$ ]]; then
        uid=$(docker exec $container python3 -c "import os; print(os.getuid())")
        name=$(docker exec $container python3 -c "import os, pwd; print(pwd.getpwuid(os.getuid()).pw_name)")
    fi
    if [ "$uid" != "0" ]; then
        echo "✓ $container runs as user $name (uid $uid)"
    else
        echo "✗ $container runs as root"
    fi
done

echo "=== Test 2: unshare, mount and ptrace are blocked ==="
for container in "${SECCOMP_CONTAINERS[@]}"; do
    # A distroless image has no unshare command, so Python calls the unshare syscall instead
    { docker exec $container unshare 2>&1 || docker exec $container python3 -c "import ctypes, os; libc = ctypes.CDLL(None, use_errno=True); libc.unshare(0x20000) == 0 or print(os.strerror(ctypes.get_errno()))"; } 2>&1 | grep "Operation not permitted" > /dev/null
    if [ $? -eq 0 ]; then
        echo "✓ $container: unshare is blocked"
    else
        echo "✗ $container: unshare is not blocked"
    fi

    for call in mount ptrace; do
        grep -q "\"$call\"" seccomp/$container.json
        if [ $? -ne 0 ]; then
            echo "✓ $container: $call is not allowed in the profile"
        else
            echo "✗ $container: $call is allowed in the profile"
        fi
    done
done

echo "=== Test 3 (Abdelaziz): the gateway cannot reach the database ==="
# Locally the database is the mysql container. On EC2 run: DB_HOST=<rds-endpoint> bash tests/isolation_tests.sh
DB_HOST=${DB_HOST:-mysql}

docker exec gateway nc -z -w 3 findings-api 8000
if [ $? -eq 0 ]; then
    echo "✓ gateway can reach findings-api"
else
    echo "✗ gateway cannot reach findings-api"
fi

docker exec gateway nc -z -w 3 $DB_HOST 3306 2>/dev/null
if [ $? -ne 0 ]; then
    echo "✓ gateway cannot reach the database ($DB_HOST)"
else
    echo "✗ gateway CAN reach the database ($DB_HOST)"
fi

echo "=== Test 4 (Faisal): only findings-api and scanner can reach the internet ==="
for c in findings-api scanner; do
    docker exec $c python -c "import urllib.request; urllib.request.urlopen('https://aws.amazon.com', timeout=5)" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✓ $c can reach the internet"
    else
        echo "✗ $c cannot reach the internet"
    fi
done

# mysql runs only in the local stack (RDS on EC2)
if [ -n "$(docker ps -q -f name=^mysql$)" ]; then
    docker exec mysql bash -c "timeout 5 bash -c '</dev/tcp/aws.amazon.com/443'" 2>/dev/null
    if [ $? -ne 0 ]; then
        echo "✓ mysql cannot reach the internet"
    else
        echo "✗ mysql CAN reach the internet"
    fi
fi

docker exec gateway nc -z -w 5 aws.amazon.com 443 2>/dev/null
if [ $? -ne 0 ]; then
    echo "✓ gateway cannot reach the internet"
else
    echo "✗ gateway CAN reach the internet (expected locally: frontend is a normal bridge; the EC2 firewall blocks it)"
fi

#!/bin/bash

# CloudGuard isolation tests (Task 7)
# Run from the cloudguard folder: bash tests/isolation_tests.sh

ALL_CONTAINERS=("gateway" "findings-api" "scanner" "mysql")
SECCOMP_CONTAINERS=("findings-api" "scanner")

echo "=== Test 1: every container runs as non-root ==="
for container in "${ALL_CONTAINERS[@]}"; do
    uid=$(docker exec $container id -u)
    if [ "$uid" != "0" ]; then
        echo "✓ $container runs as user $(docker exec $container id -un) (uid $uid)"
    else
        echo "✗ $container runs as root"
    fi
done

echo "=== Test 2: unshare, mount and ptrace are blocked ==="
for container in "${SECCOMP_CONTAINERS[@]}"; do
    docker exec $container unshare 2>&1 | grep -q "Operation not permitted"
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

# Test 3 (Abdelaziz): the gateway cannot reach the database

# Test 4 (Faisal): only findings-api and scanner can reach the internet

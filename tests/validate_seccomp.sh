#!/bin/bash

# Test script for validating SecComp profiles (from Assignment 3)
TEST_CONTAINERS=("findings-api" "scanner")

for container in "${TEST_CONTAINERS[@]}"; do
    echo "Testing $container..."

    # Test 1: Verify container is healthy with profile
    status=$(docker inspect $container --format "{{.State.Health.Status}}")
    if [ "$status" = "healthy" ]; then
        echo "✓ Container is healthy with SecComp profile"
    else
        echo "✗ Container is not healthy with SecComp profile"
    fi

    # Test 2: Verify blocked syscalls (unshare)
    docker exec $container unshare 2>&1 | grep -q "Operation not permitted"
    if [ $? -eq 0 ]; then
        echo "✓ unshare is blocked"
    else
        echo "✗ unshare is not blocked"
    fi

    # Test 3: Verify mount and ptrace are not in the profile
    for call in mount ptrace; do
        grep -q "\"$call\"" seccomp/$container.json
        if [ $? -ne 0 ]; then
            echo "✓ $call is not allowed in the profile"
        else
            echo "✗ $call is allowed in the profile"
        fi
    done
done

# Test 4: Verify API functionality
curl -s -f http://localhost:8080/api/health > /dev/null
if [ $? -eq 0 ]; then
    echo "✓ API endpoints functioning correctly"
else
    echo "✗ API endpoints not responding"
fi

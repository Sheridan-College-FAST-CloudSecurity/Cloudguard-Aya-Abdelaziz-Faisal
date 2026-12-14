#!/bin/bash
mkdir -p /opt/cloudguard/host/secrets
chmod 700 /opt/cloudguard/host/secrets
aws secretsmanager get-secret-value --secret-id cloudguard/db --region us-east-1 --query SecretString --output text > /opt/cloudguard/host/secrets/db.json
aws secretsmanager get-secret-value --secret-id cloudguard/api-key --region us-east-1 --query SecretString --output text > /opt/cloudguard/host/secrets/api_key.txt
chmod 644 /opt/cloudguard/host/secrets/*

# CloudGuard
CloudGuard scans our AWS account for security groups that allow SSH from 0.0.0.0/0
and saves the findings in a database.
![Architecture](docs/architecture.png)
## How to run it locally
1. Create the secrets folder with db.json, api_key.txt, mysql_password.txt, mysql_root_password.txt
2. docker compose up -d --build
3. bash tests/isolation_tests.sh
## Folders
- app/gateway: nginx gateway
- app/findings-api: FastAPI service
- app/scanner: boto3 scanner
- seccomp: seccomp profiles
- host: EC2 files (daemon.json, systemd service, user_data)
- tests: isolation tests
- docs: architecture diagram and decision log
## Team
- Aya A H Aboamra: gateway, secure images, seccomp, isolation tests
- Abdelaziz Kelifa Haji Imam: scanner, networks, production host, diagram
- Faisal Al-Hamlawi: findings-api, runtime hardening, health checks and secrets, README

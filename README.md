# CloudGuard

[![PR Checks](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/pr-checks.yml/badge.svg)](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/pr-checks.yml)
[![Terraform CI](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/terraform-ci.yml/badge.svg)](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/terraform-ci.yml)
[![Publish images](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/publish.yml/badge.svg)](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/publish.yml)

CloudGuard scans our AWS account for security groups that allow SSH from 0.0.0.0/0
and saves the findings in a database.

![Architecture](docs/architecture.png)

## How to run it locally

1. Create the secrets folder with db.json, api_key.txt, mysql_password.txt, mysql_root_password.txt
2. `docker compose up -d --build`
3. `bash tests/isolation_tests.sh`

Unit tests (findings-api):

    cd app/findings-api
    pip install -r requirements.txt -r requirements-dev.txt
    python -m pytest -v

Pre-commit hooks (run once per clone):

    pipx install pre-commit
    pre-commit install
    pre-commit run --all-files

## Pipelines

| Workflow | Runs on | What it does | Runs |
| --- | --- | --- | --- |
| PR Checks (`pr-checks.yml`) | every pull request to main | pytest, SAST (Semgrep + Bandit), SCA (pip-audit), Trivy image scan per image (blocks HIGH/CRITICAL) | [runs](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/pr-checks.yml) |
| Terraform CI (`terraform-ci.yml`) | every pull request to main | Terraform checks and plan | [runs](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/terraform-ci.yml) |
| Publish images (`publish.yml`) | push to main (app changes) or manual | builds the 3 images, pushes them to ECR by commit SHA, writes the digests into a new launch template version, starts an instance refresh | [runs](https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal/actions/workflows/publish.yml) |

Trivy exceptions (Debian CVEs with no fix yet) are listed with reasons in `.trivyignore`.

## Folders

- app/gateway: nginx gateway
- app/findings-api: FastAPI service
- app/scanner: boto3 scanner
- seccomp: seccomp profiles
- host: EC2 files (daemon.json, systemd service, scripts)
- terraform: modules, env/dev root and OPA policies
- .github/workflows: CI and image publishing
- tests: isolation tests and stress test
- docs: architecture diagram and decision log

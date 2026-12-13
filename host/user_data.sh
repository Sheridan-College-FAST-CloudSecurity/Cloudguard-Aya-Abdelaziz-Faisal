#!/bin/bash
apt-get update -y
apt-get install -y docker.io docker-compose-v2 git unzip curl

curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip -q awscliv2.zip
./aws/install

mkdir -p /opt/cloudguard
cd /opt/cloudguard
git clone https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal.git .

cp host/daemon.json /etc/docker/daemon.json
systemctl enable docker
systemctl restart docker

bash host/hardening.sh
bash host/firewall.sh

aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com

chmod +x host/fetch-secrets.sh
cp host/docker-compose-app.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable docker-compose-app
systemctl start docker-compose-app

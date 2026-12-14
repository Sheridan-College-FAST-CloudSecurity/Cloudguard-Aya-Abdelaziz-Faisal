import os
import time
import datetime
import boto3
import requests

API_URL = os.environ.get(
    "FINDINGS_API_URL", "http://findings-api:8000/findings"
)
REGION = os.environ.get("AWS_REGION", "us-east-1")
INTERVAL = int(os.environ.get("SCAN_INTERVAL", "300"))

with open("/run/secrets/api_key") as f:
    API_KEY = f.read().strip()


def find_open_ssh():
    ec2 = boto3.client("ec2", region_name=REGION)
    findings = []
    for sg in ec2.describe_security_groups()["SecurityGroups"]:
        for rule in sg["IpPermissions"]:
            all_traffic = rule.get("IpProtocol") == "-1"
            from_port = rule.get("FromPort", 0)
            to_port = rule.get("ToPort", 0)
            if all_traffic or from_port <= 22 <= to_port:
                for ip in rule.get("IpRanges", []):
                    if ip.get("CidrIp") == "0.0.0.0/0":
                        findings.append(
                            {
                                "check": "ssh_open_to_world",
                                "severity": "HIGH",
                                "resource_type": "AWS::EC2::SecurityGroup",
                                "resource_id": sg["GroupId"],
                                "region": REGION,
                                "detected_at": datetime.datetime.now(
                                    datetime.timezone.utc
                                ).strftime("%Y-%m-%dT%H:%M:%SZ"),
                            }
                        )
    return findings


while True:
    try:
        for finding in find_open_ssh():
            r = requests.post(
                API_URL,
                json=finding,
                headers={"X-API-Key": API_KEY},
                timeout=10,
            )
            print("Sent", finding["resource_id"], r.status_code, flush=True)
        open("/tmp/heartbeat", "w").close()
    except Exception as e:
        print("Scan error:", e, flush=True)
    time.sleep(INTERVAL)

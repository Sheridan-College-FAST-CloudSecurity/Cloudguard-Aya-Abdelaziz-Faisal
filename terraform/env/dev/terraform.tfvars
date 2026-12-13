# No secrets in this file (the DB password is passed as TF_VAR_db_password)
region      = "us-east-1"
environment = "dev"
owner       = "Aya-Faisal"
vpc_cidr    = "10.20.0.0/16"

subnets = {
  "us-east-1a" = {
    public_cidr  = "10.20.1.0/24"
    private_cidr = "10.20.11.0/24"
  }
  "us-east-1b" = {
    public_cidr  = "10.20.2.0/24"
    private_cidr = "10.20.12.0/24"
  }
}

create_nat_gateway = true

# Our public IPs for SSH to the bastion (update when they change)
admin_cidrs = ["74.12.7.176/32"] # Aya (add Faisal's IP here)
key_name    = "vockey"

# App hosts
repo_url = "https://github.com/Sheridan-College-FAST-CloudSecurity/Cloudguard-Aya-Abdelaziz-Faisal.git"

# Placeholders until the first image push (T3 writes the real digests)
image_refs = {
  "gateway"      = "ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/cloudguard/gateway@sha256:REPLACE"
  "findings-api" = "ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/cloudguard/findings-api@sha256:REPLACE"
  "scanner"      = "ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/cloudguard/scanner@sha256:REPLACE"
}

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

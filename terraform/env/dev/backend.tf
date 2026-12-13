# Remote state in S3 with DynamoDB locking.
# The bucket and the table are created by terraform/bootstrap (Faisal, T4-B).
# Until they exist, check this root with: terraform init -backend=false
terraform {
  backend "s3" {
    bucket         = "cloudguard-tfstate-1269"
    key            = "cloudguard/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "cloudguard-tf-lock"
  }
}

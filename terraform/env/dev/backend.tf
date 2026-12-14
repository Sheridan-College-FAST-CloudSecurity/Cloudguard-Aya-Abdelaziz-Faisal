# Remote state in S3 with DynamoDB locking.
# The bucket and the table are created by hand in the console, like Week 12 Lab 1
# (AWS Academy blocks Terraform from managing S3 buckets: see modules/vpc).
terraform {
  backend "s3" {
    bucket         = "cloudguard-tfstate-aya-1269"
    key            = "cloudguard/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "cloudguard-tf-lock"
  }
}

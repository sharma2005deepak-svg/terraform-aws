terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Configure this S3 backend before running Terraform.
  # Create the bucket manually first; see README.md.
  backend "s3" {
    bucket       = "REPLACE_WITH_YOUR_UNIQUE_TF_STATE_BUCKET"
    key          = "ec2-demo/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

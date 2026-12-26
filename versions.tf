terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Configure this S3 backend before running Terraform ec2.
  # Create the bucket manually first; see README.md.
  backend "s3" {
    bucket       = "terraform-tfstate-bucket-2612"
    key          = "ec2-demo/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

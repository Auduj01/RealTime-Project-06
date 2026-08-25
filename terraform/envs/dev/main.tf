terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state — uncomment once the bucket/table below exist (see README
  # Section "Remote state setup"). Left commented rather than pointing at a
  # bucket that doesn't exist, so a fresh `terraform init` doesn't fail.
  #
  # backend "s3" {
  #   bucket         = "<your-unique-bucket-name>"
  #   key            = "aws-landing-zone/dev/terraform.tfstate"
  #   region         = "ap-southeast-2"
  #   dynamodb_table = "<your-lock-table-name>"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}

locals {
  prefix = "${var.project}-${var.environment}"

  common_tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

module "network" {
  source = "../../modules/network"

  prefix             = local.prefix
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  availability_zone  = var.availability_zone
  common_tags        = local.common_tags
}

module "security" {
  source = "../../modules/security"

  prefix           = local.prefix
  vpc_id           = module.network.vpc_id
  vpc_cidr         = module.network.vpc_cidr
  allowed_ssh_cidr = var.allowed_ssh_cidr
  common_tags      = local.common_tags
}

module "compute" {
  source = "../../modules/compute"

  prefix             = local.prefix
  subnet_id          = module.network.public_subnet_id
  key_pair_name      = var.key_pair_name
  security_group_ids = module.security.security_group_ids
  instance_types     = var.instance_types
  common_tags        = local.common_tags
}

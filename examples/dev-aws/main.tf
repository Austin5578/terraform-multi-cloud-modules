terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "vpc" {
  source = "../../modules/aws/vpc"

  name = "${var.name}-vpc"
  env  = "dev"
  cidr = "10.10.0.0/16"
  azs  = ["${var.region}a", "${var.region}b"]

  single_nat_gateway = true # dev — keep cheap
}

module "eks" {
  source = "../../modules/aws/eks"

  name = "${var.name}-eks"
  env  = "dev"

  cluster_version    = "1.29"
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  node_count     = 2
  instance_types = ["t3.medium"]
}

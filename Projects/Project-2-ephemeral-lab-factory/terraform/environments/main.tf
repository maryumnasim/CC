terraform {
  required_version = ">= 1.5"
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

locals {
  lab_id = "${var.owner}-${var.environment}"
  tags = {
    Project     = "ephemeral-lab-factory"
    Owner       = var.owner
    Environment = var.environment
    Profile     = var.profile
    ExpiresAt   = var.expires_at
  }
}

resource "terraform_data" "workspace_guard" {
  input = local.lab_id
  lifecycle {
    precondition {
      condition     = terraform.workspace == local.lab_id
      error_message = "Workspace must be named <owner>-<environment>."
    }
  }
}

module "network" {
  source      = "../modules/network"
  lab_id      = local.lab_id
  profile     = var.profile
  admin_cidr  = var.admin_cidr
  client_cidr = var.client_cidr
  tags        = local.tags
}

module "lab_instance" {
  source            = "../modules/lab_instance"
  lab_id            = local.lab_id
  profile           = var.profile
  instance_count    = var.instance_count
  instance_type     = var.instance_type
  subnet_id         = module.network.subnet_id
  security_group_id = module.network.security_group_id
  port              = module.network.port
  public_key        = file(pathexpand(var.public_key_path))
  expires_at        = var.expires_at
  tags              = local.tags
  depends_on        = [terraform_data.workspace_guard]
}

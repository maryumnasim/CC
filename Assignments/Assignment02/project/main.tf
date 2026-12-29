
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }

    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "http" "my_ip" {
  url = "https://ipv4.icanhazip.com"
}

resource "aws_vpc" "myapp_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-vpc"
  })
}

module "networking" {
  source = "./modules/networking"

  vpc_id                 = aws_vpc.myapp_vpc.id
  default_route_table_id = aws_vpc.myapp_vpc.default_route_table_id
  subnet_cidr            = var.public_subnet_cidr
  availability_zone      = var.availability_zone
  env_prefix             = var.project_name
  common_tags            = local.common_tags
}

module "security" {
  source = "./modules/security"

  vpc_id      = aws_vpc.myapp_vpc.id
  env_prefix  = var.project_name
  ssh_cidr    = "${chomp(data.http.my_ip.response_body)}/32"
  common_tags = local.common_tags
}

module "nginx" {
  source = "./modules/webserver"

  env_prefix        = var.project_name
  instance_name     = "nginx"
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  availability_zone = var.availability_zone
  subnet_id         = module.networking.subnet_id
  security_group_id = module.security.nginx_sg_id
  public_key        = var.public_key
  script_path       = "scripts/nginx-setup.sh"
  instance_suffix   = "reverse-proxy"

  backend_ips = [
    for server in values(module.backend) : server.private_ip
  ]

  common_tags = local.common_tags
}

module "backend" {
  for_each = local.backend_servers
  source   = "./modules/webserver"

  env_prefix        = var.project_name
  instance_name     = each.key
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  availability_zone = var.availability_zone
  subnet_id         = module.networking.subnet_id
  security_group_id = module.security.backend_sg_id
  public_key        = var.public_key
  script_path       = "scripts/apache-setup.sh"
  instance_suffix   = each.value
  common_tags       = local.common_tags
}


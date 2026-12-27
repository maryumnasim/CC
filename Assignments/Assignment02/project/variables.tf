variable "aws_region" {
  description = "AWS region for the assignment"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for EC2 instances and subnet"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI ID"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "Enter a valid VPC CIDR block."
  }
}

variable "subnet_cidr_block" {
  description = "CIDR block for the public subnet"
  type        = string

  validation {
    condition = can(cidrhost(var.subnet_cidr_block, 0)) && can(
      cidrsubnet(
        var.vpc_cidr_block,
        tonumber(split("/", var.subnet_cidr_block)[1]) -
        tonumber(split("/", var.vpc_cidr_block)[1]),
        0
      )
    ) && tonumber(split("/", var.subnet_cidr_block)[1]) >= tonumber(split("/", var.vpc_cidr_block)[1])

    error_message = "Enter a valid subnet CIDR with a prefix length no smaller than the VPC prefix."
  }
}

variable "env_prefix" {
  description = "Unique environment prefix for assignment resources"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "public_key" {
  description = "Path to the SSH public key file"
  type        = string
}

variable "backend_servers" {
  description = "Configuration for the three Apache backend servers"

  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))

  validation {
    condition = length(var.backend_servers) == 3 && toset([
      for server in var.backend_servers : server.name
    ]) == toset(["web-1", "web-2", "web-3"])

    error_message = "backend_servers must contain web-1, web-2, and web-3 exactly once."
  }
}
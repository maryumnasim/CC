variable "vpc_id" {
  description = "ID of the main VPC"
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix for resource names"
  type        = string
}

variable "my_ip" {
  description = "Your public IP address for SSH access"
  type        = string
}
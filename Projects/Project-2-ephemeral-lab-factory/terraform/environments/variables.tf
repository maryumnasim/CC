variable "region" {
  type    = string
  default = "ap-southeast-1"
}
variable "owner" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.owner))
    error_message = "Owner: 3-20 lowercase letters, digits or hyphens."
  }
}
variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "test", "demo"], var.environment)
    error_message = "Environment must be dev, test or demo."
  }
}
variable "profile" {
  type = string
  validation {
    condition     = contains(["web", "php", "devops"], var.profile)
    error_message = "Profile must be web, php or devops."
  }
}
variable "instance_count" {
  type = number
  validation {
    condition     = contains([1, 2, 3], var.instance_count)
    error_message = "Instance count must be 1, 2 or 3."
  }
}
variable "expires_at" {
  type = string
  validation {
    condition     = can(regex("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$", var.expires_at)) && can(timecmp(var.expires_at, "2000-01-01T00:00:00Z"))
    error_message = "ExpiresAt must be UTC, like 2027-01-10T12:00:00Z."
  }
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "admin_cidr" {
  type = string
  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && var.admin_cidr != "0.0.0.0/0"
    error_message = "admin_cidr must be a restricted CIDR."
  }
}
variable "client_cidr" {
  type = string
  validation {
    condition     = can(cidrhost(var.client_cidr, 0)) && var.client_cidr != "0.0.0.0/0"
    error_message = "client_cidr must be a restricted CIDR."
  }
}
variable "public_key_path" {
  type    = string
  default = "~/.ssh/lab_factory.pub"
}

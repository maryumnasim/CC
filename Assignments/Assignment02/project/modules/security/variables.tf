variable "vpc_id" {
  type = string
}

variable "env_prefix" {
  type = string
}

variable "ssh_cidr" {
  type = string
}

variable "common_tags" {
  type = map(string)
}

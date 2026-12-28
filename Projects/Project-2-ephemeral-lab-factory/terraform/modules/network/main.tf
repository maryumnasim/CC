variable "lab_id" { type = string }
variable "profile" { type = string }
variable "admin_cidr" { type = string }
variable "client_cidr" { type = string }
variable "tags" { type = map(string) }

locals {
  ports = { web = 80, php = 8080, devops = 8081 }
  port  = local.ports[var.profile]
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "this" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_hostnames = true
  tags                 = merge(var.tags, { Name = "${var.lab_id}-vpc" })
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = "10.20.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true
  tags                    = merge(var.tags, { Name = "${var.lab_id}-subnet" })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.lab_id}-igw" })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
  tags = merge(var.tags, { Name = "${var.lab_id}-rt" })
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "this" {
  name        = "${var.lab_id}-sg"
  description = "Lab security group"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "SSH from administrator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }
  ingress {
    description = "Landing page from test client"
    from_port   = local.port
    to_port     = local.port
    protocol    = "tcp"
    cidr_blocks = [var.client_cidr]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = merge(var.tags, { Name = "${var.lab_id}-sg" })
}

output "vpc_id" { value = aws_vpc.this.id }
output "subnet_id" {
  value      = aws_subnet.public.id
  depends_on = [aws_route_table_association.public]
}
output "security_group_id" { value = aws_security_group.this.id }
output "port" { value = local.port }

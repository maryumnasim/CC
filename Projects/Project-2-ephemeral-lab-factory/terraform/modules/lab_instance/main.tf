variable "lab_id" { type = string }
variable "profile" { type = string }
variable "instance_count" { type = number }
variable "instance_type" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "port" { type = number }
variable "public_key" { type = string }
variable "expires_at" { type = string }
variable "tags" { type = map(string) }

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "this" {
  key_name   = "${var.lab_id}-key"
  public_key = var.public_key
  tags       = var.tags
}

resource "aws_instance" "this" {
  for_each = toset([for i in range(var.instance_count) : format("%02d", i + 1)])

  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
  key_name               = aws_key_pair.this.key_name
  tags                   = merge(var.tags, { Name = "${var.lab_id}-${each.key}" })

  root_block_device {
    delete_on_termination = true
    tags                  = merge(var.tags, { Name = "${var.lab_id}-${each.key}-root" })
  }

  lifecycle {
    ignore_changes = [ami]
    precondition {
      condition     = timecmp(var.expires_at, plantimestamp()) > 0
      error_message = "ExpiresAt must be in the future."
    }
  }
}

output "instances" {
  value = {
    for k, i in aws_instance.this : k => {
      id      = i.id
      ip      = i.public_ip
      url     = var.port == 80 ? "http://${i.public_ip}/" : "http://${i.public_ip}:${var.port}/"
      profile = var.profile
    }
  }
}

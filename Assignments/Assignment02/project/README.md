# Multi-Tier Web Stack with Terraform and Nginx

## Project Overview
This project deploys a multi-tier web architecture on AWS using Terraform.

## Architecture
- One Nginx reverse proxy server.
- Three Apache backend web servers.
- One custom VPC.
- One public subnet.
- Internet Gateway and route table.
- Separate security groups for Nginx and backend servers.

## Technologies
- AWS EC2
- AWS VPC
- Terraform
- Nginx
- Apache
- Linux
- Bash

## Deployment
1. Configure AWS credentials.
2. Update terraform.tfvars with your settings.
3. Run `terraform init`.
4. Run `terraform fmt`.
5. Run `terraform validate`.
6. Run `terraform plan`.
7. Run `terraform apply`.

## Cleanup
Run `terraform destroy` after completing the practical work.

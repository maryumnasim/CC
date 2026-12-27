# Assignment 02 – Multi-Tier Web Stack with Terraform and Nginx

## 1. Project Overview

This project deploys a multi-tier web architecture on AWS using Terraform. It contains one Nginx reverse proxy server and three Apache backend servers.

Nginx receives client requests and forwards them to the backend servers. Terraform manages the AWS infrastructure and configuration.

## 2. Architecture

- AWS VPC for network isolation.
- Public subnet for EC2 instances.
- One Nginx reverse proxy server.
- Three Apache backend servers: Web-1, Web-2, and Web-3.
- Security groups to control network access.
- Terraform modules for networking, security, and EC2 instances.

## 3. Project Structure

project/
  main.tf
  variables.tf
  locals.tf
  outputs.tf
  terraform.tfvars.example
  modules/
    networking/
    security/
    webserver/
  scripts/
    apache-setup.sh
    nginx-setup.sh
    health_check.sh

## 4. Prerequisites

- AWS account and configured AWS credentials.
- Terraform installed.
- Git Bash or a compatible terminal.
- SSH key pair.
- AWS Singapore region (ap-southeast-1).

## 5. Configuration

Configure the required variables in terraform.tfvars:

- aws_region
- availability_zone
- ami_id
- vpc_cidr_block
- subnet_cidr_block
- env_prefix
- instance_type
- public_key
- backend_servers

The backend_servers variable must contain web-1, web-2, and web-3.

Do not commit private keys, passwords, or sensitive configuration files.

## 6. Deployment

Run these commands from the project directory:

terraform init
terraform validate
terraform plan
terraform apply

Review the proposed infrastructure before confirming deployment.

## 7. Terraform Outputs

Terraform provides:

- VPC ID
- Public subnet ID
- Nginx public IP
- Nginx instance ID
- Backend server public and private IP addresses
- Backend server instance IDs

Display outputs using:

terraform output

## 8. Nginx and Backend Configuration

Nginx acts as a reverse proxy and forwards requests to the Apache backend servers.

The project includes:

- Reverse proxy configuration.
- Backend health endpoint.
- Response caching.
- Custom 404, 502, and 503 error pages.
- Request rate limiting with HTTP 429 responses.
- Three Apache backend servers.

## 9. Security

- SSH access is restricted to the configured client IP using a /32 CIDR.
- Security groups control access to Nginx and backend servers.
- HTTPS is configured for client connections.
- Backend servers communicate through private IP addresses.
- Sensitive files and credentials should not be committed to Git.

## 10. Testing and Monitoring

The following tests were performed:

- Nginx health endpoint returned HTTP 200.
- All three backend servers returned HTTP 200.
- Custom 404 and 502 error pages were tested.
- Rate limiting returned HTTP 429 when the request limit was exceeded.
- Health monitoring checked all three backend servers.
- Backend health results were recorded in a log file.

Run the monitoring script on the Nginx server:

bash ~/health_check.sh

View the health log:

tail -n 10 ~/backend_health.log

## 11. Troubleshooting

- If SSH times out, check the Nginx security group's inbound SSH rule and current public IP.
- If Nginx is unavailable, check its service status and configuration.
- If a backend fails, check the Apache service and backend connectivity.

Validate Nginx configuration:

sudo nginx -t

Check Nginx service status:

sudo systemctl status nginx

## 12. Conclusion

This project demonstrates a multi-tier web stack on AWS using Terraform, Nginx, and Apache. It includes network security, reverse proxying, caching, custom error handling, request rate limiting, and backend health monitoring.
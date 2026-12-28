# Project 2: Tag-Driven Ephemeral Lab Environment Factory

## Overview and Architecture

This project creates temporary AWS EC2 lab environments. Each lab has its own owner, environment, profile, Terraform workspace, and expiry time.

Three deployment profiles are supported:

- **Web:** Nginx web server on port 80.
- **PHP:** Nginx and PHP-FPM on port 8080.
- **DevOps:** Docker Compose environment on port 8081.

### Architecture Diagram

![Architecture](docs/architecture.png)

## Project Structure

| Directory | Purpose |
|---|---|
| terraform/modules | Reusable network and lab_instance modules |
| terraform/environments | Root configuration and separate Terraform workspaces |
| ansible | Dynamic inventory, playbooks and configuration roles |
| scripts | Provisioning, verification, destruction and expiry scripts |
| screenshots | Project implementation and testing evidence |
| docs | Architecture diagram and supporting documentation |
| report | Final PDF report and its sources |

## Prerequisites and Deployment

The project uses an Ubuntu controller with the following tools:

- Git
- Terraform
- AWS CLI
- jq
- Ansible
- Python and boto3
- AWS credentials
- SSH key at `~/.ssh/lab_factory`

### Deployment Steps

1. Configure the required CIDRs in `terraform/environments/terraform.tfvars`.
2. Provision a lab:

   `scripts/provision-lab.sh OWNER ENV PROFILE COUNT EXPIRES_AT`

3. Verify the lab:

   `scripts/verify-lab.sh OWNER-ENV`

4. Destroy a lab manually when required:

   `scripts/destroy-lab.sh OWNER-ENV`

## Terraform Implementation

Terraform manages the AWS infrastructure.

- Environment, profile, instance count (1–3), UTC expiry and CIDRs are validated.
- The network module creates the VPC, subnet, routing and security group.
- The lab_instance module creates the EC2 key pair and instances.
- Each lab uses a separate local Terraform workspace named `OWNER-ENV`.

This separation allows multiple labs to operate independently.

## Ansible and Bash Automation

Ansible uses tag-based dynamic inventory to identify EC2 instances.

The playbook validates required tags, applies the common role and then applies the role matching the selected profile.

Bash scripts automate provisioning, verification, destruction and expiry. Each environment is limited to three instances, and cleanup operations use locking and logging.

## Scheduled Expiry and Cleanup

A cron job executes `scripts/expire-labs.sh` every minute.

The expiry script checks lab records and identifies expired environments. It destroys only labs whose expiry time has passed.

Cleanup activity is recorded in:

`~/lab-factory/expire.log`

This provides evidence of automated expiration and resource cleanup.

## Security and Known Limitations

- SSH and web access are restricted to the configured CIDRs.
- Secrets and Terraform state are not committed to the source repository.
- Terraform state and lab records are maintained on the controller.
- SSH host-key checking is disabled for short-lived hosts.
- Automated cleanup is delayed if the controller is switched off.
- Application traffic uses plain HTTP.

## Troubleshooting and Recovery

- **Empty inventory:** Check `LAB_OWNER`, `LAB_ENV`, AWS region and credentials.
- **SSH timeout:** Check whether your public IP has changed and update the allowed CIDRs.
- **Partial provisioning:** Review the error and rerun provisioning with the same arguments where safe.
- **Failed destruction:** Inspect `~/lab-factory/expire.log`. The scheduled job checks again every minute.

## Verification Results and Evidence

The following screenshots document the project implementation, configuration, execution and cleanup.


### project2_part1_gitignore

![part1_gitignore](screenshots/project2_part1_gitignore.png)

### project2_part1_project_structure

![part1_project_structure](screenshots/project2_part1_project_structure.png)

### project2_part1_pull_request

![part1_pull_request](screenshots/project2_part1_pull_request.png)

### project2_part2_section1_code

![part2_section1_code](screenshots/project2_part2_section1_code.png)

### project2_part2_section1_result

![part2_section1_result](screenshots/project2_part2_section1_result.png)

### project2_part2_section2_code

![part2_section2_code](screenshots/project2_part2_section2_code.png)

### project2_part2_section2_result

![part2_section2_result](screenshots/project2_part2_section2_result.png)

### project2_part2_section3_code

![part2_section3_code](screenshots/project2_part2_section3_code.png)

### project2_part2_section3_result

![part2_section3_result](screenshots/project2_part2_section3_result.png)

### project2_part3_section1_code

![part3_section1_code](screenshots/project2_part3_section1_code.png)

### project2_part3_section1_run

![part3_section1_run](screenshots/project2_part3_section1_run.png)

### project2_part3_section2_code

![part3_section2_code](screenshots/project2_part3_section2_code.png)

### project2_part3_section2_run

![part3_section2_run](screenshots/project2_part3_section2_run.png)

### project2_part3_section3_code

![part3_section3_code](screenshots/project2_part3_section3_code.png)

### project2_part3_section3_run

![part3_section3_run](screenshots/project2_part3_section3_run.png)

### project2_part4_section1_after

![part4_section1_after](screenshots/project2_part4_section1_after.png)

### project2_part4_section1_before

![part4_section1_before](screenshots/project2_part4_section1_before.png)

### project2_part4_section2_after

![part4_section2_after](screenshots/project2_part4_section2_after.png)

### project2_part4_section2_before

![part4_section2_before](screenshots/project2_part4_section2_before.png)

### project2_part5_aws_cleanup

![part5_aws_cleanup](screenshots/project2_part5_aws_cleanup.png)

### project2_part5_final_demo

![part5_final_demo](screenshots/project2_part5_final_demo.png)

### project2_part5_terraform_destroy

![part5_terraform_destroy](screenshots/project2_part5_terraform_destroy.png)

### project2_part1_git_history

![part1_git_history](screenshots/project2_part1_git_history.png)

### project2_part5_readme_report

![part5_readme_report](screenshots/project2_part5_readme_report.png)

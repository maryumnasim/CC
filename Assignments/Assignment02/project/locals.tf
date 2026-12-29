locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  backend_servers = {
    web-1 = "web-1"
    web-2 = "web-2"
    web-3 = "web-3"
  }
}

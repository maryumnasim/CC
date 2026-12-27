output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.myapp_vpc.id
}

output "subnet_id" {
  description = "ID of the public subnet"
  value       = module.networking.subnet_id
}

output "nginx_public_ip" {
  description = "Public IP of Nginx server"
  value       = module.nginx_server.public_ip
}

output "nginx_instance_id" {
  description = "Nginx EC2 instance ID"
  value       = module.nginx_server.instance_id
}

output "backend_servers" {
  description = "Backend server IP addresses and instance IDs"
  value = {
    for name, server in module.backend_servers : name => {
      instance_id = server.instance_id
      public_ip   = server.public_ip
      private_ip  = server.private_ip
    }
  }
}
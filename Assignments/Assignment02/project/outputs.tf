output "vpc_id" {
  value = aws_vpc.myapp_vpc.id
}

output "subnet_id" {
  value = module.networking.subnet_id
}

output "internet_gateway_id" {
  value = module.networking.internet_gateway_id
}

output "route_table_id" {
  value = module.networking.route_table_id
}

output "nginx_public_ip" {
  value = module.nginx.public_ip
}

output "nginx_instance_id" {
  value = module.nginx.instance_id
}

output "backend_servers" {
  value = {
    for name, server in module.backend : name => {
      instance_id = server.instance_id
      public_ip   = server.public_ip
      private_ip  = server.private_ip
    }
  }
}

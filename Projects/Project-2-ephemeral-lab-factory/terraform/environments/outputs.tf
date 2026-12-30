output "network" {
  value = {
    vpc_id            = module.network.vpc_id
    subnet_id         = module.network.subnet_id
    security_group_id = module.network.security_group_id
  }
}
output "instances" { value = module.lab_instance.instances }

output "ec2" {
  description = "All EC2 module outputs"
  value = {
    for k, m in module.ec2 :
    k => {
      instance_id       = m.instance_id
      public_ip         = m.public_ip
      private_ip        = m.private_ip
      security_group_id = m.security_group_id
    }
  }
}

output "vpcs" {
  value = {
    for k, v in module.vpc :
    k => {
      vpc_id    = v.vpc_id
      subnet_id = v.subnet_id
    }
  }
}
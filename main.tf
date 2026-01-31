terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = ">5"
    }
  }
  required_version = "~>1.14"
}

module "vpc" {
  source   = "./modules/vpc"
  for_each = var.vpcs

  name          = each.key
  cidr          = each.value.cidr
  public_subnet = each.value.public_subnet
}

module "iam" {
  count     = var.enable_iam ? 1 : 0
  source    = "./modules/iam"
  role_name = "free-ec2-role"
}

module "ec2" {
  source   = "./modules/ec2"
  for_each = var.instances

  name      = each.key
  subnet_id = module.vpc[each.value.vpc_key].subnet_id
  vpc_id    = module.vpc[each.value.vpc_key].vpc_id

  key_name         = each.value.key_name
  instance_type    = each.value.instance_type
  instance_profile = var.enable_iam ? module.iam[0].instance_profile : null

  allowed_cidr = each.value.allowed_cidr
  ports        = each.value.ports
}
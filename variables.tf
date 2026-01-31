# variable "region" {
#   type = string
# }

variable "vpcs" {
  type = map(object({
    cidr          = string
    public_subnet = string
  }))
}

variable "instances" {
  type = map(object({
    vpc_key       = string
    key_name      = string
    instance_type = string
    allowed_cidr  = string
    ports         = list(number)
  }))
}

variable "enable_iam" {
  type    = bool
  default = true
}
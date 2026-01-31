variable "name" {}
variable "subnet_id" {}
variable "vpc_id" {}
variable "key_name" {}
variable "instance_type" {}
variable "instance_profile" {}

variable "allowed_cidr" {
  description = "CIDR allowed to access instance"
  type        = string
}

variable "ports" {
  description = "List of allowed ports"
  type        = list(number)
}
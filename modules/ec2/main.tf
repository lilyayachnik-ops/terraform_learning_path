# Creates a Security Group (virtual firewall for the EC2 instance)
resource "aws_security_group" "this" {

  # Name of the security group in AWS
  name = "${var.name}-sg"

  # Description shown in AWS Console
  description = "Managed by Terraform"

  # VPC where this security group belongs
  vpc_id = var.vpc_id

  # Tags (labels) for the security group
  tags = { Name = "${var.name}-sg" }
}

# Creates inbound (ingress) rules for the Security Group
resource "aws_vpc_security_group_ingress_rule" "this" {

  # Converts the list of ports into a map:
  # [22, 80] -> { "22" = 22, "80" = 80 }
  # for_each creates one rule per port
  for_each = { for p in var.ports : tostring(p) => p }

  # Which Security Group this rule belongs to
  security_group_id = aws_security_group.this.id

  # CIDR block allowed to access these ports
  # Example: 0.0.0.0/0 (everyone) or 10.0.0.0/24 (internal)
  cidr_ipv4 = var.allowed_cidr

  # First port in the allowed range
  from_port = each.value

  # Last port in the allowed range (same = single port)
  to_port = each.value

  # Protocol type (tcp for SSH, HTTP, etc.)
  ip_protocol = "tcp"

  # Description visible in AWS
  description = "Allow port ${each.value}"
}

# Creates an outbound (egress) rule
# Allows all traffic to leave the instance
resource "aws_vpc_security_group_egress_rule" "all" {

  # Which Security Group this rule belongs to
  security_group_id = aws_security_group.this.id

  # Allow traffic to any IP address
  cidr_ipv4 = "0.0.0.0/0"

  # -1 means "all protocols"
  ip_protocol = "-1"
}

# Finds the latest Ubuntu 24.04 LTS AMI from Canonical
data "aws_ami" "ubuntu" {

  # Always choose the newest matching image
  most_recent = true

  filter {
    # Filter by AMI name pattern
    name = "name"

    # Only images that match this pattern
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  # AWS account ID of Canonical (Ubuntu publisher)
  owners = ["099720109477"]
}

resource "aws_key_pair" "deploy" {
  key_name   = var.key_name
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKtMQYu/Eftw9sP7HOtYkQ0wuDdIW34xpwX5gegF1yA9 chimera_admin@terraform"
}

resource "aws_instance" "app_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.deploy.key_name
  tags = {
    Name = "learn-terraform"
  }
}

# Creates the EC2 virtual machine
resource "aws_instance" "this" {

  # ID of the AMI found above
  ami = data.aws_ami.ubuntu.id

  # Size/type of the instance (e.g. t2.micro, t3.micro)
  instance_type = var.instance_type

  # Subnet where the instance will be launched
  subnet_id = var.subnet_id

  # SSH key name for connecting to the instance
  key_name = aws_key_pair.deploy.key_name

  # IAM role attached to the instance
  iam_instance_profile = var.instance_profile

  # Attach the security group created above
  vpc_security_group_ids = [aws_security_group.this.id]

  # Tags shown in AWS Console
  tags = { Name = var.name }
}
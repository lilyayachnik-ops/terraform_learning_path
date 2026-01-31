# Creates a private virtual network (my own isolated network in AWS)
resource "aws_vpc" "this" {

  # The IP range for the whole VPC (for example: 10.0.0.0/16)
  cidr_block = var.cidr

  # Tags are just labels in AWS
  # Name will be visible in AWS Console
  tags = {
    Name = var.name
  }
}

# ADD INTERFACE CREATION

# ADD PUBLIC IP ASSIGN

# MAKE PUBLIC IP DYNAMIC, STATIC WILL BE AN ERROR

# Internet Gateway = a door from my VPC to the public internet
resource "aws_internet_gateway" "gw" {

  # Connects the Internet Gateway to my VPC
  vpc_id = aws_vpc.this.id
}

# Subnet = a smaller network inside the VPC where EC2 instances live
resource "aws_subnet" "public" {

  # Which VPC this subnet belongs to
  vpc_id = aws_vpc.this.id

  # IP range for this subnet (must be inside the VPC CIDR)
  cidr_block = var.public_subnet

  # If true, every EC2 launched here gets a public IP automatically
  map_public_ip_on_launch = true
}

# Route table = traffic rules (where network traffic should go)
resource "aws_route_table" "rt" {

  # Route table belongs to this VPC
  vpc_id = aws_vpc.this.id

  route {
    # 0.0.0.0/0 means "all destinations"
    cidr_block = "0.0.0.0/0"

    # Send all internet traffic to the Internet Gateway
    gateway_id = aws_internet_gateway.gw.id
  }
}

# Attaches the route table to the subnet
# This makes the subnet public
resource "aws_route_table_association" "a_tbl" {

  # Which subnet will use this route table
  subnet_id = aws_subnet.public.id

  # Which route table will be attached
  route_table_id = aws_route_table.rt.id
}

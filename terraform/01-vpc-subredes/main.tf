# 1) VPC: an isolated virtual network. Everything else lives inside this CIDR range.
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "lab-vpc" }
}

# 2) Subnets: slices of the VPC CIDR. Each subnet lives in a SINGLE Availability Zone.
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = "${var.region}a"
  map_public_ip_on_launch = true

  tags = { Name = "lab-public-a" }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = "${var.region}a"

  tags = { Name = "lab-private-a" }
}

# 3) Internet Gateway: the "door" between the VPC and the internet.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "lab-igw" }
}

# 4) Public route table: the 0.0.0.0/0 -> IGW route is what makes a subnet "public".
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = { Name = "lab-public-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# 5) Private route table: it only has the implicit "local" route (traffic inside the VPC).
#    Lab 02 adds a NAT Gateway for outbound internet access.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = { Name = "lab-private-rt" }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

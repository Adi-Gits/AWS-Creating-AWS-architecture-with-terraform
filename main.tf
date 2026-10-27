
provider "aws" {
  region = "eu-north-1" # Update to your desired AWS region
}

# ---------------------------------------------------------------------------------------------------------------------
# 1. VPC
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_vpc" "demo_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "terraform-demo_vpc"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 2. SUBNET (Public Subnet for EC2 Access)
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_subnet" "demo_subnet" {
  vpc_id                  = aws_vpc.demo_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true # Automatically assigns public IP addresses to instances inside this subnet

  tags = {
    Name = "terraform-demo_subnet"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 3. INTERNET GATEWAY
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_internet_gateway" "demo_igw" {
  vpc_id = aws_vpc.demo_vpc.id

  tags = {
    Name = "terraform-demo_igw"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 4. ROUTE TABLE
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_route_table" "demo_RT" {
  vpc_id = aws_vpc.demo_vpc.id

  # Routes all outbound traffic (0.0.0.0/0) through the Internet Gateway
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demo_igw.id
  }

  tags = {
    Name = "terraform-demo_RT"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 5. SUBNET ASSOCIATION WITH ROUTE TABLE
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_route_table_association" "demo_association" {
  subnet_id      = aws_subnet.demo_subnet.id
  route_table_id = aws_route_table.demo_RT.id
}

# ---------------------------------------------------------------------------------------------------------------------
# 6. SECURITY GROUP
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_security_group" "demo_sg" {
  description = "Allow inbound SSH and HTTP traffic"
  vpc_id      = aws_vpc.demo_vpc.id

  # Inbound SSH rule
  ingress {
    description = "Allow SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Scope this down to your specific IP for production security
  }

  # Inbound HTTP rule
  ingress {
    description = "Allow HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound rule allowing all traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-demo_SG"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 7. EC2 INSTANCE
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_instance" "demo_instance" {
  ami           = "ami-021aaf3749be66813"
  instance_type = "t3.micro"

  # Network Configurations
  subnet_id              = aws_subnet.demo_subnet.id
  vpc_security_group_ids = [aws_security_group.demo_sg.id]

  # Optional: attach an existing SSH key pair name to access the instance
  # key_name             = "your-aws-ssh-key-name"

  tags = {
    Name = "tf-ec2"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 8. S3 BUCKET
# ---------------------------------------------------------------------------------------------------------------------
resource "aws_s3_bucket" "demo_bucket" {
  # S3 bucket names must be globally unique across all AWS accounts
  # bucket        = "xfusioncorp-app-storage-bucket-2026"
  
  bucket_prefix ="terraform_demo_infra"
  
  tags = {
    Name = "terraform-demo-bucket"
  }
}



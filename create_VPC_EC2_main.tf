terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "ap-south-1"
}

#1. Create a VPC
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}




#2. Create a VPC
resource "aws_vpc" "myvpc" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "my_vpc"
  }
}

#3. Create a public subnet:

resource "aws_subnet" "pubsubnet" {
  vpc_id     = aws_vpc.myvpc.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "public_Subnet"
  }
}


#4. Create an Internet Gateway:

resource "aws_internet_gateway" "myigw" {
  vpc_id = aws_vpc.myvpc.id

  tags = {
    Name = "my_igw"
  }
}

#5. Create a route table and associate it with the public subnet:
resource "aws_route_table" "myrt" {
  vpc_id = aws_vpc.myvpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myigw.id
  }

  tags = {
    Name = "my_route_table"
  }
}

#6. Associate the route table with the public subnet:

resource "aws_route_table_association" "myrta" {
  subnet_id      = aws_subnet.pubsubnet.id
  route_table_id = aws_route_table.myrt.id
}


# 7. Create a security group that allows inbound SSH traffic:
resource "aws_security_group" "my_sg" {
  name        = "my_security_group"
  description = "Allow SSH traffic"
  vpc_id      = aws_vpc.myvpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my_security_group"
  }
}

# 8. Create an EC2 instance in the public subnet and associate it with the security group:
resource "aws_instance" "my_instance" {
  ami           = "ami-0f559c3642608c138" # Amazon Linux 2 AMI (HVM), SSD Volume Type
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.pubsubnet.id
  vpc_security_group_ids = [aws_security_group.my_sg.id]

  tags = {
    Name = "my_ec2_instance"
  }
}

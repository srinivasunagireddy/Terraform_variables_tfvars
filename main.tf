##Provder Creation###
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.28.0"
    }
  }
}

provider "aws" {
  # Configuration options
}



#############VPC Creation#############
resource "aws_vpc" "Vpc_Terra" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name    = var.vpc_tag
    Service = "Terraform"
  }
}

##Subnet Creation##
resource "aws_subnet" "Public_Subnet_Terra" {
  vpc_id                  = aws_vpc.Vpc_Terra.id
  cidr_block              = var.subnet_cidr_block
  map_public_ip_on_launch = true
  availability_zone       = var.subnet_az

  tags = {
    Name    = var.subnet_tag
    Service = "Terraform"
  }
}

##IGW Creation#
resource "aws_internet_gateway" "Igw_Terra" {
  vpc_id = aws_vpc.Vpc_Terra.id

  tags = {
    Name    = var.igw_tag
    Service = "Terraform"
  }
}

##route table creation##
resource "aws_route_table" "RT_Terra" {
  vpc_id = aws_vpc.Vpc_Terra.id

  route {
    cidr_block = var.rt_cidr_block
    gateway_id = aws_internet_gateway.Igw_Terra.id
  }

  tags = {
    Name    = var.rt_tag
    Service = "Terraform"
  }
}

##route table association creation##
resource "aws_route_table_association" "Public_route_table_asso" {
  subnet_id      = aws_subnet.Public_Subnet_Terra.id
  route_table_id = aws_route_table.RT_Terra.id
}


##Security groups creation##
resource "aws_security_group" "Security_Terra" {
  name        = var.sg_name
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.Vpc_Terra.id

  ingress {

    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]


  }

  egress {

    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]

  }

  tags = {
    Name    = "Security_Terra"
    Service = "Terraform"
  }
}


##EC2 creation##
resource "aws_instance" "Prod_1" {
  ami                         = "ami-0ecb62995f68bb549"
  instance_type               = var.instance_type
  associate_public_ip_address = true
  availability_zone           = var.ec2_az
  key_name                    = var.key
  subnet_id                   = aws_subnet.Public_Subnet_Terra.id
  vpc_security_group_ids      = ["aws_security_group.Security_Terr.id"]

  tags = {
    Name       = var.ec2_tag
    Env        = "Prod"
    Owner      = "Srinivasu"
    CostCenter = "ABCD"
  }
}





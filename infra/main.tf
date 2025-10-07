terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}


# configure Ubuntu machine image
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}

# identify key pair
resource "aws_key_pair" "admin" {
  key_name   = "posts_Assignment2_key"
  public_key = file(var.public_key_path)
}

# fetch the host's public ip
data "external" "user_public_ip" {
  program = ["bash", "-c", "echo '{\"ip\": \"'$(curl -s http://checkip.amazonaws.com)'\"}'"]
}

# Security group for the combined backend instance (backend + database)
resource "aws_security_group" "backend_security_group" {
  name = "backend_security_group"
  description = "Security group for combined backend and database instance"

  # SSH inbound
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow SSH from any IP - adjust for production use
  }

# HTTP inbound for backend service on port 80
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow HTTP from public internet
    description = "HTTP access to backend service on standard port"
  }

  # PostgreSQL inbound (internal communication between containers)
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["172.17.0.0/16"] # Docker bridge network
    description = "PostgreSQL access for container communication"
  }

# All outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

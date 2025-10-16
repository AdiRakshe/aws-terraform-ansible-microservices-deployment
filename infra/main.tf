terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
  backend "s3" {
    bucket = "posts-assignment2"
    key    = "state/terraform.tfstate"
    region = "us-east-1"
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

resource "aws_security_group" "frontend_security_group" {
  name = "frontend_security_group"

  # SSH inbound
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow SSH from any IP - adjust for production use
  }

  # All outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Separate rule for HTTP inbound from Frontend ALB
resource "aws_security_group_rule" "frontend_alb_to_frontend" {
  type                     = "ingress"
  from_port                = 8081
  to_port                  = 8081
  protocol                 = "tcp"
  security_group_id        = aws_security_group.frontend_security_group.id
  source_security_group_id = aws_security_group.frontend_alb_security_group.id
}

# Separate rule for HTTP outbound to Backend ALB
resource "aws_security_group_rule" "frontend_to_backend_alb" {
  type                     = "egress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id        = aws_security_group.frontend_security_group.id
  source_security_group_id = aws_security_group.backend_alb_security_group.id
}

resource "aws_security_group" "backend_security_group" {
  name = "backend_security_group"

  # SSH inbound
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow SSH from any IP - adjust for production use
  }

  # All outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Separate rule for HTTP inbound from Backend ALB
resource "aws_security_group_rule" "backend_alb_to_backend" {
  type                     = "ingress"
  from_port                = 8080
  to_port                  = 8080
  protocol                 = "tcp"
  security_group_id        = aws_security_group.backend_security_group.id
  source_security_group_id = aws_security_group.backend_alb_security_group.id
}

resource "aws_security_group" "backend_alb_security_group" {
  name = "backend_alb_security_group"
}

# Separate rule for HTTP inbound from frontend servers (kept for reference)
resource "aws_security_group_rule" "frontend_to_backend_alb_ingress" {
  type                     = "ingress"
  from_port                = 80
  to_port                  = 80
  protocol                 = "tcp"
  security_group_id        = aws_security_group.backend_alb_security_group.id
  source_security_group_id = aws_security_group.frontend_security_group.id
}

# Separate rule for HTTP outbound to backend servers
resource "aws_security_group_rule" "backend_alb_to_backend_egress" {
  type                     = "egress"
  from_port                = 8080
  to_port                  = 8080
  protocol                 = "tcp"
  security_group_id        = aws_security_group.backend_alb_security_group.id
  source_security_group_id = aws_security_group.backend_security_group.id
}

resource "aws_security_group" "db_security_group" {
  name = "db_security_group"

  # PostgreSQL inbound
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    security_groups = [aws_security_group.backend_security_group.id] # secure port 5432 with the instances that belong to backend_security_group
  }

  # SSH inbound
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # allow SSH from any IP - adjust for production use
  }

  # All outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Allow VPC internal traffic to backend ALB
resource "aws_security_group_rule" "vpc_to_backend_alb" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  security_group_id = aws_security_group.backend_alb_security_group.id
  cidr_blocks       = ["172.31.0.0/16"]  # Default VPC CIDR
  description       = "Allow VPC internal traffic to backend ALB"
}

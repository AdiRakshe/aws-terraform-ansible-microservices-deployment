resource "aws_default_vpc" "default" {
}

resource "aws_default_subnet" "default_az1" {
  availability_zone = "us-east-1a"
}

resource "aws_default_subnet" "default_az2" {
  availability_zone = "us-east-1b"
}

resource "aws_default_subnet" "default_az3" {
  availability_zone = "us-east-1c"
}

resource "aws_default_subnet" "default_az4" {
  availability_zone = "us-east-1d"
}

resource "aws_default_subnet" "default_az5" {
  availability_zone = "us-east-1e"
}

resource "aws_default_subnet" "default_az6" {
  availability_zone = "us-east-1f"
}

resource "aws_security_group" "frontend_alb_security_group" {
  name = "frontend_alb_security_group"

  # HTTP inbound
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP outbound (for health checks to frontend instances)
  egress {
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

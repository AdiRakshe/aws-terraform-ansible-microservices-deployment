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

# create target group
resource "aws_lb_target_group" "posts_tg" {
  name     = "posts-target-group"
  port     = 8081
  protocol = "HTTP"
  vpc_id   = aws_default_vpc.default.id
}

# target group attachment for frontend_server_1
resource "aws_lb_target_group_attachment" "frontend1_tg_attachment" {
  target_group_arn = aws_lb_target_group.posts_tg.arn
  target_id        = aws_instance.frontend_server_1.id
  port             = 8081
}

# target group attachment for frontend_server_2
resource "aws_lb_target_group_attachment" "frontend2_tg_attachment" {
  target_group_arn = aws_lb_target_group.posts_tg.arn
  target_id        = aws_instance.frontend_server_2.id
  port             = 8081
}

# listener
resource "aws_lb_listener" "my_alb_listener" {
  load_balancer_arn = aws_lb.posts_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.posts_tg.arn
  }
}

# application load balancer (take a few minutes to be made)
resource "aws_lb" "posts_alb" {
  name               = "frontend-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.frontend_alb_security_group.id]
  subnets            = [aws_default_subnet.default_az1.id, aws_default_subnet.default_az2.id, aws_default_subnet.default_az3.id, aws_default_subnet.default_az4.id, aws_default_subnet.default_az5.id, aws_default_subnet.default_az6.id]


# sends logs to the s3 bucket
access_logs {
    enabled  = true
    bucket  = "posts-assignment2"
    prefix  = "alb"
  }

  tags = {
    Name = "Frontend_ALB"
  }
}

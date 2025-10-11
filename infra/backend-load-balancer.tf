# Backend Load Balancer Configuration

# crate target group for backend servers
resource "aws_lb_target_group" "backend_tg"
{
  name     = "backend-tg-8080"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_default_vpc.default.id
}


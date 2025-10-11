# Backend Load Balancer Configuration

# create target group for backend servers
resource "aws_lb_target_group" "backend_tg" {
  name     = "backend-tg-8080"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = aws_default_vpc.default.id
}

# target group attachment for backend_server_1
resource "aws_lb_target_group_attachment" "backend1_tg_attachment" {
  target_group_arn = aws_lb_target_group.backend_tg.arn
  target_id        = aws_instance.backend_server_1.id
  port             = 8080
}

# target group attachment for backend_server_2
resource "aws_lb_target_group_attachment" "backend2_tg_attachment" {
  target_group_arn = aws_lb_target_group.backend_tg.arn
  target_id        = aws_instance.backend_server_2.id
  port             = 8080
}

# listener for backend ALB
resource "aws_lb_listener" "backend_alb_listener" {
  load_balancer_arn = aws_lb.backend_alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend_tg.arn
  }
}


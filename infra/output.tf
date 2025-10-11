output "frontend_public_hostnames" {
  value = [aws_instance.frontend_server_1.public_dns, aws_instance.frontend_server_2.public_dns] # output the hostnames of the frontend ec2 instances
}

output "frontend_lb_dns" {
  value = aws_lb.posts_alb.dns_name # output the DNS name of the frontend load balancer
}

output "backend_public_hostnames" {
  value = [aws_instance.backend_server_1.public_dns, aws_instance.backend_server_2.public_dns] # output the hostnames of the backend ec2 instances
}

output "db_public_hostname" {
  value = aws_instance.db_server.public_dns # output the hostname of the db ec2 instance
}

output "backend_lb_dns" {
  value = aws_lb.backend_alb.dns_name # output the DNS name of the backend load balancer
}

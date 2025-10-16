output "frontend1_public_hostname" {
  value = aws_instance.frontend_server_1.public_dns
}

output "frontend2_public_hostname" {
  value = aws_instance.frontend_server_2.public_dns
}

output "frontend_lb_dns" {
  value = aws_lb.posts_alb.dns_name # output the DNS name of the frontend load balancer
}

output "backend1_public_hostname" {
  value = aws_instance.backend_server_1.public_dns
}

output "backend2_public_hostname" {
  value = aws_instance.backend_server_2.public_dns
}

output "db_public_hostname" {
  value = aws_instance.db_server.public_dns # output the hostname of the db ec2 instance
}

output "backend_lb_dns" {
  value = aws_lb.backend_alb.dns_name # output the DNS name of the backend load balancer
}

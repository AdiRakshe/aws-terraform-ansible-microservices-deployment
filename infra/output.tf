output "frontend_public_hostname" {
  value = aws_instance.frontend_server.public_dns # output the hostname of the frontend ec2 instance
}


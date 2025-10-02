output "frontend_public_hostname" {
  value = aws_instance.frontend_server.public_dns # output the hostname of the frontend ec2 instance
}

output "backend_public_hostname" {
  value = aws_instance.backend_server.public_dns # output the hostname of the backend ec2 instance
}

output "db_public_hostname" {
  value = aws_instance.db_server.public_dns # output the hostname of the db ec2 instance
}

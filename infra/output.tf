output "backend_public_hostname" {
  value = aws_instance.backend_server.public_dns # output the hostname of the combined backend ec2 instance
  description = "Public DNS name of the backend server (backend + database)"
}

output "backend_public_ip" {
  value = aws_instance.backend_server.public_ip # output the public IP of the backend instance
  description = "Public IP address of the backend server"
}

output "backend_url" {
  value = "http://${aws_instance.backend_server.public_dns}"
  description = "URL to access the backend service on port 80"
}

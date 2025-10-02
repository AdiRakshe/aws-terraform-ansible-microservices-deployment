resource "local_file" "ansible_inventory" {
    filename = "ansible-inventory.yml"
    content = <<-EOF
      frontend_servers:
        hosts:
          frontend:
            ansible_host: ${aws_instance.frontend_server.public_dns}
      backend_servers:
        hosts:
          backend:
            ansible_host: ${aws_instance.backend_server.public_dns}
      db_servers:
        hosts:
          db:
            ansible_host: ${aws_instance.db_server.public_dns}
    EOF
}

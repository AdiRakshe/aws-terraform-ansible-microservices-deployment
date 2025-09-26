resource "local_file" "ansible_inventory" {
    filename = "ansible-inventory.yml"
    content = <<-EOF
      backend_servers:
        hosts:
          backend:
            ansible_host: ${aws_instance.backend_server.public_dns}
    EOF
}

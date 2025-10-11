resource "local_file" "ansible_inventory" {
    filename = "ansible-inventory.yml"
    content = <<-EOF
      frontend_servers:
        hosts:
          frontend1:
            ansible_host: ${aws_instance.
            frontend_server_1.public_dns}
          frontend2:
            ansible_host: ${aws_instance.
            frontend_server_2.public_dns}
      backend_servers:
        hosts:
          backend1:
            ansible_host: ${aws_instance.
            backend_server_1.public_dns}
          backend2:
            ansible_host: ${aws_instance.
            backend_server_2.public_dns}
      db_servers:
        hosts:
          db:
            ansible_host: ${aws_instance>db_server.public_dns}
    EOF
}

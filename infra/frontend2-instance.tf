# creates AWS frontend instance
resource "aws_instance" "frontend_server_2" {
    ami = data.aws_ami.ubuntu.id
    instance_type = "t2.micro"

    key_name = aws_key_pair.admin.key_name
    security_groups = [aws_security_group.frontend_security_group.name]

    tags = {
      Name = "Posts_Frontend_Server_2"
    }
}

# creates AWS backend instance 1
resource "aws_instance" "backend_server_1" {
    ami = data.aws_ami.ubuntu.id
    instance_type = "t2.micro"

    key_name = aws_key_pair.admin.key_name
    security_groups = [aws_security_group.backend_security_group.name]

    tags = {
      Name = "Posts_Backend_Server_1"
    }
}

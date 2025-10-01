# Creates a single AWS EC2 instance for both backend and database containers
resource "aws_instance" "backend_server" {
    ami = data.aws_ami.ubuntu.id
    instance_type = "t2.micro"

    key_name = aws_key_pair.admin.key_name
    security_groups = [aws_security_group.backend_security_group.name]

    tags = {
      Name = "Posts_Backend_Server"
    }
}

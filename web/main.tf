#ec2 instances

resource "aws_instance" "server" {
  ami = "ami-0a6793a25df710b06"
  instance_type = "t2.micro"
  subnet_id = var.sn
  security_groups = [var.sg]
  
  tags = {
    Name = "myserver"
  }
}
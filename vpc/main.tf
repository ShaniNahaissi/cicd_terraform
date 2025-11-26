#1 vpc, 1 subnet, 1 security group

resource "aws_vpc" "myvpc" {
    cidr_block = "10.0.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support = true

    tags = {
        Name = "myvpc"
    }
}

resource "aws_subnet" "pb_sn"{
    vpc_id = aws_vpc.myvpc.vpc_id
    cidr_block = "10.0.1.0/24"
    # each ec2 instance would get a public ip address automatically
    map_public_ip_on_launch = true
    availability_zone = "eu-central-1a"

    tags = {
        Name = "pb_sn"
    }
}

resource "aws_security_group" "sg" {
    vpc_id = aws_vpc.myvpc.id
    name = "my_sg"
    description = "Public Security"
  
    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}
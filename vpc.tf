resource "aws_vpc" "monitoring_vpc" {
  cidr_block           = "192.168.0.0/24"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "monitoring_vpc"
  }
}

resource "aws_subnet" "monitoring_subnet" {
  cidr_block              = "192.168.0.0/28"
  vpc_id                  = aws_vpc.monitoring_vpc.id
  map_public_ip_on_launch = true
  tags = {
    Name = "monitoring_subnet"
  }
}

resource "aws_internet_gateway" "monitoring_igw" {
  vpc_id = aws_vpc.monitoring_vpc.id
}

resource "aws_route_table" "monitoring_rt" {
  vpc_id = aws_vpc.monitoring_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.monitoring_igw.id
  }

  tags = {
    Name = "monitoring_rt"
  }
}
resource "aws_route_table_association" "monitoring_rt_assoc" {
  route_table_id = aws_route_table.monitoring_rt.id
  subnet_id      = aws_subnet.monitoring_subnet.id
}

resource "aws_security_group" "monitoring_sg" {
  vpc_id = aws_vpc.monitoring_vpc.id
  tags = {
    Name = "monitoring_sg"
  }
  egress {
    to_port     = 22
    from_port   = 22
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "tcp"
  }
  egress {
    to_port     = 80
    from_port   = 8
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "tcp"
  }

  ingress {
    to_port     = 0
    from_port   = 0
    cidr_blocks = ["0.0.0.0/0"]
    protocol    = "-1"
  }
}
resource "aws_instance" "monitoring_ec2" {
  subnet_id              = aws_subnet.monitoring_subnet.id
  ami                    = var.ami_id
  key_name               = var.keyword
  instance_type          = var.instance
  vpc_security_group_ids = [aws_security_group.monitoring_sg.id]

  tags = {
    Name = "monitoring_ec2"
  }
}

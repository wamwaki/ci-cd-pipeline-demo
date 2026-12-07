provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "tf-aws_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    name = "demo-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.tf-aws_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name = "demo-public-subnet"
  }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.tf-aws_vpc.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "demo-private-subnet"
  }
}

resource "aws_security_group" "terra-demo-sg" {
  vpc_id = aws_vpc.tf-aws_vpc.id
  ingress {
    description = "Allow HTTP traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH traffic"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["099720109477"]


  filter {
    name   = "free-tier-eligible"
    values = ["true"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
}
}

resource "aws_instance" "terra-demo-tf" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.terra-demo-sg.id
  ]

  associate_public_ip_address = true

  user_data = <<-EOF
    #!/bin/bash

    dnf update -y
    dnf install -y httpd

    systemctl enable httpd
    systemctl start httpd

    echo "<h1>Hello from EC2 instance. This is the 3rd task completed using a pipeline in task 6.</h1>" > /var/www/html/index.html
  EOF

  tags = {
    Name = "demo-web-server"
  }
}

resource "aws_internet_gateway" "demo-igw" {
  vpc_id = aws_vpc.tf-aws_vpc.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.tf-aws_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demo-igw.id
  }

}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

data "aws_eip" "company" {
  public_ip = var.public_ip
}

resource "aws_eip_association" "web_server" {
  instance_id   = aws_instance.terra-demo-tf.id
  allocation_id = data.aws_eip.company.id

  depends_on = [
    aws_internet_gateway.demo-igw,
    aws_route_table_association.public
  ]
}

terraform {
  backend "s3" {
    bucket       = "demo-assessment-bucket-2026"
    key          = "terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true

  }
}
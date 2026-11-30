terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_vpc" "default" {
  default = true
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

data "aws_ami" "ubuntu_2404" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

resource "aws_security_group" "ansible_lesson" {
  name_prefix = "ansible-lesson-02-"
  description = "Ansible lesson 02 control and managed node access"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from the trusted operator CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  ingress {
    description = "SSH between instances in the Ansible lab"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    self        = true
  }

  dynamic "ingress" {
    for_each = var.http_allowed_cidrs
    content {
      description = "HTTP for the Apache demonstration"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    description = "Outbound access for package installation and administration"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "ansible-lesson-02"
    Environment = "training"
  }
}

resource "aws_instance" "control_node" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_lesson.id]
  associate_public_ip_address = true

  tags = {
    Name = "1-control-node"
    Role = "ansible-control"
  }
}

resource "aws_instance" "amazon_linux_nodes" {
  count                       = 2
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_lesson.id]
  associate_public_ip_address = true

  tags = {
    Name = "${count.index + 2}-node${count.index + 1}"
    Role = "ansible-managed"
  }
}

resource "aws_instance" "ubuntu_node" {
  ami                         = data.aws_ami.ubuntu_2404.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_lesson.id]
  associate_public_ip_address = true

  tags = {
    Name = "4-node3"
    Role = "ansible-managed"
  }
}

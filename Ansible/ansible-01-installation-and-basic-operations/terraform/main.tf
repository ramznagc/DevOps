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

data "aws_ami" "ubuntu_2204" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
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

resource "aws_security_group" "ansible_lab" {
  name_prefix = "ansible-lab-"
  description = "Ansible training lab access"
  vpc_id      = data.aws_vpc.default.id

  # SSH access to the control node from the operator's trusted IP/CIDR.
  ingress {
    description = "SSH from operator"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  # Managed nodes accept SSH from instances attached to this same security group.
  ingress {
    description     = "SSH between Ansible lab instances"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    self            = true
  }

  # HTTP is opened for the Nginx demonstration. Restrict this for non-lab use.
  ingress {
    description = "HTTP demo"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.http_allowed_cidrs
  }

  egress {
    description = "Outbound access"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "ansible-lab-security-group"
    Environment = "training"
  }
}

resource "aws_instance" "control_node" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_lab.id]
  associate_public_ip_address = true

  tags = {
    Name = "control_node"
    Role = "ansible-control"
  }
}

resource "aws_instance" "amazon_linux_nodes" {
  count                       = 2
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_lab.id]
  associate_public_ip_address = true

  tags = {
    Name = "node_${count.index + 1}"
    Role = "ansible-managed"
  }
}

resource "aws_instance" "ubuntu_node" {
  ami                         = data.aws_ami.ubuntu_2204.id
  instance_type               = var.instance_type
  key_name                    = var.key_name
  vpc_security_group_ids      = [aws_security_group.ansible_lab.id]
  associate_public_ip_address = true

  tags = {
    Name = "node_3"
    Role = "ansible-managed"
  }
}

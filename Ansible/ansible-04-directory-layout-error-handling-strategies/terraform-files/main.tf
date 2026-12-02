terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.2"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  user = "ansible-lab"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "lab" {
  name        = "ansible-lesson-04-${local.user}"
  description = "Restricted access for the Ansible lesson 04 lab."

  ingress {
    description = "SSH from the student's trusted public IP."
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  ingress {
    description = "HTTP access for the Phonebook demo."
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "MySQL access only from instances in this lab security group."
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ansible-lesson-04-${local.user}"
  }
}

resource "aws_instance" "nodes" {
  count                  = var.num
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = count.index == 0 ? var.control-node-type : var.worker-node-type
  key_name               = var.mykey
  vpc_security_group_ids = [aws_security_group.lab.id]

  tags = {
    Name = "${var.tags[count.index]}-${local.user}"
  }
}

# Fourth host for the Amazon Linux / APT failure demonstration.
resource "aws_instance" "node3" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.worker-node-type
  key_name               = var.mykey
  vpc_security_group_ids = [aws_security_group.lab.id]

  tags = {
    Name = "node3-${local.user}"
  }
}

resource "null_resource" "configure_controller" {
  depends_on = [aws_instance.nodes, aws_instance.node3]

  connection {
    type        = "ssh"
    host        = aws_instance.nodes[0].public_ip
    user        = "ubuntu"
    private_key = file(pathexpand("~/.ssh/${var.mykey}.pem"))
  }

  provisioner "file" {
    source      = "${path.module}/ansible.cfg"
    destination = "/home/ubuntu/.ansible.cfg"
  }

  # Lab convenience only: copies private key material to the controller.
  # Terraform provisioners/state are not a production secret-delivery system.
  provisioner "file" {
    source      = pathexpand("~/.ssh/${var.mykey}.pem")
    destination = "/home/ubuntu/${var.mykey}.pem"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo hostnamectl set-hostname Control-Node",
      "sudo apt-get update -y",
      "sudo apt-get install -y ansible",
      "chmod 400 /home/ubuntu/${var.mykey}.pem",
      "printf '[servers]\\n' > /home/ubuntu/inventory.ini",
      "printf 'db_server ansible_host=${aws_instance.nodes[1].private_ip} ansible_user=ubuntu ansible_ssh_private_key_file=/home/ubuntu/${var.mykey}.pem\\n' >> /home/ubuntu/inventory.ini",
      "printf 'web_server ansible_host=${aws_instance.nodes[2].private_ip} ansible_user=ubuntu ansible_ssh_private_key_file=/home/ubuntu/${var.mykey}.pem\\n' >> /home/ubuntu/inventory.ini",
      "printf 'node3 ansible_host=${aws_instance.node3.private_ip} ansible_user=ec2-user ansible_ssh_private_key_file=/home/ubuntu/${var.mykey}.pem\\n' >> /home/ubuntu/inventory.ini",
      "chmod 600 /home/ubuntu/inventory.ini"
    ]
  }
}

output "controlnodeip" {
  description = "Public IPv4 address of the Ansible controller."
  value       = aws_instance.nodes[0].public_ip
}

output "managed_node_private_ips" {
  description = "Private IP addresses of the managed lab nodes."
  value = {
    db_server = aws_instance.nodes[1].private_ip
    web_server = aws_instance.nodes[2].private_ip
    node3 = aws_instance.node3.private_ip
  }
}

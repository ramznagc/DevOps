terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
    null = { source = "hashicorp/null", version = "~> 3.2" }
  }
}
provider "aws" { region = var.region }
locals { user = "ansible-roles-lab" }

resource "aws_security_group" "tf-sec-gr" {
  name = "ansible-roles-sec-group-${local.user}"
  description = "Security group for the Ansible 05 roles lab."
  ingress {
    description = "SSH from trusted public IP."
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }
  ingress {
    description = "HTTP for web-server exercises."
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = var.mysecgr }
}

resource "aws_instance" "nodes" {
  count = var.num
  ami = var.myami[count.index]
  instance_type = count.index == 0 ? var.control-node-type : var.worker-node-type
  key_name = var.mykey
  vpc_security_group_ids = [aws_security_group.tf-sec-gr.id]
  tags = { Name = "${var.tags[count.index]}-${local.user}" }
}

resource "null_resource" "config" {
  depends_on = [aws_instance.nodes]
  connection {
    type = "ssh"
    host = aws_instance.nodes[0].public_ip
    user = "ec2-user"
    private_key = file(pathexpand("~/.ssh/${var.mykey}.pem"))
  }
  provisioner "file" {
    source = "${path.module}/ansible.cfg"
    destination = "/home/ec2-user/.ansible.cfg"
  }
  # Lab-only convenience: this copies private key material to the controller.
  # Terraform provisioners/state are not a production secret-delivery system.
  provisioner "file" {
    source = pathexpand("~/.ssh/${var.mykey}.pem")
    destination = "/home/ec2-user/${var.mykey}.pem"
  }
  provisioner "remote-exec" {
    inline = [
      "sudo hostnamectl set-hostname Control-Node",
      "sudo dnf update -y",
      "sudo dnf install -y ansible",
      "chmod 400 /home/ec2-user/${var.mykey}.pem",
      "printf '[servers]\\n' > /home/ec2-user/inventory.txt",
      "printf 'web_server_1 ansible_host=${aws_instance.nodes[1].private_ip} ansible_user=ec2-user ansible_ssh_private_key_file=/home/ec2-user/${var.mykey}.pem\\n' >> /home/ec2-user/inventory.txt",
      "printf 'web_server_2 ansible_host=${aws_instance.nodes[2].private_ip} ansible_user=ubuntu ansible_ssh_private_key_file=/home/ec2-user/${var.mykey}.pem\\n' >> /home/ec2-user/inventory.txt",
      "chmod 600 /home/ec2-user/inventory.txt"
    ]
  }
}
output "controlnodeip" {
  description = "Public IPv4 address of the Ansible control node."
  value = aws_instance.nodes[0].public_ip
}
output "privates" {
  description = "Private IP addresses in the configured AMI order."
  value = aws_instance.nodes[*].private_ip
}

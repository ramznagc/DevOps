output "control_node" {
  description = "Public and private addresses for the Ansible control node."
  value = {
    public_ip  = aws_instance.control_node.public_ip
    private_ip = aws_instance.control_node.private_ip
  }
}

output "amazon_linux_nodes" {
  description = "Addresses for the two Amazon Linux managed nodes."
  value = {
    for index, instance in aws_instance.amazon_linux_nodes :
    "node${index + 1}" => {
      public_ip  = instance.public_ip
      private_ip = instance.private_ip
    }
  }
}

output "ubuntu_node" {
  description = "Addresses for the Ubuntu managed node."
  value = {
    public_ip  = aws_instance.ubuntu_node.public_ip
    private_ip = aws_instance.ubuntu_node.private_ip
  }
}

output "security_group_id" {
  description = "Security group attached to all lab instances."
  value       = aws_security_group.ansible_lesson.id
}

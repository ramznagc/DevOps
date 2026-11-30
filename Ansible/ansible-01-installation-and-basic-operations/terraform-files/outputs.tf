output "control_node_public_ip" {
  description = "Public IPv4 address of the Ansible control node."
  value       = aws_instance.control_node.public_ip
}

output "control_node_private_ip" {
  description = "Private IPv4 address of the Ansible control node."
  value       = aws_instance.control_node.private_ip
}

output "amazon_linux_nodes" {
  description = "Public and private IP addresses for the two Amazon Linux managed nodes."
  value = {
    for index, instance in aws_instance.amazon_linux_nodes :
    "node_${index + 1}" => {
      public_ip  = instance.public_ip
      private_ip = instance.private_ip
    }
  }
}

output "ubuntu_node" {
  description = "Public and private IP addresses for the Ubuntu managed node."
  value = {
    public_ip  = aws_instance.ubuntu_node.public_ip
    private_ip = aws_instance.ubuntu_node.private_ip
  }
}

output "security_group_id" {
  description = "Security group shared by the Ansible lab instances."
  value       = aws_security_group.ansible_lab.id
}

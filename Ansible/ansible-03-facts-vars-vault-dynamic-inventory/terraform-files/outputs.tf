output "control_node_public_ip" {
  description = "Public IPv4 address of the Ansible control node"
  value       = aws_instance.nodes[0].public_ip
}

output "managed_nodes_private_ips" {
  description = "Private IPv4 addresses of the two managed nodes"
  value       = [for instance in aws_instance.nodes : instance.private_ip][1:3]
}

output "instance_public_ips" {
  description = "Public IPv4 addresses of all lab instances"
  value       = [for instance in aws_instance.nodes : instance.public_ip]
}

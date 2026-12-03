variable "region" { type = string default = "us-east-1" }
variable "mykey" { description = "Existing EC2 key pair name." type = string }
variable "tags" {
  type = list(string)
  default = ["control_node", "web_server_1", "web_server_2"]
  validation {
    condition = length(var.tags) == 3
    error_message = "Exactly three instance names are required."
  }
}
variable "myami" {
  description = "AMI IDs in order: Amazon Linux 2023, RHEL 9, Ubuntu 22.04."
  type = list(string)
  validation {
    condition = length(var.myami) == 3 && alltrue([for id in var.myami : can(regex("^ami-[0-9a-f]+$", id))])
    error_message = "Provide exactly three valid AMI IDs in the documented order."
  }
}
variable "control-node-type" { type = string default = "t2.micro" }
variable "worker-node-type" { type = string default = "t2.micro" }
variable "num" {
  type = number
  default = 3
  validation {
    condition = var.num == 3
    error_message = "This lab expects exactly three instances."
  }
}
variable "mysecgr" { type = string default = "ansible-session5-sec-gr" }
variable "ssh_allowed_cidr" {
  description = "Trusted public IPv4 CIDR allowed to SSH, usually your-ip/32."
  type = string
  validation {
    condition = can(cidrnetmask(var.ssh_allowed_cidr))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR."
  }
}

variable "region" {
  description = "AWS region for the lesson environment."
  type        = string
  default     = "us-east-1"
}

variable "mykey" {
  description = "Name of an existing EC2 key pair."
  type        = string
}

variable "tags" {
  description = "Names for controller, database and web instances."
  type        = list(string)
  default     = ["control_node", "db_server", "web_server"]

  validation {
    condition     = length(var.tags) == 3
    error_message = "Provide exactly three instance names."
  }
}

variable "control-node-type" {
  description = "EC2 instance type for the Ansible controller."
  type        = string
  default     = "t3a.medium"
}

variable "worker-node-type" {
  description = "EC2 instance type for managed nodes."
  type        = string
  default     = "t2.medium"
}

variable "num" {
  description = "Number of Ubuntu nodes: controller, database and web."
  type        = number
  default     = 3

  validation {
    condition     = var.num == 3
    error_message = "This lesson expects exactly three Ubuntu nodes."
  }
}

variable "ssh_allowed_cidr" {
  description = "Trusted public IPv4 CIDR allowed to SSH, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR."
  }
}

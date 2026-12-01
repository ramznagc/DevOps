variable "region" {
  description = "AWS region for the Ansible lab"
  type        = string
  default     = "us-east-1"
}

variable "key_pair_name" {
  description = "Existing EC2 key pair name"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.medium"
}

variable "instance_names" {
  description = "Names for control node and two managed nodes"
  type        = list(string)
  default     = ["control-node", "node-1", "node-2"]

  validation {
    condition     = length(var.instance_names) == 3
    error_message = "Exactly three instance names are required."
  }
}

variable "ssh_allowed_cidr" {
  description = "Trusted public IPv4 CIDR allowed to SSH to the instances (for example, 203.0.113.10/32)"
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR."
  }
}

variable "http_allowed_cidrs" {
  description = "CIDR ranges allowed to access HTTP; leave empty when HTTP is not needed"
  type        = list(string)
  default     = []
}

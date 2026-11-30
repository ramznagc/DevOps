variable "aws_region" {
  description = "AWS region for the Ansible lesson infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair in the selected AWS region."
  type        = string
  nullable    = false
}

variable "instance_type" {
  description = "EC2 instance type used by all four lab machines."
  type        = string
  default     = "t3.micro"
}

variable "ssh_allowed_cidr" {
  description = "Trusted operator IPv4 CIDR, for example 203.0.113.10/32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR block."
  }
}

variable "http_allowed_cidrs" {
  description = "CIDR blocks permitted to access the temporary Apache demo. Keep empty unless needed."
  type        = list(string)
  default     = []
}

variable "aws_region" {
  description = "AWS region in which the Ansible lab will be created."
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair in the selected AWS region."
  type        = string
  nullable    = false
}

variable "instance_type" {
  description = "EC2 instance type used for all lab machines."
  type        = string
  default     = "t3.micro"
}

variable "ssh_allowed_cidr" {
  description = "Trusted operator public IP in CIDR notation, for example 203.0.113.10/32."
  type        = string
  default     = "127.0.0.1/32"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR block."
  }
}

variable "http_allowed_cidrs" {
  description = "CIDR blocks allowed to access the Nginx HTTP demonstration."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

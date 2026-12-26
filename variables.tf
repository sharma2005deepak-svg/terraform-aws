variable "aws_region" {
  description = "AWS region in which the EC2 instance will be created."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name prefix for project resources."
  type        = string
  default     = "terraform-github-actions-demo"
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "my_ip_cidr" {
  description = "Your public IPv4 address in CIDR notation, e.g. 203.0.113.10/32. Used only if SSH is enabled."
  type        = string
  default     = "0.0.0.0/32"
}

variable "enable_ssh" {
  description = "Enable SSH ingress. Keep false unless you need SSH access."
  type        = bool
  default     = false
}

variable "key_name" {
  description = "Existing EC2 key pair name. Required only when enable_ssh is true."
  type        = string
  default     = null
  nullable    = true
}


variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "VPC IP address range"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Public subnet IP range"
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "Private subnet IP range"
  type        = string
  default     = "10.0.2.0/24"
}

variable "my_ip" {
  description = "my ip"
  default     = "192.168.100.235/32"
}

variable "public_ip" {
  description = "elastic public ip"
  default     = "3.85.158.103"
}
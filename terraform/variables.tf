variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

# TODO 5: variable "my_ip_cidr": your public IP as a /32 (curl -s https://checkip.amazonaws.com).
#         It must have NO default value. Add a validation block that rejects anything that is not a valid CIDR.

variable "my_ip_cidr" {
  description = "My public IPv4 address as a /32 CIDR block"
  type        = string

  validation {
    condition     = can(cidrhost(var.my_ip_cidr, 0))
    error_message = "Must be a valid IPv4 CIDR block (e.g. 203.0.113.10/32)."
  }
}


variable "prefix" {
  type        = string
  description = "Naming prefix, e.g. \"<project>-<environment>\""
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for the public subnet"
}

variable "availability_zone" {
  type        = string
  description = "AZ for the public subnet"
}

variable "common_tags" {
  type        = map(string)
  description = "Tags applied to every resource in this module"
}

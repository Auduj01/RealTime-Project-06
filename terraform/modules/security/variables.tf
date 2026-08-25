variable "prefix" {
  type        = string
  description = "Naming prefix, e.g. \"<project>-<environment>\""
}

variable "vpc_id" {
  type        = string
  description = "VPC these security groups belong to"
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block, used for VPC-internal-only ingress rules"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR block allowed to reach SSH and admin UIs from outside the VPC"
}

variable "common_tags" {
  type        = map(string)
  description = "Tags applied to every resource in this module"
}

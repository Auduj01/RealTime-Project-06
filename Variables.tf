variable "aws_region" {
  type        = string
  description = "AWS region to deploy into"
  default     = "ap-southeast-2"
}

variable "project" {
  type        = string
  description = "Project name used for tagging and naming"
  default     = "devops-project-06"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for the public subnet"
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  type        = string
  description = "AZ for the public subnet"
  default     = "ap-southeast-2a"
}

variable "key_pair_name" {
  type        = string
  description = "Name of the existing EC2 key pair for SSH access"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR block allowed to SSH into instances"
  default     = "0.0.0.0/0" # Restrict to your IP in production
}

variable "instance_types" {
  type = object({
    ansible_controller = string
    jenkins_master     = string
    jenkins_agent      = string
    sonarqube          = string
    prometheus         = string
    grafana            = string
  })
  description = "EC2 instance types per role"
  default = {
    ansible_controller = "t3.micro"
    jenkins_master     = "t3.medium"
    jenkins_agent      = "t3.medium"
    sonarqube          = "t3.medium"
    prometheus         = "t3.micro"
    grafana            = "t3.micro"
  }
}

variable "prefix" {
  type        = string
  description = "Naming prefix, e.g. \"<project>-<environment>\""
}

variable "subnet_id" {
  type        = string
  description = "Subnet to launch every instance into"
}

variable "key_pair_name" {
  type        = string
  description = "Name of the existing EC2 key pair for SSH access"
}

variable "security_group_ids" {
  type = object({
    ansible_controller = string
    jenkins_master     = string
    jenkins_agent      = string
    sonarqube          = string
    prometheus         = string
    grafana            = string
  })
  description = "Security group ID per role, from the security module"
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
  description = "EC2 instance type per role"
}

variable "common_tags" {
  type        = map(string)
  description = "Tags applied to every resource in this module"
}

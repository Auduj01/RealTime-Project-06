aws_region         = "ap-southeast-2"
project            = "devops-project-06"
environment        = "dev"
vpc_cidr           = "10.0.0.0/16"
public_subnet_cidr = "10.0.1.0/24"
availability_zone  = "ap-southeast-2a"
key_pair_name      = "devops-project-06"  # Replace with your actual key pair name
allowed_ssh_cidr   = "49.180.45.229/32"            # Replace with your actual IP e.g. "203.1.2.3/32"

instance_types = {
  ansible_controller = "t3.micro"
  jenkins_master     = "t3.medium"
  jenkins_agent      = "t3.medium"
  sonarqube          = "t3.medium"
  prometheus         = "t3.micro"
  grafana            = "t3.micro"
}

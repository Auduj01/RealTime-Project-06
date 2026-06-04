# ─────────────────────────────────────────────
# Resolved AMI
# ─────────────────────────────────────────────
output "ami_id_used" {
  description = "Amazon Linux 2023 AMI ID resolved at plan time"
  value       = data.aws_ami.amazon_linux_2023.id
}

# ─────────────────────────────────────────────
# VPC
# ─────────────────────────────────────────────
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "Public subnet ID"
  value       = aws_subnet.public.id
}

# ─────────────────────────────────────────────
# Ansible Controller
# ─────────────────────────────────────────────
output "ansible_controller_public_ip" {
  description = "Public IP of the Ansible Controller"
  value       = aws_instance.ansible_controller.public_ip
}

output "ansible_controller_instance_id" {
  description = "Instance ID of the Ansible Controller"
  value       = aws_instance.ansible_controller.id
}

# ─────────────────────────────────────────────
# Jenkins Master
# ─────────────────────────────────────────────
output "jenkins_master_public_ip" {
  description = "Public IP of the Jenkins Master"
  value       = aws_instance.jenkins_master.public_ip
}

output "jenkins_master_url" {
  description = "Jenkins Master UI URL"
  value       = "http://${aws_instance.jenkins_master.public_ip}:8080"
}

output "jenkins_master_instance_id" {
  description = "Instance ID of the Jenkins Master"
  value       = aws_instance.jenkins_master.id
}

# ─────────────────────────────────────────────
# Jenkins Agent
# ─────────────────────────────────────────────
output "jenkins_agent_public_ip" {
  description = "Public IP of the Jenkins Agent"
  value       = aws_instance.jenkins_agent.public_ip
}

output "jenkins_agent_instance_id" {
  description = "Instance ID of the Jenkins Agent"
  value       = aws_instance.jenkins_agent.id
}

# ─────────────────────────────────────────────
# SonarQube
# ─────────────────────────────────────────────
output "sonarqube_public_ip" {
  description = "Public IP of SonarQube"
  value       = aws_instance.sonarqube.public_ip
}

output "sonarqube_url" {
  description = "SonarQube UI URL"
  value       = "http://${aws_instance.sonarqube.public_ip}:9000"
}

output "sonarqube_instance_id" {
  description = "Instance ID of SonarQube"
  value       = aws_instance.sonarqube.id
}

# ─────────────────────────────────────────────
# Prometheus
# ─────────────────────────────────────────────
output "prometheus_public_ip" {
  description = "Public IP of Prometheus"
  value       = aws_instance.prometheus.public_ip
}

output "prometheus_url" {
  description = "Prometheus UI URL"
  value       = "http://${aws_instance.prometheus.public_ip}:9090"
}

output "prometheus_instance_id" {
  description = "Instance ID of Prometheus"
  value       = aws_instance.prometheus.id
}

# ─────────────────────────────────────────────
# Grafana
# ─────────────────────────────────────────────
output "grafana_public_ip" {
  description = "Public IP of Grafana"
  value       = aws_instance.grafana.public_ip
}

output "grafana_url" {
  description = "Grafana UI URL"
  value       = "http://${aws_instance.grafana.public_ip}:3000"
}

output "grafana_instance_id" {
  description = "Instance ID of Grafana"
  value       = aws_instance.grafana.id
}

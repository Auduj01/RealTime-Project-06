output "security_group_ids" {
  description = "Map of role -> security group ID, for the compute module to consume"
  value = {
    ansible_controller = aws_security_group.ansible_controller.id
    jenkins_master     = aws_security_group.jenkins_master.id
    jenkins_agent      = aws_security_group.jenkins_agent.id
    sonarqube          = aws_security_group.sonarqube.id
    prometheus         = aws_security_group.prometheus.id
    grafana            = aws_security_group.grafana.id
  }
}

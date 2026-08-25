output "ami_id_used" {
  description = "Amazon Linux 2023 AMI ID resolved at plan time"
  value       = module.compute.ami_id_used
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_id" {
  value = module.network.public_subnet_id
}

output "instance_ids" {
  description = "Map of role -> EC2 instance ID"
  value       = module.compute.instance_ids
}

output "public_ips" {
  description = "Map of role -> public IP"
  value       = module.compute.public_ips
}

output "service_urls" {
  description = "Convenience map of role -> UI URL, for roles that expose one"
  value = {
    jenkins    = "http://${module.compute.public_ips["jenkins_master"]}:8080"
    sonarqube  = "http://${module.compute.public_ips["sonarqube"]}:9000"
    prometheus = "http://${module.compute.public_ips["prometheus"]}:9090"
    grafana    = "http://${module.compute.public_ips["grafana"]}:3000"
  }
}

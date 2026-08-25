output "ami_id_used" {
  description = "Amazon Linux 2023 AMI ID resolved at plan time"
  value       = data.aws_ami.amazon_linux_2023.id
}

output "instance_ids" {
  description = "Map of role -> EC2 instance ID"
  value       = { for role, inst in aws_instance.this : role => inst.id }
}

output "public_ips" {
  description = "Map of role -> public IP"
  value       = { for role, inst in aws_instance.this : role => inst.public_ip }
}

# ─────────────────────────────────────────────
# Dynamic AMI — always fetches latest
# Amazon Linux 2023 in the configured region
# ─────────────────────────────────────────────
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

locals {
  roles = {
    ansible_controller = { instance_type = var.instance_types.ansible_controller, sg = var.security_group_ids.ansible_controller }
    jenkins_master     = { instance_type = var.instance_types.jenkins_master, sg = var.security_group_ids.jenkins_master }
    jenkins_agent      = { instance_type = var.instance_types.jenkins_agent, sg = var.security_group_ids.jenkins_agent }
    sonarqube          = { instance_type = var.instance_types.sonarqube, sg = var.security_group_ids.sonarqube }
    prometheus         = { instance_type = var.instance_types.prometheus, sg = var.security_group_ids.prometheus }
    grafana            = { instance_type = var.instance_types.grafana, sg = var.security_group_ids.grafana }
  }
}

resource "aws_instance" "this" {
  for_each = local.roles

  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = each.value.instance_type
  subnet_id              = var.subnet_id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [each.value.sg]

  # AVD-AWS-0028: require IMDSv2 (session tokens) -- IMDSv1 is a known SSRF
  # pivot point into instance credentials.
  metadata_options {
    http_tokens   = "required"
    http_endpoint = "enabled"
  }

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
    encrypted             = true # AVD-AWS-0131
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-${replace(each.key, "_", "-")}"
    Role = replace(each.key, "_", "-")
  })
}

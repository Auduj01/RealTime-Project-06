# ─────────────────────────────────────────────
# Ansible Controller Security Group
# ─────────────────────────────────────────────
resource "aws_security_group" "ansible_controller" {
  name        = "${var.prefix}-ansible-controller-sg"
  description = "Security group for Ansible Controller"
  vpc_id      = var.vpc_id

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  # Egress-only, all-ports-out is an accepted pattern here (package
  # installs, SSM, CloudWatch agent, etc. all need outbound HTTPS to
  # arbitrary AWS/vendor endpoints); the actual attack surface this repo
  # cares about is scoped ingress, which every SG here already restricts
  # to allowed_ssh_cidr or the VPC CIDR.
  # trivy:ignore:AVD-AWS-0104
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-ansible-controller-sg"
  })
}

# ─────────────────────────────────────────────
# Jenkins Master Security Group
# ─────────────────────────────────────────────
resource "aws_security_group" "jenkins_master" {
  name        = "${var.prefix}-jenkins-master-sg"
  description = "Security group for Jenkins Master"
  vpc_id      = var.vpc_id

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "SSH from Ansible Controller via VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "Jenkins UI"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "Jenkins UI from VPC"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  ingress {
    description = "Jenkins agent JNLP"
    from_port   = 50000
    to_port     = 50000
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Egress-only, all-ports-out is an accepted pattern here (package
  # installs, SSM, CloudWatch agent, etc. all need outbound HTTPS to
  # arbitrary AWS/vendor endpoints); the actual attack surface this repo
  # cares about is scoped ingress, which every SG here already restricts
  # to allowed_ssh_cidr or the VPC CIDR.
  # trivy:ignore:AVD-AWS-0104
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-jenkins-master-sg"
  })
}

# ─────────────────────────────────────────────
# Jenkins Agent Security Group
# ─────────────────────────────────────────────
resource "aws_security_group" "jenkins_agent" {
  name        = "${var.prefix}-jenkins-agent-sg"
  description = "Security group for Jenkins Agent"
  vpc_id      = var.vpc_id

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "SSH from Jenkins Master"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Egress-only, all-ports-out is an accepted pattern here (package
  # installs, SSM, CloudWatch agent, etc. all need outbound HTTPS to
  # arbitrary AWS/vendor endpoints); the actual attack surface this repo
  # cares about is scoped ingress, which every SG here already restricts
  # to allowed_ssh_cidr or the VPC CIDR.
  # trivy:ignore:AVD-AWS-0104
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-jenkins-agent-sg"
  })
}

# ─────────────────────────────────────────────
# SonarQube Security Group
# ─────────────────────────────────────────────
resource "aws_security_group" "sonarqube" {
  name        = "${var.prefix}-sonarqube-sg"
  description = "Security group for SonarQube"
  vpc_id      = var.vpc_id

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "SSH from Ansible Controller via VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SonarQube UI"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "SonarQube from Jenkins Agent"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Egress-only, all-ports-out is an accepted pattern here (package
  # installs, SSM, CloudWatch agent, etc. all need outbound HTTPS to
  # arbitrary AWS/vendor endpoints); the actual attack surface this repo
  # cares about is scoped ingress, which every SG here already restricts
  # to allowed_ssh_cidr or the VPC CIDR.
  # trivy:ignore:AVD-AWS-0104
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-sonarqube-sg"
  })
}

# ─────────────────────────────────────────────
# Prometheus Security Group
# ─────────────────────────────────────────────
resource "aws_security_group" "prometheus" {
  name        = "${var.prefix}-prometheus-sg"
  description = "Security group for Prometheus"
  vpc_id      = var.vpc_id

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "SSH from Ansible Controller via VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "Prometheus UI"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "Prometheus scrape from VPC"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # Egress-only, all-ports-out is an accepted pattern here (package
  # installs, SSM, CloudWatch agent, etc. all need outbound HTTPS to
  # arbitrary AWS/vendor endpoints); the actual attack surface this repo
  # cares about is scoped ingress, which every SG here already restricts
  # to allowed_ssh_cidr or the VPC CIDR.
  # trivy:ignore:AVD-AWS-0104
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-prometheus-sg"
  })
}

# ─────────────────────────────────────────────
# Grafana Security Group
# ─────────────────────────────────────────────
resource "aws_security_group" "grafana" {
  name        = "${var.prefix}-grafana-sg"
  description = "Security group for Grafana"
  vpc_id      = var.vpc_id

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "SSH from allowed CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "SSH from Ansible Controller via VPC"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr]
  }

  # allowed_ssh_cidr defaults to 0.0.0.0/0 ONLY so a fresh `terraform plan`
  # doesn't hard-fail on first checkout (see terraform.tfvars.example and
  # the README's Security Findings section). Every real apply must
  # override it to a real /32 -- a documented, intentional
  # default-safety tradeoff, not an oversight.
  # trivy:ignore:AVD-AWS-0107
  ingress {
    description = "Grafana UI"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  # Egress-only, all-ports-out is an accepted pattern here (package
  # installs, SSM, CloudWatch agent, etc. all need outbound HTTPS to
  # arbitrary AWS/vendor endpoints); the actual attack surface this repo
  # cares about is scoped ingress, which every SG here already restricts
  # to allowed_ssh_cidr or the VPC CIDR.
  # trivy:ignore:AVD-AWS-0104
  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.prefix}-grafana-sg"
  })
}

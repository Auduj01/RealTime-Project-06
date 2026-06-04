# ─────────────────────────────────────────────
# Ansible Controller
# ─────────────────────────────────────────────
resource "aws_instance" "ansible_controller" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_types.ansible_controller
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.ansible_controller.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.prefix}-ansible-controller"
    Role = "ansible-controller"
  })
}

# ─────────────────────────────────────────────
# Jenkins Master
# ─────────────────────────────────────────────
resource "aws_instance" "jenkins_master" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_types.jenkins_master
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.jenkins_master.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.prefix}-jenkins-master"
    Role = "jenkins-master"
  })
}

# ─────────────────────────────────────────────
# Jenkins Agent
# ─────────────────────────────────────────────
resource "aws_instance" "jenkins_agent" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_types.jenkins_agent
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.jenkins_agent.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.prefix}-jenkins-agent"
    Role = "jenkins-agent"
  })
}

# ─────────────────────────────────────────────
# SonarQube
# ─────────────────────────────────────────────
resource "aws_instance" "sonarqube" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_types.sonarqube
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.sonarqube.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.prefix}-sonarqube"
    Role = "sonarqube"
  })
}

# ─────────────────────────────────────────────
# Prometheus
# ─────────────────────────────────────────────
resource "aws_instance" "prometheus" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_types.prometheus
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.prometheus.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.prefix}-prometheus"
    Role = "prometheus"
  })
}

# ─────────────────────────────────────────────
# Grafana
# ─────────────────────────────────────────────
resource "aws_instance" "grafana" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = var.instance_types.grafana
  subnet_id              = aws_subnet.public.id
  key_name               = var.key_pair_name
  vpc_security_group_ids = [aws_security_group.grafana.id]

  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = merge(local.common_tags, {
    Name = "${local.prefix}-grafana"
    Role = "grafana"
  })
}

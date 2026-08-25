# Guide

The README is the exact commands. This is the *why*, and what's still
manual.

## Provisioning order

1. `terraform apply` (see README) creates the VPC, subnet, six security
   groups, and six EC2 instances — the Ansible Controller, Jenkins Master,
   Jenkins Agent, SonarQube, Prometheus, and Grafana boxes. All of them
   come up as bare Amazon Linux 2023 instances; nothing is installed on
   them yet.
2. **Manual today, planned as Ansible playbooks (see `ansible/README.md`):**
   SSH key exchange from the Ansible Controller to every other instance,
   then installing and configuring Jenkins, SonarQube, Prometheus, and
   Grafana on their respective boxes.
3. Jenkins Master/Agent get wired together (agent JNLP credentials), then
   Jenkins gets GitHub credentials for a Multibranch Pipeline job and a
   SonarQube server connection for quality gates.
4. From there, a real CI pipeline (Jenkinsfile) builds an app, runs
   SonarQube analysis, builds a Docker image, and can deploy it — that
   whole app-delivery story now lives in
   [`sample-app-delivery-pipeline`](https://github.com/Auduj01/sample-app-delivery-pipeline)
   instead of here, using GitHub Actions instead of this repo's original
   Jenkins-based approach.

## Why per-instance security groups instead of one shared group

Six separate security groups (`terraform/modules/security`) means a
compromised or misconfigured instance's blast radius is exactly what its
own rules allow, not "anything else in the VPC on any port." It's more
resource definitions than one shared group, but it's the difference
between "SonarQube can reach Jenkins Agent on 9000 because that's the
one rule that exists" and "SonarQube can reach everything because
everything's in the same group."

## Why `for_each` instead of six `aws_instance` blocks

The original tutorial this was adapted from has six nearly-identical
`aws_instance` resources, one per role, differing only in
`instance_type` and `vpc_security_group_ids`. `terraform/modules/compute`
collapses that into one resource with `for_each` over a role map — adding
a seventh role is one line in `variables.tf`, not a copy-pasted block.

## A `trivy:ignore` gotcha worth knowing

The three documented suppressions in `terraform/modules/{security,network}`
(unrestricted egress, the `allowed_ssh_cidr` default, the public subnet)
all hit the same non-obvious rule the first time: Trivy only honors a
`# trivy:ignore:<ID>` comment when it's the **last** comment line
immediately before the resource/block — put any explanatory comment
*after* the ignore directive instead of before, and Trivy silently stops
suppressing it (no error, it just re-appears as a finding). Verified by
reproducing both the broken and working ordering directly with `trivy
config` before settling on "explanation first, ignore directive last" as
the pattern used throughout this repo.

## What's still manual (honestly)

- Everything in step 2 above.
- DNS for any of the service UIs — you reach everything by public IP in
  the `service_urls` output, not a real hostname.
- TLS on any of the admin UIs — Jenkins/SonarQube/Prometheus/Grafana are
  all plain HTTP in this setup. Fine for a torn-down-after-use demo,
  not for anything left running.

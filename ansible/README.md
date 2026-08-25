# Ansible

**Status: not yet codified.** The `ansible_controller` instance in
`terraform/modules/compute` is provisioned and reachable, but the
playbooks that would configure Jenkins Master/Agent, SonarQube, Prometheus,
and Grafana on top of it don't exist in this repo yet — the original
version of this project did this configuration manually, following the
narrative steps that used to live in a `Steps/` folder here (SSH key
exchange, then hand-installing each service).

Listed honestly under [Known Limitations](../README.md#known-limitations)
rather than pretending this is automated. See
[Future Improvements](../README.md#future-improvements) for the intended
playbook layout once written:

```
ansible/
├── inventory/
│   └── hosts.ini          # generated from terraform output, or via a
│                           # dynamic AWS inventory plugin
├── roles/
│   ├── jenkins_master/
│   ├── jenkins_agent/
│   ├── sonarqube/
│   ├── prometheus/
│   └── grafana/
└── site.yml                # top-level playbook, one play per role
```

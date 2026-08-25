# legacy/

This repo originally bundled two unrelated things together: the AWS
Terraform provisioning (now in `../terraform/`) and a separate Spring Boot
demo app + Jenkinsfile + raw Kubernetes manifests, adapted from a public
DevOps tutorial (`com.satish.demo` package, `satishk.jfrog.io` registry —
not this repo's own application).

That app-and-CI-pipeline story now has its own proper home:
[`sample-app-delivery-pipeline`](https://github.com/Auduj01/sample-app-delivery-pipeline).
This folder keeps the original files for reference rather than deleting
them outright, but none of it is maintained or deployed from here.

**`deployment.yaml` had real-looking Twitter API credentials hardcoded in
plaintext** (inherited from the tutorial) — they've been redacted and
replaced with a `secretKeyRef` pattern. See the top-level README's
Security Findings section for the full story and outstanding remediation
(a git-history purge is still needed; redacting the current file doesn't
remove it from this repo's first commit).

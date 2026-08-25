# aws-landing-zone-terraform

Terraform + Ansible provisioning for a small AWS environment: a VPC, a
public subnet, and an EC2 fleet running Jenkins, SonarQube, an Ansible
controller, and a Prometheus/Grafana monitoring pair — as version-controlled
infrastructure instead of console clicks.

## Credits

The infrastructure design this repo follows — this exact instance layout,
role split, and provisioning order — is adapted from
[Madan Lanka's HandsOnDevOpsTraining "DevOps-Project-06"](https://github.com/HandsOnDevOpsTraining/DevOps-Projects)
course material. What's in this repo now beyond that original tutorial:

- Restructured from 8 flat `.tf` files in the repo root into
  `terraform/modules/{network,security,compute}` + `terraform/envs/dev`.
- Removed a hardcoded personal IP address that was committed in
  `Terraform.TFVARS` — replaced with `terraform.tfvars.example` and a
  gitignored real `terraform.tfvars`.
- Removed a committed compiled build artifact (`sample-app-1.0.1.tgz`).
- Added a remote state backend (commented out until you provision the
  bucket/table — see below) instead of local state.
- Redacted real-looking Twitter API credentials that were hardcoded in
  plaintext in `legacy/deployment.yaml`, and purged them from every
  commit in this repo's git history — see **Security Findings** below.
- Added `.github/workflows/terraform-ci.yml` (fmt-check, validate, and
  the shared security gate) — this repo had no CI at all before.
- Separated the unrelated Spring Boot app + Jenkinsfile + raw K8s manifests
  into `legacy/` — that story now lives properly in
  [`sample-app-delivery-pipeline`](https://github.com/Auduj01/sample-app-delivery-pipeline)
  with real tests and a working CI pipeline, rather than living
  side-by-side with the Terraform in the same repo.

The Ansible playbooks referenced by the original course are **not**
included here — see `ansible/README.md`.

## Problem this solves

Clicking through the AWS console to stand up six EC2 instances, wire up
security groups by hand, and hope you remember the exact settings next time
doesn't scale and isn't auditable. This repo defines the whole environment
as code: `terraform plan` shows exactly what will change before it
happens, `terraform destroy` tears it down completely when you're done
(important — see **Cost considerations**), and the VPC/subnet/security-group
design is readable and reviewable instead of tribal knowledge.

## Architecture

```mermaid
flowchart TB
    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph Public["Public subnet"]
            AC[Ansible Controller]
            JM[Jenkins Master]
            JA[Jenkins Agent]
            SQ[SonarQube]
            PR[Prometheus]
            GR[Grafana]
        end
        IGW[Internet Gateway]
    end
    Admin([Your IP — allowed_ssh_cidr]) -->|SSH + admin UIs| Public
    Public --> IGW
    IGW --> Internet([Internet])
    AC -.SSH, VPC-internal only.-> JM
    AC -.SSH, VPC-internal only.-> SQ
    JM -->|JNLP 50000, VPC-internal| JA
    JA -->|9000, VPC-internal| SQ
    PR -->|9090 scrape, VPC-internal| JM
```

Every instance gets its own security group (`terraform/modules/security`) —
nothing shares a single "allow everything" group. Cross-instance traffic
(Ansible → Jenkins, Jenkins Agent → SonarQube, Prometheus scraping) is
scoped to the VPC CIDR only; SSH and admin UIs from outside the VPC are
scoped to `var.allowed_ssh_cidr`, which you must set to your own IP — see
**Security Findings**.

## Technology stack

Terraform (>= 1.6, AWS provider ~> 5.0), AWS (VPC, EC2, Security Groups,
dynamic AMI lookup), Ansible (planned — see `ansible/README.md`).

## Repository structure

```
.
├── terraform/
│   ├── modules/
│   │   ├── network/     # VPC, IGW, public subnet, route table
│   │   ├── security/    # one security group per instance role
│   │   └── compute/     # AMI lookup + EC2 instances (for_each over roles)
│   └── envs/
│       └── dev/         # wires the 3 modules together for one environment
│           └── terraform.tfvars.example
├── ansible/              # not yet codified — see ansible/README.md
├── legacy/               # superseded app+CI bundle, kept for reference only
└── docs/
    └── GUIDE.md          # narrative walkthrough of what each Terraform
                           # resource is for and what manual steps remain
```

## Prerequisites

| Tool | Verify |
|---|---|
| Terraform >= 1.6 | `terraform version` |
| AWS CLI v2, configured with credentials that can create VPC/EC2/SG resources | `aws sts get-caller-identity` |
| An existing EC2 key pair in your target region | `aws ec2 describe-key-pairs` |

## Deployment instructions

```bash
cd terraform/envs/dev
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set key_pair_name and allowed_ssh_cidr to your own values

terraform init
terraform plan   # review every resource before applying
terraform apply
```

Outputs include `service_urls` (Jenkins/SonarQube/Prometheus/Grafana UIs)
and `public_ips` per role — see `terraform/envs/dev/outputs.tf`.

## Remote state setup

State is local by default (fine for solo learning/demo use, risky for
anything shared). To switch to S3 + DynamoDB locking:

```bash
aws s3api create-bucket --bucket <your-unique-bucket-name> \
  --region ap-southeast-2 \
  --create-bucket-configuration LocationConstraint=ap-southeast-2
aws s3api put-bucket-versioning --bucket <your-unique-bucket-name> \
  --versioning-configuration Status=Enabled
aws dynamodb create-table --table-name <your-lock-table-name> \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

Then uncomment the `backend "s3"` block in `terraform/envs/dev/main.tf`,
fill in the bucket/table names, and run `terraform init` again (it will
offer to migrate your existing local state).

## CI/CD workflow

`.github/workflows/terraform-ci.yml` runs on every PR touching
`terraform/**`: `terraform fmt -check`, `terraform init -backend=false`
+ `terraform validate`, plus the shared
[`pipeline-security-gate`](https://github.com/Auduj01/pipeline-security-gate)
(secrets, IaC misconfig via Trivy, SBOM, pinned-Actions policy).
`terraform apply` itself is still run manually per the steps above —
this CI only validates and scans, it never touches real infrastructure.

## Infrastructure explanation

- **`network` module** — one VPC, one public subnet, one Internet Gateway,
  one route table. No private subnet or NAT gateway; every instance gets a
  public IP directly, which is appropriate for a learning/demo environment
  and inappropriate for anything holding real data (see Known Limitations).
- **`security` module** — six security groups, one per role, each scoped to
  exactly the ports that role needs (SSH always via `allowed_ssh_cidr`,
  service-to-service traffic scoped to the VPC CIDR, admin UIs via
  `allowed_ssh_cidr` on their specific port).
- **`compute` module** — a single `aws_instance` resource with `for_each`
  over a role map, rather than six near-duplicate resource blocks. Adding a
  seventh role means adding one entry to `var.instance_types` and the
  matching security group, not copy-pasting a resource block.

## Security findings

- **Fixed:** `Terraform.TFVARS` (root, now removed) hardcoded a real
  personal IP address as `allowed_ssh_cidr`. Replaced with
  `terraform.tfvars.example` using a documentation-range placeholder
  (`203.0.113.10/32`); the real value now only ever lives in a gitignored
  local `terraform.tfvars`.
- **Fixed, including history:** `legacy/deployment.yaml` had real-looking
  Twitter API OAuth1 credentials (consumer key/secret, access
  token/secret) hardcoded in plaintext — inherited from the original
  tutorial. They're redacted in the current file (replaced with a
  `secretKeyRef` pattern), and were also scrubbed from every commit's
  history via `git filter-repo --replace-text` (verified: zero
  occurrences left in any git object across the full rewritten history,
  cross-checked against GitHub's own copy after a force-push). If these
  were ever real, live credentials, treat them as compromised regardless —
  a history purge removes the exposure going forward, it doesn't undo
  whatever time they were public.
- **Default `allowed_ssh_cidr` is `0.0.0.0/0`** in `variables.tf` (matching
  the original tutorial's default). It is documented as a placeholder you
  must override in `terraform.tfvars`, but the default itself is
  intentionally permissive so `terraform plan` doesn't hard-fail on a
  fresh checkout. Never `apply` with the default value.

## Testing

`terraform fmt -check -recursive` and `terraform validate` run both
locally before every commit (see `docs/GUIDE.md`) and automatically in
CI on every PR touching `terraform/**`.

## Known limitations

- No private subnet / NAT gateway — every instance is directly
  internet-facing behind its security group. Fine for a demo torn down
  after use; wrong for anything long-lived or holding real data.
- Ansible configuration (installing Jenkins, SonarQube, Prometheus,
  Grafana onto the provisioned instances) is not codified as playbooks —
  see `ansible/README.md`. Terraform only gets you bare EC2 instances.
- CI validates and scans (`fmt`, `validate`, the security gate) but does
  **not** run `terraform plan` — that needs real AWS credentials as a
  repo secret, which hasn't been set up (see Future improvements).
- Remote state backend is documented but not provisioned by this repo —
  you must create the S3 bucket/DynamoDB table yourself (see above).

## Future improvements

- Write the Ansible playbooks referenced above instead of leaving
  post-provision configuration manual.
- Add AWS credentials as a repo secret and extend `terraform-ci.yml` to
  run `terraform plan` on every PR, posted as a PR comment.
- Add a private subnet + NAT gateway and move everything except a bastion
  host off a public IP.
- Add a `prod` env under `terraform/envs/` once `dev` has been exercised
  enough to trust the module interfaces.

## Cost considerations

Six EC2 instances (mostly `t3.micro`/`t3.medium`) plus EBS volumes run
roughly US$40–70/month if left running continuously in `ap-southeast-2` —
this is not designed to run 24/7. **Always `terraform destroy` when you're
done with a session** (see Cleanup below). Nothing here auto-scales or
auto-shuts-down.

## Cleanup / destroy everything

```bash
cd terraform/envs/dev
terraform destroy
```

Review the plan it prints before confirming — it should list exactly the
resources `apply` created, nothing more. If you provisioned a remote state
bucket/table (see above), those aren't managed by this Terraform and must
be deleted separately once you're fully done with the project.

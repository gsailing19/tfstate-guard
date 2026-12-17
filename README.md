# TFState Guard

**100% Free, 100% Offline Terraform & OpenTofu `.tfstate` Inspector, Hardcoded-Secret & CIS Risk Auditor, and Redacted Incident Exporter for JetBrains IDEs.**

[![JetBrains Marketplace](https://img.shields.io/jetbrains/plugin/v/37226-tfstate-guard.svg?label=JetBrains%20Marketplace)](https://plugins.jetbrains.com/plugin/37226-tfstate-guard)
[![Downloads](https://img.shields.io/jetbrains/plugin/d/37226-tfstate-guard.svg)](https://plugins.jetbrains.com/plugin/37226-tfstate-guard)
[![Offline](https://img.shields.io/badge/Network-100%25%20Offline%20%2F%20Air--Gapped-2ea44f)](#air-gapped--privacy-guarantee)
[![Price](https://img.shields.io/badge/Free-100%25%20Free-blue)](https://plugins.jetbrains.com/plugin/37226-tfstate-guard)
[![Demo Video](https://img.shields.io/badge/YouTube-30s%201080p60%20Demo-FF0000?logo=youtube)](https://youtu.be/HDlRmijW5xo)

![TFState Guard Walkthrough](docs/screenshots/demo-walkthrough.gif)

> **Watch the 30-second 1080p60 walkthrough on YouTube**: [youtu.be/HDlRmijW5xo](https://youtu.be/HDlRmijW5xo)

---

## Why TFState Guard?

Production `.tfstate` files are routinely multi-megabyte JSON documents packed with **plaintext RDS passwords, AWS/GCP credentials, private keys, and sensitive outputs**.

- Opening them as raw JSON freezes or clutters your IDE and exposes secrets on screen-shares.
- You **cannot** paste raw `.tfstate` snippets into Jira tickets, Slack incident channels, GitHub PRs, or cloud AI chats.

**TFState Guard** solves this **100% locally inside your JetBrains IDE** (IntelliJ IDEA, PyCharm, GoLand, WebStorm, CLion, Rider, DataGrip, etc., `2024.3+`) with **zero network calls and zero telemetry**.

---

## Install

1. Open **Settings / Preferences → Plugins → Marketplace** in any JetBrains IDE (`2024.3+`).
2. Search for **`TFState Guard`** and click **Install**.
3. Open any `*.tfstate`, `*.tfstate.backup`, or `*.tfstate.*.backup` file — TFState Guard opens alongside the native **Text** tab.

Direct Marketplace link: **[plugins.jetbrains.com/plugin/37226-tfstate-guard](https://plugins.jetbrains.com/plugin/37226-tfstate-guard)**

---

## Screenshots (IntelliJ IDEA Dark UI)

### 1. Protected-by-Default State Inspector
Structured Modules → Resources → Instances & Outputs tree with automatic masking of `sensitive_attributes`, sensitive outputs, and secret-shaped fields. Double-click any masked row to reveal locally in-memory only.

![TFState Guard Inspector Masked](docs/screenshots/01-inspector-masked.png)

### 2. Deterministic Offline Secret & CIS Risk Audit
Instant local scan across 14 deterministic rules (`TFG-SEC-001..007` & `TFG-CIS-001..007`) with severity filtering (`CRITICAL` / `HIGH` / `MEDIUM`) and remediation guidance.

![TFState Guard Security & CIS Audit](docs/screenshots/02-security-cis-audit.png)

### 3. One-Click Redacted Export (Markdown / JSON)
Replaces all `sensitive_attributes`, sensitive outputs, detected credentials, and optional lineage UUIDs with `[REDACTED]` and renders a live zero-leak preview ready for Jira, Slack, PRs, or AI chat.

![TFState Guard Redacted Export](docs/screenshots/03-redacted-export.png)

### 4. One-Click Jump from Audit Finding to Exact Attribute
Double-click any audit finding to jump directly to the exact resource instance and highlight the offending attribute row.

![TFState Guard Jump to Attribute](docs/screenshots/04-jump-verified.png)

---

## Offline Audit Rule Catalog (`v0.1.0`)

All checks run deterministically in local memory—no external APIs, no cloud credentials, no LLM calls.

### Pillar A: Hardcoded Secrets & Credentials (`TFG-SEC-001` – `TFG-SEC-007`)

| Rule ID | Category | What It Detects |
| :--- | :--- | :--- |
| `TFG-SEC-001` | AWS Credentials | Plaintext AWS access keys (`AKIA*` / `ASIA*`) and IAM access key secret attributes |
| `TFG-SEC-002` | Private Keys | Embedded PEM private key blocks (`RSA`, `EC`, `OPENSSH`, `PGP`, etc.) |
| `TFG-SEC-003` | GCP Credentials | Embedded GCP service account private keys & GCP API keys |
| `TFG-SEC-004` | Database / Broker URIs | Connection strings with embedded plaintext credentials (`postgres://`, `mysql://`, `mongodb://`, `redis://`, `amqp://`, etc.) |
| `TFG-SEC-005` | API / Auth / JWT Tokens | High-confidence SaaS/API tokens, bearer/JWT tokens, and token-named secret fields |
| `TFG-SEC-006` | Plaintext Passwords & Secrets | Plaintext passwords, client secrets, `kubernetes_secret` data values, and `random_password.result` stored in state |
| `TFG-SEC-007` | Sensitive Outputs | Terraform outputs marked `sensitive: true` persisted in plaintext inside state |

> **Low False-Positive Design**: Non-secret metadata such as `public_key_openssh`, `kms_key_arn`, `secret_arn`, and resource ARNs/IDs are explicitly excluded from secret masking.

### Pillar B: CIS & Cloud Misconfigurations (`TFG-CIS-001` – `TFG-CIS-007`)

| Rule ID | Category | What It Detects |
| :--- | :--- | :--- |
| `TFG-CIS-001` | Public Object Storage | Public S3 ACLs (`public-read`, `public-read-write`, `authenticated-read`), disabled S3 Public Access Blocks, or public GCP bucket IAM (`allUsers` / `allAuthenticatedUsers`) |
| `TFG-CIS-002` | Open Sensitive Ports | Unrestricted `0.0.0.0/0` or `::/0` ingress on sensitive admin/DB ports (`22`, `3389`, `5432`, `3306`, `6379`, `27017`, `1433`, `9200`, `2379`, `6443`) |
| `TFG-CIS-003` | Broad Non-Web Ingress | Unrestricted `0.0.0.0/0` or `::/0` ingress on non-web ports |
| `TFG-CIS-004` | Publicly Accessible Databases | RDS `publicly_accessible = true` or Cloud SQL open authorized networks |
| `TFG-CIS-005` | Unencrypted Storage | Disabled encryption (`storage_encrypted = false` / `encrypted = false`) on DBs and storage volumes |
| `TFG-CIS-006` | Missing EC2 IMDSv2 | EC2 instance metadata options where `http_tokens != "required"` |
| `TFG-CIS-007` | Wildcard IAM Policies | IAM Allow statements granting wildcard `*` actions on `*` resources |

---

## Performance Benchmark

Powered by a zero-reflection streaming `jackson-core` parser:

- **Synthetic `20.00 MB` state file (`17,440` resources)**: **`73 ms` median / `46 ms` best** (verified via JUnit 5 benchmark suite on JDK 21).
- Keeps the IDE UI responsive when opening large production Terraform / OpenTofu state files.

---

## Supported File Patterns

TFState Guard strictly registers only Terraform / OpenTofu state patterns and never hijacks generic `.json` or `.backup` files:

- `*.tfstate`
- `*.tfstate.backup`
- `*.tfstate.*.backup`
- `terraform.tfstate.backup`

---

## Air-Gapped & Privacy Guarantee

- **Zero outbound network requests** (no HTTP/HTTPS, WebSocket, DNS, or crash uploaders).
- **Zero telemetry or analytics** inside the plugin binary.
- **Zero cloud credentials required** — reads only the local state file you open in your IDE.
- **Independently verifiable (unobfuscated bytecode)**: Security teams can run the included [`scripts/verify-offline.sh`](scripts/verify-offline.sh) against the Marketplace ZIP to audit all compiled classes via `javap`:
  ```bash
  ./scripts/verify-offline.sh tfstate-guard-0.1.1.zip
  # PASS: 0 outbound network, socket, HTTP, or telemetry references found across 64 classes.
  ```
- **Try safely**: Use the included synthetic sample [`samples/demo-infra.tfstate`](samples/demo-infra.tfstate) (all values are explicitly fake `EXAMPLE` test strings—zero real credentials).

---

## Support, Feedback & Rule Requests

- **Report a bug or compatibility issue**: [Open a Bug Report](https://github.com/gsailing19/tfstate-guard/issues/new?template=bug_report.md)
- **Request a new CIS or secret audit rule (AWS / GCP / Azure / Kubernetes / OpenTofu)**: [Request an Audit Rule](https://github.com/gsailing19/tfstate-guard/issues/new?template=audit_rule_request.md)
- **Legal**: [EULA](EULA.md) · [Privacy Policy](PRIVACY.md)

## .tfstate Plaintext Sensitive Field Encyclopedia & Redacted Samples

Production `.tfstate` files store raw UTF-8 values for sensitive attributes, sensitive outputs, and cloud misconfigurations, even when Terraform marks them `sensitive = true`. The generated encyclopedia maps all **32 exposure entries** across **5 provider groups** to the **14 deterministic rules** (`TFG-SEC-001..007` and `TFG-CIS-001..007`).

- **Master Encyclopedia (all 32 entries)**: [docs/encyclopedia/README.md](docs/encyclopedia/README.md)
- **Provider guides**:
  - [Amazon Web Services (AWS)](docs/encyclopedia/aws.md)
  - [Google Cloud Platform (GCP)](docs/encyclopedia/gcp.md)
  - [Microsoft Azure](docs/encyclopedia/azure.md)
  - [Kubernetes & Helm](docs/encyclopedia/kubernetes-helm.md)
  - [TLS, Random, Vault & Sensitive Outputs](docs/encyclopedia/tls-random-outputs.md)
- **Redacted Markdown troubleshooting sample**: [samples/redacted-incident-report.sample.md](samples/redacted-incident-report.sample.md)

Every credential example uses explicit synthetic `EXAMPLE` / `FAKE` / `0000` placeholders. Redacted snippets replace secrets with `[REDACTED]` while keeping non-secret metadata such as instance classes, VPC IDs, and security group IDs readable for troubleshooting.

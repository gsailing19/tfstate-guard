# Google Cloud Platform (GCP) `.tfstate` Sensitive Fields & CIS Exposures

[← Back to Encyclopedia Index](README.md)

Service account key JSON, API keys, Cloud SQL root passwords, 0.0.0.0/0 authorized networks, public GCS IAM members, and open Compute firewall rules persisted in `.tfstate`.

- **Provider group**: `gcp`
- **Providers**: `hashicorp/google`
- **Provider registries**: `registry.terraform.io/hashicorp/google`
- **Entries in this guide**: 6
- **Rules covered**: `TFG-CIS-001`, `TFG-CIS-002`, `TFG-CIS-004`, `TFG-SEC-003`, `TFG-SEC-006`

## Focus Areas

- Service account key private JSON and API keys
- Cloud SQL root password and 0.0.0.0/0 authorized networks
- GCS allUsers and allAuthenticatedUsers IAM bindings
- Compute firewall 0.0.0.0/0 ingress to sensitive ports

## Entry Index

| Entry | Resource Type | Attribute | Rule | Severity | HCL Sensitive |
| :--- | :--- | :--- | :--- | :--- | :---: |
| [gcp-service-account-private-key-json](#gcp-service-account-private-key-json) | `google_service_account_key` | `private_key` | `TFG-SEC-003` | CRITICAL | true |
| [gcp-api-key-string](#gcp-api-key-string) | `google_api_key` | `key_string` | `TFG-SEC-003` | CRITICAL | true |
| [gcp-cloudsql-root-password](#gcp-cloudsql-root-password) | `google_sql_user` | `password` | `TFG-SEC-006` | HIGH | true |
| [gcp-cloudsql-authorized-network-open](#gcp-cloudsql-authorized-network-open) | `google_sql_database_instance` | `settings[0].ip_configuration[0].authorized_networks[0].value` | `TFG-CIS-004` | HIGH | false |
| [gcp-storage-iam-public-member](#gcp-storage-iam-public-member) | `google_storage_bucket_iam_member` | `member` | `TFG-CIS-001` | CRITICAL | false |
| [gcp-compute-firewall-open-ssh](#gcp-compute-firewall-open-ssh) | `google_compute_firewall` | `allow[0].ports` | `TFG-CIS-002` | CRITICAL | false |

## gcp-service-account-private-key-json

- **Provider group**: `gcp`
- **Provider registry**: `registry.terraform.io/hashicorp/google`
- **Resource type / attribute**: `google_service_account_key` → `private_key`
- **State JSON path**: `resources[*].instances[*].attributes.private_key`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-003` — Plaintext GCP credential in state (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (189 chars · GCP Service Account Key)`

**Why it lands in `.tfstate`**: `google_service_account_key.private_key` is marked sensitive in the provider schema, yet its entire service account JSON (including the PEM private key) is stored as raw UTF-8 in state. Terraform needs the value for downstream service account impersonation, and `sensitive` only suppresses CLI output.

**Redacted export snippet**:

```json
{"id":"projects/example-proj/serviceAccounts/tf-ci@example-proj.iam.gserviceaccount.com/keys/0000examplekey01","private_key":"[REDACTED]","private_key_type":"TYPE_GOOGLE_CREDENTIALS_FILE","service_account_id":"projects/example-proj/serviceAccounts/tf-ci@example-proj.iam.gserviceaccount.com"}
```

**Remediation**: Disable and delete this service account key, move workloads to Workload Identity Federation, and remove the key resource from state.

## gcp-api-key-string

- **Provider group**: `gcp`
- **Provider registry**: `registry.terraform.io/hashicorp/google`
- **Resource type / attribute**: `google_api_key` → `key_string`
- **State JSON path**: `resources[*].instances[*].attributes.key_string`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-003` — Plaintext GCP credential in state (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (39 chars · GCP API Key)`

**Why it lands in `.tfstate`**: `key_string` is stored verbatim in state by the Google provider, so the live API key can be copied from `.tfstate` even though plan output masks it. State access is equivalent to API key access.

**Redacted export snippet**:

```json
{"id":"projects/123456789012/locations/global/keys/0000examplekey01","key_string":"[REDACTED]","name":"projects/123456789012/locations/global/keys/0000examplekey01"}
```

**Remediation**: Delete and recreate the leaked API key with restricted API and referrer scopes, and keep key material outside Terraform state.

## gcp-cloudsql-root-password

- **Provider group**: `gcp`
- **Provider registry**: `registry.terraform.io/hashicorp/google`
- **Resource type / attribute**: `google_sql_user` → `password`
- **State JSON path**: `resources[*].instances[*].attributes.password`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (34 chars · Sensitive field)`

**Why it lands in `.tfstate`**: The Cloud SQL user password is flagged sensitive in the provider schema, but state keeps `attributes.password` in plaintext UTF-8 for refresh and dependency resolution. Masking during plan display does not protect the state file.

**Redacted export snippet**:

```json
{"instance":"orders-pg","name":"root","password":"[REDACTED]","project":"example-prod"}
```

**Remediation**: Rotate the Cloud SQL password, use Cloud SQL IAM database authentication or Secret Manager, and re-apply without persisted passwords.

## gcp-cloudsql-authorized-network-open

- **Provider group**: `gcp`
- **Provider registry**: `registry.terraform.io/hashicorp/google`
- **Resource type / attribute**: `google_sql_database_instance` → `settings[0].ip_configuration[0].authorized_networks[0].value`
- **State JSON path**: `resources[*].instances[*].attributes.settings[0].ip_configuration[0].authorized_networks[0].value`
- **Nesting depth**: `7` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-004` — Publicly accessible managed database (`HIGH`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `authorized network = 0.0.0.0/0`

**Why it lands in `.tfstate`**: Cloud SQL stores its `settings` block in state, including `ip_configuration.authorized_networks` entries with `value: 0.0.0.0/0`. The open CIDR is plain configuration data that anyone reading state can see.

**Redacted export snippet**:

```json
{"name":"orders-pg-EXAMPLE","settings":[{"ip_configuration":[{"authorized_networks":[{"name":"public-debug-EXAMPLE","value":"0.0.0.0/0"}],"ipv4_enabled":true}],"tier":"db-custom-2-7680"}]}
```

**Remediation**: Remove the 0.0.0.0/0 authorized network, use private IP connectivity or Cloud SQL Auth Proxy, and restrict access to trusted subnets.

## gcp-storage-iam-public-member

- **Provider group**: `gcp`
- **Provider registry**: `registry.terraform.io/hashicorp/google`
- **Resource type / attribute**: `google_storage_bucket_iam_member` → `member`
- **State JSON path**: `resources[*].instances[*].attributes.member`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-001` — Publicly accessible cloud storage bucket (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `member = allUsers`

**Why it lands in `.tfstate`**: The bucket IAM member is persisted verbatim as `member: allUsers`, exposing that the bucket grants public access. The member field is non-secret configuration and is never masked in state.

**Redacted export snippet**:

```json
{"bucket":"acme-prod-analytics-exports-example-0000","member":"allUsers","role":"roles/storage.objectViewer"}
```

**Remediation**: Remove the allUsers and allAuthenticatedUsers IAM members and grant access only to specific service accounts or groups.

## gcp-compute-firewall-open-ssh

- **Provider group**: `gcp`
- **Provider registry**: `registry.terraform.io/hashicorp/google`
- **Resource type / attribute**: `google_compute_firewall` → `allow[0].ports`
- **State JSON path**: `resources[*].instances[*].attributes.allow[0].ports`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-002` — Unrestricted ingress to a sensitive port (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `0.0.0.0/0 → tcp port 22`

**Why it lands in `.tfstate`**: Google Compute firewall rules are serialized in state with `source_ranges` and `allow` ports. The `0.0.0.0/0` range combined with TCP port 22 stays readable in `.tfstate`.

**Redacted export snippet**:

```json
{"allow":[{"ports":["22"],"protocol":"tcp"}],"description":"EXAMPLE public SSH firewall rule","direction":"INGRESS","name":"allow-ssh-public","source_ranges":["0.0.0.0/0"]}
```

**Remediation**: Restrict source_ranges to trusted admin CIDRs or IAP tunnel ranges and remove 0.0.0.0/0 access to TCP port 22.

## Related Guides

- [Amazon Web Services (AWS)](aws.md)
- [Microsoft Azure](azure.md)
- [Kubernetes & Helm](kubernetes-helm.md)
- [TLS, Random, Vault & Sensitive Outputs](tls-random-outputs.md)
- [Redacted Incident Report Sample](../../samples/redacted-incident-report.sample.md)

_Generated from `data/tfstate_risk_dictionary.json` · TFState Guard #37226 v0.1.1 · 100% offline reference._

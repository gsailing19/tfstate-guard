# .tfstate Plaintext Sensitive Fields & CIS Risk Encyclopedia

> 100% offline reference for Terraform and OpenTofu `.tfstate` v4 exposure paths, generated deterministically from `data/tfstate_risk_dictionary.json`.

**TFState Guard #37226** · version `0.1.1` · **32 state exposure entries** · **14 deterministic rules** · **5 provider groups**

- Marketplace: [https://plugins.jetbrains.com/plugin/37226-tfstate-guard](https://plugins.jetbrains.com/plugin/37226-tfstate-guard)
- Documentation repository: [https://github.com/gsailing19/tfstate-guard](https://github.com/gsailing19/tfstate-guard)
- Legal repository: [https://github.com/gsailing19/tfstate-guard-legal](https://github.com/gsailing19/tfstate-guard-legal)
- 30-second demo video: [https://youtu.be/HDlRmijW5xo](https://youtu.be/HDlRmijW5xo)

## Why `sensitive = true` Does Not Encrypt `.tfstate`

Terraform and OpenTofu store every managed attribute, data attribute, and root output value as raw UTF-8 JSON inside `.tfstate` so that plan, refresh, and apply can rebuild the resource graph. Marking an argument `sensitive = true` (or recording a path in `sensitive_attributes`) only tells Terraform to hide the value in CLI output and to redact it in downstream plan displays. It does **not** encrypt, hash, or omit the value from state. The same applies to outputs with `"sensitive": true`, provider fields that the schema marks sensitive (for example `aws_iam_access_key.secret` or `tls_private_key.private_key_pem`), and credentials returned by data sources such as `vault_generic_secret` and `vault_kv_secret_v2`.

Treat every `.tfstate` file, `.tfstate.backup` file, and CI artifact as a production secret: restrict state access, enable remote backend encryption, avoid persisting credentials in managed attributes, and use a secret manager or ephemeral credentials at runtime. TFState Guard masks sensitive values by default in its tree inspector, audits 14 deterministic rules locally, and replaces secrets with `[REDACTED]` during one-click troubleshooting exports.

## Provider Groups

| Group | Providers | Entries | Guide | Focus |
| :--- | :--- | ---: | :--- | :--- |
| `aws` | `hashicorp/aws` | 9 | [Amazon Web Services (AWS)](aws.md) | IAM access key secrets; RDS passwords, public accessibility, and unencrypted storage; S3 public ACLs and disabled Public Access Blocks; Security group ingress open to 0.0.0.0/0 on sensitive ports; EC2 IMDSv1 metadata options (http_tokens); Wildcard IAM policy JSON |
| `gcp` | `hashicorp/google` | 6 | [Google Cloud Platform (GCP)](gcp.md) | Service account key private JSON and API keys; Cloud SQL root password and 0.0.0.0/0 authorized networks; GCS allUsers and allAuthenticatedUsers IAM bindings; Compute firewall 0.0.0.0/0 ingress to sensitive ports |
| `azure` | `hashicorp/azurerm` | 6 | [Microsoft Azure](azure.md) | PostgreSQL administrator passwords; Storage account primary access keys; Key Vault secret values; Redis Cache primary access keys; NSG inbound 0.0.0.0/0 rules for port 3389 and non-web ports |
| `kubernetes-helm` | `hashicorp/kubernetes`, `hashicorp/helm` | 5 | [Kubernetes & Helm](kubernetes-helm.md) | kubernetes_secret and kubernetes_secret_v1 data.* values; kubeconfig raw client key credentials and auth tokens; helm_release set_sensitive and metadata database connection URIs |
| `tls-random-outputs` | `hashicorp/tls`, `hashicorp/random`, `hashicorp/vault`, `root outputs` | 6 | [TLS, Random, Vault & Sensitive Outputs](tls-random-outputs.md) | tls_private_key private_key_pem output; random_password result; vault_generic_secret and vault_kv_secret_v2 data maps; Sensitive root outputs carrying database URIs and API tokens |

## Rule Catalog (14 Deterministic Rules)

| Rule ID | Pillar | Severity | Category | Title | Remediation |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TFG-SEC-001` | secret | CRITICAL | Cloud Credential | Plaintext AWS access key material in state | Rotate the AWS access key immediately, migrate it to a secret manager or CI secret store, and re-apply the state. |
| `TFG-SEC-002` | secret | CRITICAL | Private Key | Plaintext private key in state | Rotate the key pair, remove the private key from state, and source it at runtime from a secret manager. |
| `TFG-SEC-003` | secret | CRITICAL | Cloud Credential | Plaintext GCP credential in state | Disable and rotate the GCP credential, use workload identity or Secret Manager, and purge the value from state. |
| `TFG-SEC-004` | secret | CRITICAL | Hardcoded Secret | Database connection URI with embedded password | Rotate the database password, move the connection string to a secret manager, and re-apply the state. |
| `TFG-SEC-005` | secret | HIGH | Hardcoded Secret | Hardcoded API or authentication token in state | Revoke and rotate the token, store it outside state, and avoid writing it as a managed resource attribute. |
| `TFG-SEC-006` | secret | HIGH | Hardcoded Secret | Plaintext password or client secret in state | Rotate the credential and use a secret manager or ephemeral credentials rather than persisted state values. |
| `TFG-SEC-007` | secret | MEDIUM | Hardcoded Secret | Sensitive output stored in state | Remove unnecessary sensitive outputs and treat state files as production secrets with restricted access. |
| `TFG-CIS-001` | cis | CRITICAL | Storage Exposure | Publicly accessible cloud storage bucket | Block public access, remove allUsers/allAuthenticatedUsers grants, and use bucket policies scoped to trusted principals. |
| `TFG-CIS-002` | cis | CRITICAL | Network Exposure | Unrestricted ingress to a sensitive port | Restrict source CIDRs to trusted networks or a bastion, and close management/database ports to the public internet. |
| `TFG-CIS-003` | cis | HIGH | Network Exposure | Unrestricted ingress to a non-web port | Restrict the source range and expose only the ports required for the service through a controlled load balancer. |
| `TFG-CIS-004` | cis | HIGH | Database Exposure | Publicly accessible managed database | Disable public accessibility and restrict authorized networks to private application subnets. |
| `TFG-CIS-005` | cis | MEDIUM | Encryption Disabled | Unencrypted storage or database | Enable storage encryption at rest, preferably with a customer-managed KMS key. |
| `TFG-CIS-006` | cis | MEDIUM | Network Exposure | EC2 IMDSv2 not enforced | Set metadata_options.http_tokens to required to prevent SSRF-based credential theft. |
| `TFG-CIS-007` | cis | MEDIUM | Overpermissive IAM | Overly permissive IAM policy | Scope policy actions and resources to the minimum required and avoid full-administrator wildcard statements. |

## All 32 `.tfstate` Exposure Entries

Each entry links to its provider guide with the full state path, plaintext rationale, masked inspector preview, redacted export snippet, and remediation.

| Entry | Group | Resource Type | Attribute | Rule | Severity | HCL Sensitive | State JSON Path | Safe Inspector Preview |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| [aws-iam-access-key-secret](aws.md#aws-iam-access-key-secret) | `aws` | `aws_iam_access_key` | `secret` | `TFG-SEC-001` | CRITICAL | true | `resources[*].instances[*].attributes.secret` | `•••••••• (40 chars · AWS IAM Access Key Secret)` |
| [aws-rds-master-password](aws.md#aws-rds-master-password) | `aws` | `aws_db_instance` | `password` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.password` | `•••••••• (35 chars · Sensitive field)` |
| [aws-rds-publicly-accessible](aws.md#aws-rds-publicly-accessible) | `aws` | `aws_db_instance` | `publicly_accessible` | `TFG-CIS-004` | HIGH | false | `resources[*].instances[*].attributes.publicly_accessible` | `publicly_accessible = true` |
| [aws-rds-storage-unencrypted](aws.md#aws-rds-storage-unencrypted) | `aws` | `aws_db_instance` | `storage_encrypted` | `TFG-CIS-005` | MEDIUM | false | `resources[*].instances[*].attributes.storage_encrypted` | `storage_encrypted = false` |
| [aws-s3-bucket-public-acl](aws.md#aws-s3-bucket-public-acl) | `aws` | `aws_s3_bucket_acl` | `acl` | `TFG-CIS-001` | CRITICAL | false | `resources[*].instances[*].attributes.acl` | `acl = public-read` |
| [aws-s3-public-access-block-disabled](aws.md#aws-s3-public-access-block-disabled) | `aws` | `aws_s3_bucket_public_access_block` | `block_public_acls` | `TFG-CIS-001` | CRITICAL | false | `resources[*].instances[*].attributes.block_public_acls` | `block_public_acls = false` |
| [aws-security-group-open-ssh](aws.md#aws-security-group-open-ssh) | `aws` | `aws_security_group` | `ingress[0].cidr_blocks` | `TFG-CIS-002` | CRITICAL | false | `resources[*].instances[*].attributes.ingress[0].cidr_blocks` | `0.0.0.0/0 → tcp port 22` |
| [aws-instance-imdsv1](aws.md#aws-instance-imdsv1) | `aws` | `aws_instance` | `metadata_options[0].http_tokens` | `TFG-CIS-006` | MEDIUM | false | `resources[*].instances[*].attributes.metadata_options[0].http_tokens` | `http_tokens = optional` |
| [aws-iam-policy-wildcard](aws.md#aws-iam-policy-wildcard) | `aws` | `aws_iam_policy` | `policy` | `TFG-CIS-007` | MEDIUM | false | `resources[*].instances[*].attributes.policy` | `Allow * on *` |
| [gcp-service-account-private-key-json](gcp.md#gcp-service-account-private-key-json) | `gcp` | `google_service_account_key` | `private_key` | `TFG-SEC-003` | CRITICAL | true | `resources[*].instances[*].attributes.private_key` | `•••••••• (189 chars · GCP Service Account Key)` |
| [gcp-api-key-string](gcp.md#gcp-api-key-string) | `gcp` | `google_api_key` | `key_string` | `TFG-SEC-003` | CRITICAL | true | `resources[*].instances[*].attributes.key_string` | `•••••••• (39 chars · GCP API Key)` |
| [gcp-cloudsql-root-password](gcp.md#gcp-cloudsql-root-password) | `gcp` | `google_sql_user` | `password` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.password` | `•••••••• (34 chars · Sensitive field)` |
| [gcp-cloudsql-authorized-network-open](gcp.md#gcp-cloudsql-authorized-network-open) | `gcp` | `google_sql_database_instance` | `settings[0].ip_configuration[0].authorized_networks[0].value` | `TFG-CIS-004` | HIGH | false | `resources[*].instances[*].attributes.settings[0].ip_configuration[0].authorized_networks[0].value` | `authorized network = 0.0.0.0/0` |
| [gcp-storage-iam-public-member](gcp.md#gcp-storage-iam-public-member) | `gcp` | `google_storage_bucket_iam_member` | `member` | `TFG-CIS-001` | CRITICAL | false | `resources[*].instances[*].attributes.member` | `member = allUsers` |
| [gcp-compute-firewall-open-ssh](gcp.md#gcp-compute-firewall-open-ssh) | `gcp` | `google_compute_firewall` | `allow[0].ports` | `TFG-CIS-002` | CRITICAL | false | `resources[*].instances[*].attributes.allow[0].ports` | `0.0.0.0/0 → tcp port 22` |
| [azure-postgres-admin-password](azure.md#azure-postgres-admin-password) | `azure` | `azurerm_postgresql_server` | `administrator_login_password` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.administrator_login_password` | `•••••••• (32 chars · Sensitive field)` |
| [azure-storage-primary-access-key](azure.md#azure-storage-primary-access-key) | `azure` | `azurerm_storage_account` | `primary_access_key` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.primary_access_key` | `•••••••• (35 chars · Sensitive field)` |
| [azure-keyvault-secret-value](azure.md#azure-keyvault-secret-value) | `azure` | `azurerm_key_vault_secret` | `value` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.value` | `•••••••• (39 chars · Terraform sensitive)` |
| [azure-redis-primary-access-key](azure.md#azure-redis-primary-access-key) | `azure` | `azurerm_redis_cache` | `primary_access_key` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.primary_access_key` | `•••••••• (33 chars · Sensitive field)` |
| [azure-nsg-open-rdp](azure.md#azure-nsg-open-rdp) | `azure` | `azurerm_network_security_rule` | `destination_port_range` | `TFG-CIS-002` | CRITICAL | false | `resources[*].instances[*].attributes.destination_port_range` | `0.0.0.0/0 → tcp port 3389` |
| [azure-nsg-nonweb-ingress](azure.md#azure-nsg-nonweb-ingress) | `azure` | `azurerm_network_security_rule` | `destination_port_range` | `TFG-CIS-003` | HIGH | false | `resources[*].instances[*].attributes.destination_port_range` | `0.0.0.0/0 → tcp port 8080` |
| [kubernetes-secret-data-password](kubernetes-helm.md#kubernetes-secret-data-password) | `kubernetes-helm` | `kubernetes_secret` | `data.db_password` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.data.db_password` | `•••••••• (32 chars · Secret map entry)` |
| [kubernetes-secret-kubeconfig-client-key](kubernetes-helm.md#kubernetes-secret-kubeconfig-client-key) | `kubernetes-helm` | `kubernetes_secret_v1` | `data.kubeconfig` | `TFG-SEC-002` | CRITICAL | true | `resources[*].instances[*].attributes.data.kubeconfig` | `•••••••• (82 chars · Private Key PEM)` |
| [kubernetes-secret-auth-token](kubernetes-helm.md#kubernetes-secret-auth-token) | `kubernetes-helm` | `kubernetes_secret_v1` | `data.auth_token` | `TFG-SEC-005` | HIGH | true | `resources[*].instances[*].attributes.data.auth_token` | `•••••••• (38 chars · API / Auth Token)` |
| [helm-release-set-sensitive-db-uri](kubernetes-helm.md#helm-release-set-sensitive-db-uri) | `kubernetes-helm` | `helm_release` | `set_sensitive[0].value` | `TFG-SEC-004` | CRITICAL | true | `resources[*].instances[*].attributes.set_sensitive[0].value` | `•••••••• (88 chars · Database URI Credential)` |
| [helm-release-metadata-db-uri](kubernetes-helm.md#helm-release-metadata-db-uri) | `kubernetes-helm` | `helm_release` | `metadata[0].db_uri` | `TFG-SEC-004` | CRITICAL | false | `resources[*].instances[*].attributes.metadata[0].db_uri` | `•••••••• (72 chars · Database URI Credential)` |
| [tls-private-key-pem](tls-random-outputs.md#tls-private-key-pem) | `tls-random-outputs` | `tls_private_key` | `private_key_pem` | `TFG-SEC-002` | CRITICAL | true | `resources[*].instances[*].attributes.private_key_pem` | `•••••••• (82 chars · Private Key PEM)` |
| [random-password-result](tls-random-outputs.md#random-password-result) | `tls-random-outputs` | `random_password` | `result` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.result` | `•••••••• (36 chars · Generated password)` |
| [vault-generic-secret-data](tls-random-outputs.md#vault-generic-secret-data) | `tls-random-outputs` | `vault_generic_secret` | `data.api_key` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.data.api_key` | `•••••••• (31 chars · Secret map entry)` |
| [vault-kv-secret-v2-data](tls-random-outputs.md#vault-kv-secret-v2-data) | `tls-random-outputs` | `vault_kv_secret_v2` | `data.db_password` | `TFG-SEC-006` | HIGH | true | `resources[*].instances[*].attributes.data.db_password` | `•••••••• (32 chars · Secret map entry)` |
| [output-sensitive-db-uri](tls-random-outputs.md#output-sensitive-db-uri) | `tls-random-outputs` | `output` | `value` | `TFG-SEC-004` | CRITICAL | true | `outputs.prod_db_connection_uri.value` | `•••••••• (88 chars · Database URI Credential)` |
| [output-sensitive-api-token](tls-random-outputs.md#output-sensitive-api-token) | `tls-random-outputs` | `output` | `value` | `TFG-SEC-007` | MEDIUM | true | `outputs.deploy_api_token.value` | `•••••••• (31 chars · Terraform sensitive output)` |

## Redacted Troubleshooting Export Sample

See the complete one-click Redacted Markdown report in [`samples/redacted-incident-report.sample.md`](../../samples/redacted-incident-report.sample.md). Sensitive values are replaced with `[REDACTED]` while non-secret metadata such as instance classes, VPC IDs, and security group IDs remains readable for offline debugging.

## Notes on Synthetic Values

Every credential or value example in `data/tfstate_risk_dictionary.json` uses explicit synthetic markers (`EXAMPLE`, `FAKE`, or `0000`). The generated documentation displays only masked previews and redacted snippets, never raw secret material.

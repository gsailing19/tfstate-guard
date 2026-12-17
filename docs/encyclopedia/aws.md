# Amazon Web Services (AWS) `.tfstate` Sensitive Fields & CIS Exposures

[← Back to Encyclopedia Index](README.md)

IAM access keys, RDS passwords, public S3 ACLs, open security group ports, unencrypted RDS storage, EC2 IMDSv1, and wildcard IAM policies persisted in `.tfstate`.

- **Provider group**: `aws`
- **Providers**: `hashicorp/aws`
- **Provider registries**: `registry.terraform.io/hashicorp/aws`
- **Entries in this guide**: 9
- **Rules covered**: `TFG-CIS-001`, `TFG-CIS-002`, `TFG-CIS-004`, `TFG-CIS-005`, `TFG-CIS-006`, `TFG-CIS-007`, `TFG-SEC-001`, `TFG-SEC-006`

## Focus Areas

- IAM access key secrets
- RDS passwords, public accessibility, and unencrypted storage
- S3 public ACLs and disabled Public Access Blocks
- Security group ingress open to 0.0.0.0/0 on sensitive ports
- EC2 IMDSv1 metadata options (http_tokens)
- Wildcard IAM policy JSON

## Entry Index

| Entry | Resource Type | Attribute | Rule | Severity | HCL Sensitive |
| :--- | :--- | :--- | :--- | :--- | :---: |
| [aws-iam-access-key-secret](#aws-iam-access-key-secret) | `aws_iam_access_key` | `secret` | `TFG-SEC-001` | CRITICAL | true |
| [aws-rds-master-password](#aws-rds-master-password) | `aws_db_instance` | `password` | `TFG-SEC-006` | HIGH | true |
| [aws-rds-publicly-accessible](#aws-rds-publicly-accessible) | `aws_db_instance` | `publicly_accessible` | `TFG-CIS-004` | HIGH | false |
| [aws-rds-storage-unencrypted](#aws-rds-storage-unencrypted) | `aws_db_instance` | `storage_encrypted` | `TFG-CIS-005` | MEDIUM | false |
| [aws-s3-bucket-public-acl](#aws-s3-bucket-public-acl) | `aws_s3_bucket_acl` | `acl` | `TFG-CIS-001` | CRITICAL | false |
| [aws-s3-public-access-block-disabled](#aws-s3-public-access-block-disabled) | `aws_s3_bucket_public_access_block` | `block_public_acls` | `TFG-CIS-001` | CRITICAL | false |
| [aws-security-group-open-ssh](#aws-security-group-open-ssh) | `aws_security_group` | `ingress[0].cidr_blocks` | `TFG-CIS-002` | CRITICAL | false |
| [aws-instance-imdsv1](#aws-instance-imdsv1) | `aws_instance` | `metadata_options[0].http_tokens` | `TFG-CIS-006` | MEDIUM | false |
| [aws-iam-policy-wildcard](#aws-iam-policy-wildcard) | `aws_iam_policy` | `policy` | `TFG-CIS-007` | MEDIUM | false |

## aws-iam-access-key-secret

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_iam_access_key` → `secret`
- **State JSON path**: `resources[*].instances[*].attributes.secret`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-001` — Plaintext AWS access key material in state (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (40 chars · AWS IAM Access Key Secret)`

**Why it lands in `.tfstate`**: The AWS provider marks `secret` in sensitive_attributes, yet Terraform persists every resource attribute as raw UTF-8 JSON so plans and refreshes can round-trip the value. Sensitivity only hides CLI plan output; it never encrypts `.tfstate`.

**Redacted export snippet**:

```json
{"id":"[REDACTED]","secret":"[REDACTED]","status":"Active","user":"legacy-ci-bot"}
```

**Remediation**: Rotate this AWS access key immediately, move the credential to a secret manager or CI secret store, and remove the static key from Terraform state.

## aws-rds-master-password

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_db_instance` → `password`
- **State JSON path**: `resources[*].instances[*].attributes.password`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (35 chars · Sensitive field)`

**Why it lands in `.tfstate`**: `password` is flagged sensitive in the AWS provider schema, but the state file still records the master password verbatim under `attributes.password`. Anyone who can read the state, a backup, or a CI artifact can recover the database credential.

**Redacted export snippet**:

```json
{"db_name":"orders","engine":"postgres","instance_class":"db.r6g.large","password":"[REDACTED]","publicly_accessible":false,"storage_encrypted":true,"username":"tf_demo_user"}
```

**Remediation**: Rotate the RDS master password, switch to AWS Secrets Manager or IAM database authentication, and stop persisting the password in Terraform state.

## aws-rds-publicly-accessible

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_db_instance` → `publicly_accessible`
- **State JSON path**: `resources[*].instances[*].attributes.publicly_accessible`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-004` — Publicly accessible managed database (`HIGH`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `publicly_accessible = true`

**Why it lands in `.tfstate`**: `publicly_accessible = true` is a non-secret configuration attribute that the AWS provider stores verbatim in state, and it instructs RDS to allocate a public endpoint. State readers can see that the database is reachable from the internet.

**Redacted export snippet**:

```json
{"engine":"postgres","id":"db-EXAMPLE00002","instance_class":"db.r6g.large","publicly_accessible":true,"storage_encrypted":true}
```

**Remediation**: Set publicly_accessible to false and place the RDS instance in private subnets reachable only through a bastion or VPN.

## aws-rds-storage-unencrypted

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_db_instance` → `storage_encrypted`
- **State JSON path**: `resources[*].instances[*].attributes.storage_encrypted`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-005` — Unencrypted storage or database (`MEDIUM`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `storage_encrypted = false`

**Why it lands in `.tfstate`**: `storage_encrypted = false` is persisted as plain JSON configuration in state, revealing that the RDS instance was created without encryption at rest. The attribute is not masked because it is configuration, not a credential.

**Redacted export snippet**:

```json
{"engine":"postgres","id":"db-EXAMPLE00003","instance_class":"db.r6g.large","publicly_accessible":false,"storage_encrypted":false}
```

**Remediation**: Enable storage_encrypted on the RDS instance and apply a customer-managed KMS key for encryption at rest.

## aws-s3-bucket-public-acl

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_s3_bucket_acl` → `acl`
- **State JSON path**: `resources[*].instances[*].attributes.acl`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-001` — Publicly accessible cloud storage bucket (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `acl = public-read`

**Why it lands in `.tfstate`**: The bucket ACL setting is stored verbatim in state as `acl: public-read`, exposing that anonymous principals can read objects. State access immediately reveals the public exposure.

**Redacted export snippet**:

```json
{"acl":"public-read","bucket":"acme-prod-analytics-exports-example-0000"}
```

**Remediation**: Replace the public ACL with a private ACL and grant access only through bucket policies scoped to trusted principals.

## aws-s3-public-access-block-disabled

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_s3_bucket_public_access_block` → `block_public_acls`
- **State JSON path**: `resources[*].instances[*].attributes.block_public_acls`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-001` — Publicly accessible cloud storage bucket (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `block_public_acls = false`

**Why it lands in `.tfstate`**: Each public access block flag is stored as a boolean in state; `false` values show that the S3 public access guards are disabled. Reviewers with state access can spot the missing guardrails without touching the AWS API.

**Redacted export snippet**:

```json
{"block_public_acls":false,"block_public_policy":false,"bucket":"acme-prod-analytics-exports-example-0000","ignore_public_acls":false,"restrict_public_buckets":false}
```

**Remediation**: Set all four public access block flags to true on the bucket and at the account level, then remove any public bucket policy.

## aws-security-group-open-ssh

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_security_group` → `ingress[0].cidr_blocks`
- **State JSON path**: `resources[*].instances[*].attributes.ingress[0].cidr_blocks`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-002` — Unrestricted ingress to a sensitive port (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `0.0.0.0/0 → tcp port 22`

**Why it lands in `.tfstate`**: Security group ingress rules are serialized into state as an array with CIDR blocks, protocol, and port range. The `0.0.0.0/0` CIDR and port 22 stay readable so engineers can audit the open management port offline.

**Redacted export snippet**:

```json
{"id":"sg-0123456789abcdef0","ingress":[{"cidr_blocks":["0.0.0.0/0"],"from_port":22,"protocol":"tcp","to_port":22}],"name":"prod-bastion-sg","vpc_id":"vpc-0a1b2c3d4e5f60001"}
```

**Remediation**: Restrict SSH ingress to trusted bastion or VPN CIDRs and close port 22 to the public internet.

## aws-instance-imdsv1

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_instance` → `metadata_options[0].http_tokens`
- **State JSON path**: `resources[*].instances[*].attributes.metadata_options[0].http_tokens`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-006` — EC2 IMDSv2 not enforced (`MEDIUM`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `http_tokens = optional`

**Why it lands in `.tfstate`**: `metadata_options[0].http_tokens = optional` is a plain configuration value persisted in state, showing that the instance still accepts IMDSv1 requests. The value is non-secret but directly exposes SSRF credential-theft exposure.

**Redacted export snippet**:

```json
{"id":"i-0abc123456789def0","instance_type":"t3.medium","metadata_options":[{"http_endpoint":"enabled","http_tokens":"optional"}],"tags":{"Name":"api-worker-EXAMPLE"}}
```

**Remediation**: Set metadata_options.http_tokens to required and hop_limit to 1 so EC2 enforces IMDSv2 session tokens.

## aws-iam-policy-wildcard

- **Provider group**: `aws`
- **Provider registry**: `registry.terraform.io/hashicorp/aws`
- **Resource type / attribute**: `aws_iam_policy` → `policy`
- **State JSON path**: `resources[*].instances[*].attributes.policy`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-007` — Overly permissive IAM policy (`MEDIUM`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `Allow * on *`

**Why it lands in `.tfstate`**: The IAM policy document is stored as a JSON string in `attributes.policy`, so the `Allow * on *` statement is readable directly from state. State files therefore expose the full permission blast radius.

**Redacted export snippet**:

```json
{"arn":"arn:aws:iam::123456789012:policy/ci-admin-wildcard-EXAMPLE","name":"ci-admin-wildcard-EXAMPLE","policy":"{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"*\",\"Resource\":\"*\"}]}"}
```

**Remediation**: Replace wildcard Action and Resource values with least-privilege actions on specific resource ARNs.

## Related Guides

- [Google Cloud Platform (GCP)](gcp.md)
- [Microsoft Azure](azure.md)
- [Kubernetes & Helm](kubernetes-helm.md)
- [TLS, Random, Vault & Sensitive Outputs](tls-random-outputs.md)
- [Redacted Incident Report Sample](../../samples/redacted-incident-report.sample.md)

_Generated from `data/tfstate_risk_dictionary.json` · TFState Guard #37226 v0.1.1 · 100% offline reference._

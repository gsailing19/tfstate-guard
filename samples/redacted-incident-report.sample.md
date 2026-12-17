
# TFState Guard — Redacted Terraform State Report

> 100% offline export. Sensitive values and detected secrets are replaced with [REDACTED].

## Metadata

| Field | Value |
| :--- | :--- |
| State format version | 4 |
| Terraform / OpenTofu version | 1.10.4 |
| Serial | 42 |
| Lineage | [REDACTED] |
| File size | 8926 bytes |
| Streaming parse | 7 ms |
| Resources | 10 |
| Instances | 11 |

## Severity Summary

| Critical | High | Medium | Low | Total |
| ---: | ---: | ---: | ---: | ---: |
| 11 | 2 | 3 | 0 | 16 |

## Audit Findings

| ID | Severity | Rule | Category | Resource | Attribute | Finding | Safe preview |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| F-001 | CRITICAL | TFG-SEC-001 | Cloud Credential | module.iam.aws_iam_access_key.legacy_ci | id | Plaintext AWS access key material in state | •••••••• (20 chars · AWS Access Key) |
| F-002 | CRITICAL | TFG-SEC-001 | Cloud Credential | module.iam.aws_iam_access_key.legacy_ci | secret | Plaintext AWS access key material in state | •••••••• (40 chars · AWS IAM Access Key Secret) |
| F-003 | CRITICAL | TFG-CIS-002 | Network Exposure | module.network.aws_security_group.bastion_and_db | ingress[0] | Unrestricted ingress to a sensitive port | 0.0.0.0/0 → tcp port 22 |
| F-004 | CRITICAL | TFG-SEC-002 | Private Key | module.secrets.tls_private_key.deploy_ssh | private_key_pem | Plaintext private key in state | •••••••• (111 chars · Private Key PEM) |
| F-005 | CRITICAL | TFG-CIS-001 | Storage Exposure | module.storage.aws_s3_bucket_acl.exports | acl | Publicly accessible cloud storage bucket | acl = public-read |
| F-006 | CRITICAL | TFG-CIS-001 | Storage Exposure | module.storage.aws_s3_bucket_public_access_block.exports | block_public_acls | Publicly accessible cloud storage bucket | block_public_acls = false |
| F-007 | CRITICAL | TFG-CIS-001 | Storage Exposure | module.storage.aws_s3_bucket_public_access_block.exports | block_public_policy | Publicly accessible cloud storage bucket | block_public_policy = false |
| F-008 | CRITICAL | TFG-CIS-001 | Storage Exposure | module.storage.aws_s3_bucket_public_access_block.exports | ignore_public_acls | Publicly accessible cloud storage bucket | ignore_public_acls = false |
| F-009 | CRITICAL | TFG-CIS-001 | Storage Exposure | module.storage.aws_s3_bucket_public_access_block.exports | restrict_public_buckets | Publicly accessible cloud storage bucket | restrict_public_buckets = false |
| F-010 | CRITICAL | TFG-SEC-003 | Cloud Credential | output.deploy_service_token | value | Plaintext GCP credential in state | •••••••• (39 chars · GCP API Key) |
| F-011 | CRITICAL | TFG-SEC-004 | Hardcoded Secret | output.prod_db_connection_uri | value | Database connection URI with embedded password | •••••••• (88 chars · Database URI Credential) |
| F-012 | HIGH | TFG-CIS-004 | Database Exposure | module.database.aws_db_instance.orders_pg | publicly_accessible | Publicly accessible managed database | publicly_accessible = true |
| F-013 | HIGH | TFG-SEC-006 | Hardcoded Secret | module.database.aws_db_instance.orders_pg | password | Plaintext password or client secret in state | •••••••• (35 chars · Sensitive field) |
| F-014 | MEDIUM | TFG-CIS-006 | Network Exposure | module.compute.aws_instance.api_worker[0] | metadata_options[0].http_tokens | EC2 IMDSv2 not enforced | http_tokens = optional |
| F-015 | MEDIUM | TFG-CIS-005 | Encryption Disabled | module.database.aws_db_instance.orders_pg | storage_encrypted | Unencrypted storage or database | storage_encrypted = false |
| F-016 | MEDIUM | TFG-CIS-007 | Overpermissive IAM | module.iam.aws_iam_policy.ci_admin_wildcard | policy | Overly permissive IAM policy | Allow * on * |

## Outputs

| Output | Type | Sensitive | Redacted value |
| :--- | :--- | :---: | :--- |
| vpc_id | string | no | vpc-0a1b2c3d4e5f60001 |
| prod_db_connection_uri | string | yes | [REDACTED] |
| deploy_service_token | string | yes | [REDACTED] |

## Resource Inventory

### data.aws_caller_identity.current

| Field | Value |
| :--- | :--- |
| Mode | data |
| Type | aws_caller_identity |
| Name | current |
| Provider | aws |
| Instances | 1 |

#### data.aws_caller_identity.current

- Instance position: 0
- Schema version: 0
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| account_id | 123456789012 |
| arn | arn:aws:iam::123456789012:user/ci-deployer |
| id | 123456789012 |
| user_id | AIDAIOSFODNN7EXAMPLE |

### module.iam.aws_iam_access_key.legacy_ci

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_iam_access_key |
| Name | legacy_ci |
| Module | module.iam |
| Provider | aws |
| Instances | 1 |

#### module.iam.aws_iam_access_key.legacy_ci

- Instance position: 0
- Schema version: 0
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| id | [REDACTED] (AWS Access Key) |
| secret | [REDACTED] (Terraform sensitive) |
| status | Active |
| user | legacy-ci-bot |

### module.iam.aws_iam_policy.ci_admin_wildcard

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_iam_policy |
| Name | ci_admin_wildcard |
| Module | module.iam |
| Provider | aws |
| Instances | 1 |

#### module.iam.aws_iam_policy.ci_admin_wildcard

- Instance position: 0
- Schema version: 0
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| arn | arn:aws:iam::123456789012:policy/ci-admin-wildcard |
| name | ci-admin-wildcard |
| policy | {"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":"*","Resource":"*"}]} |

### module.network.aws_vpc.main

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_vpc |
| Name | main |
| Module | module.network |
| Provider | aws |
| Instances | 1 |

#### module.network.aws_vpc.main

- Instance position: 0
- Schema version: 1
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| arn | arn:aws:ec2:us-east-1:123456789012:vpc/vpc-0a1b2c3d4e5f60001 |
| cidr_block | 10.20.0.0/16 |
| enable_dns_hostnames | true |
| enable_dns_support | true |
| id | vpc-0a1b2c3d4e5f60001 |
| tags.Environment | production |
| tags.ManagedBy | terraform |

### module.network.aws_security_group.bastion_and_db

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_security_group |
| Name | bastion_and_db |
| Module | module.network |
| Provider | aws |
| Instances | 1 |

#### module.network.aws_security_group.bastion_and_db

- Instance position: 0
- Schema version: 1
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| description | Bastion SSH and DB debug ingress |
| egress[0].cidr_blocks[0] | 0.0.0.0/0 |
| egress[0].from_port | 0 |
| egress[0].protocol | -1 |
| egress[0].to_port | 0 |
| id | sg-0123456789abcdef0 |
| ingress[0].cidr_blocks[0] | 0.0.0.0/0 |
| ingress[0].description | Open SSH access (misconfigured) |
| ingress[0].from_port | 22 |
| ingress[0].protocol | tcp |
| ingress[0].to_port | 22 |
| ingress[1].cidr_blocks[0] | 0.0.0.0/0 |
| ingress[1].description | Open HTTPS traffic |
| ingress[1].from_port | 443 |
| ingress[1].protocol | tcp |
| ingress[1].to_port | 443 |
| name | prod-bastion-sg |
| vpc_id | vpc-0a1b2c3d4e5f60001 |

### module.compute.aws_instance.api_worker

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_instance |
| Name | api_worker |
| Module | module.compute |
| Provider | aws |
| Instances | 2 |

#### module.compute.aws_instance.api_worker[0]

- Instance position: 0
- Schema version: 1
- Index key: 0

| Attribute | Value |
| :--- | :--- |
| ami | ami-0c55b159cbfafe1f0 |
| availability_zone | us-east-1a |
| id | i-0abc123456789def0 |
| instance_type | t3.medium |
| key_name | prod-deploy-key |
| metadata_options[0].http_endpoint | enabled |
| metadata_options[0].http_tokens | optional |
| private_ip | 10.20.1.14 |
| tags.Name | api-worker-0 |
| tags.Tier | backend |

#### module.compute.aws_instance.api_worker[1]

- Instance position: 1
- Schema version: 1
- Index key: 1

| Attribute | Value |
| :--- | :--- |
| ami | ami-0c55b159cbfafe1f0 |
| availability_zone | us-east-1b |
| id | i-0abc123456789def1 |
| instance_type | t3.medium |
| key_name | prod-deploy-key |
| metadata_options[0].http_endpoint | enabled |
| metadata_options[0].http_tokens | required |
| private_ip | 10.20.2.19 |
| tags.Name | api-worker-1 |
| tags.Tier | backend |

### module.storage.aws_s3_bucket_acl.exports

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_s3_bucket_acl |
| Name | exports |
| Module | module.storage |
| Provider | aws |
| Instances | 1 |

#### module.storage.aws_s3_bucket_acl.exports

- Instance position: 0
- Schema version: 0
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| acl | public-read |
| bucket | acme-prod-analytics-exports-example |
| id | acme-prod-analytics-exports-example,public-read |

### module.storage.aws_s3_bucket_public_access_block.exports

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_s3_bucket_public_access_block |
| Name | exports |
| Module | module.storage |
| Provider | aws |
| Instances | 1 |

#### module.storage.aws_s3_bucket_public_access_block.exports

- Instance position: 0
- Schema version: 0
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| block_public_acls | false |
| block_public_policy | false |
| bucket | acme-prod-analytics-exports-example |
| ignore_public_acls | false |
| restrict_public_buckets | false |

### module.database.aws_db_instance.orders_pg

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | aws_db_instance |
| Name | orders_pg |
| Module | module.database |
| Provider | aws |
| Instances | 1 |

#### module.database.aws_db_instance.orders_pg

- Instance position: 0
- Schema version: 2
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| allocated_storage | 100 |
| db_name | orders |
| endpoint | prod-orders.internal.example:5432 |
| engine | postgres |
| engine_version | 16.4 |
| id | db-EXAMPLE00001 |
| instance_class | db.r6g.large |
| password | [REDACTED] (Terraform sensitive) |
| publicly_accessible | true |
| storage_encrypted | false |
| username | tf_demo_user |

### module.secrets.tls_private_key.deploy_ssh

| Field | Value |
| :--- | :--- |
| Mode | managed |
| Type | tls_private_key |
| Name | deploy_ssh |
| Module | module.secrets |
| Provider | tls |
| Instances | 1 |

#### module.secrets.tls_private_key.deploy_ssh

- Instance position: 0
- Schema version: 1
- Index key: (none)

| Attribute | Value |
| :--- | :--- |
| algorithm | RSA |
| id | example-tls-key-id-001 |
| private_key_pem | [REDACTED] (Terraform sensitive) |
| public_key_openssh | ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQEXAMPLE_PUBLIC_KEY_ONLY |

_Generated offline by TFState Guard v0.1.1. No network calls, no telemetry, no raw secrets._

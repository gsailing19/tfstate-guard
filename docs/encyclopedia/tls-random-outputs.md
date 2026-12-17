# TLS, Random, Vault & Sensitive Outputs `.tfstate` Sensitive Fields & CIS Exposures

[← Back to Encyclopedia Index](README.md)

TLS private keys, generated random passwords, Vault secret maps, and root outputs marked sensitive with database URIs or API tokens persisted in `.tfstate`.

- **Provider group**: `tls-random-outputs`
- **Providers**: `hashicorp/tls`, `hashicorp/random`, `hashicorp/vault`, `root outputs`
- **Provider registries**: `registry.terraform.io/hashicorp/tls`, `registry.terraform.io/hashicorp/random`, `registry.terraform.io/hashicorp/vault`, `terraform.io/root`
- **Entries in this guide**: 6
- **Rules covered**: `TFG-SEC-002`, `TFG-SEC-004`, `TFG-SEC-006`, `TFG-SEC-007`

## Focus Areas

- tls_private_key private_key_pem output
- random_password result
- vault_generic_secret and vault_kv_secret_v2 data maps
- Sensitive root outputs carrying database URIs and API tokens

## Entry Index

| Entry | Resource Type | Attribute | Rule | Severity | HCL Sensitive |
| :--- | :--- | :--- | :--- | :--- | :---: |
| [tls-private-key-pem](#tls-private-key-pem) | `tls_private_key` | `private_key_pem` | `TFG-SEC-002` | CRITICAL | true |
| [random-password-result](#random-password-result) | `random_password` | `result` | `TFG-SEC-006` | HIGH | true |
| [vault-generic-secret-data](#vault-generic-secret-data) | `vault_generic_secret` | `data.api_key` | `TFG-SEC-006` | HIGH | true |
| [vault-kv-secret-v2-data](#vault-kv-secret-v2-data) | `vault_kv_secret_v2` | `data.db_password` | `TFG-SEC-006` | HIGH | true |
| [output-sensitive-db-uri](#output-sensitive-db-uri) | `output` | `value` | `TFG-SEC-004` | CRITICAL | true |
| [output-sensitive-api-token](#output-sensitive-api-token) | `output` | `value` | `TFG-SEC-007` | MEDIUM | true |

## tls-private-key-pem

- **Provider group**: `tls-random-outputs`
- **Provider registry**: `registry.terraform.io/hashicorp/tls`
- **Resource type / attribute**: `tls_private_key` → `private_key_pem`
- **State JSON path**: `resources[*].instances[*].attributes.private_key_pem`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-002` — Plaintext private key in state (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (82 chars · Private Key PEM)`

**Why it lands in `.tfstate`**: `tls_private_key.private_key_pem` is marked sensitive in the TLS provider schema, yet the full PEM private key is stored as raw UTF-8 in state. Downstream resources need the key, but the state file becomes a credential store for the private key.

**Redacted export snippet**:

```json
{"algorithm":"RSA","id":"example-tls-key-id-001","private_key_pem":"[REDACTED]","public_key_openssh":"ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQEXAMPLE_PUBLIC_KEY_ONLY"}
```

**Remediation**: Rotate the key pair, generate keys with an external KMS or secret manager, and remove tls_private_key resources from persisted state.

## random-password-result

- **Provider group**: `tls-random-outputs`
- **Provider registry**: `registry.terraform.io/hashicorp/random`
- **Resource type / attribute**: `random_password` → `result`
- **State JSON path**: `resources[*].instances[*].attributes.result`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (36 chars · Generated password)`

**Why it lands in `.tfstate`**: `random_password.result` is marked sensitive, but Terraform persists the generated password in plaintext state because downstream resources consume it during apply. The state file itself becomes the password vault.

**Redacted export snippet**:

```json
{"length":32,"result":"[REDACTED]","special":true}
```

**Remediation**: Rotate the generated password, move random credential generation to a secret manager or ephemeral resource, and keep the value out of state.

## vault-generic-secret-data

- **Provider group**: `tls-random-outputs`
- **Provider registry**: `registry.terraform.io/hashicorp/vault`
- **Resource type / attribute**: `vault_generic_secret` → `data.api_key`
- **State JSON path**: `resources[*].instances[*].attributes.data.api_key`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (31 chars · Secret map entry)`

**Why it lands in `.tfstate`**: `vault_generic_secret` reads a secret from Vault and writes the returned key/value map into `attributes.data` in plaintext state. The Vault secret is only as protected as the `.tfstate` file.

**Redacted export snippet**:

```json
{"data":{"api_key":"[REDACTED]"},"path":"secret/data/example-app"}
```

**Remediation**: Rotate the API key, consume Vault secrets through the Vault agent or CSI driver at runtime, and remove the secret data resource from state.

## vault-kv-secret-v2-data

- **Provider group**: `tls-random-outputs`
- **Provider registry**: `registry.terraform.io/hashicorp/vault`
- **Resource type / attribute**: `vault_kv_secret_v2` → `data.db_password`
- **State JSON path**: `resources[*].instances[*].attributes.data.db_password`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (32 chars · Secret map entry)`

**Why it lands in `.tfstate`**: `vault_kv_secret_v2` persists the fetched KV secret map in `attributes.data` as raw state JSON, even though the provider marks it sensitive. The value is cached in state after the read until the resource is removed.

**Redacted export snippet**:

```json
{"data":{"db_password":"[REDACTED]"},"mount":"secret","name":"example/kv"}
```

**Remediation**: Rotate the database password, use dynamic Vault database credentials or runtime injection, and stop caching KV secrets in Terraform state.

## output-sensitive-db-uri

- **Provider group**: `tls-random-outputs`
- **Provider registry**: `terraform.io/root`
- **Resource type / attribute**: `output` → `value`
- **State JSON path**: `outputs.prod_db_connection_uri.value`
- **Nesting depth**: `3` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-004` — Database connection URI with embedded password (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (88 chars · Database URI Credential)`

**Why it lands in `.tfstate`**: Root outputs marked `sensitive: true` still store their exact `value` in `.tfstate` so `terraform output` can read them later. The database URI password is therefore present in plaintext in the state file.

**Redacted export snippet**:

```json
{"sensitive":true,"type":"string","value":"[REDACTED]"}
```

**Remediation**: Rotate the database password, remove the sensitive output, and have consumers fetch credentials directly from a secret manager.

## output-sensitive-api-token

- **Provider group**: `tls-random-outputs`
- **Provider registry**: `terraform.io/root`
- **Resource type / attribute**: `output` → `value`
- **State JSON path**: `outputs.deploy_api_token.value`
- **Nesting depth**: `3` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-007` — Sensitive output stored in state (`MEDIUM`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (31 chars · Terraform sensitive output)`

**Why it lands in `.tfstate`**: An output marked `sensitive: true` is only hidden from CLI display; its raw value remains in `outputs.<name>.value` in the state file. The opaque API token is persisted in plaintext and flagged as TFG-SEC-007.

**Redacted export snippet**:

```json
{"sensitive":true,"type":"string","value":"[REDACTED]"}
```

**Remediation**: Remove the sensitive output, rotate the API token, and distribute it directly from a secret manager instead of Terraform state.

## Related Guides

- [Amazon Web Services (AWS)](aws.md)
- [Google Cloud Platform (GCP)](gcp.md)
- [Microsoft Azure](azure.md)
- [Kubernetes & Helm](kubernetes-helm.md)
- [Redacted Incident Report Sample](../../samples/redacted-incident-report.sample.md)

_Generated from `data/tfstate_risk_dictionary.json` · TFState Guard #37226 v0.1.1 · 100% offline reference._

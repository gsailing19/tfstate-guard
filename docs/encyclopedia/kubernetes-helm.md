# Kubernetes & Helm `.tfstate` Sensitive Fields & CIS Exposures

[← Back to Encyclopedia Index](README.md)

Kubernetes Secret data maps, kubeconfig private key material, bearer auth tokens, and Helm release set_sensitive or metadata database URIs persisted in `.tfstate`.

- **Provider group**: `kubernetes-helm`
- **Providers**: `hashicorp/kubernetes`, `hashicorp/helm`
- **Provider registries**: `registry.terraform.io/hashicorp/kubernetes`, `registry.terraform.io/hashicorp/helm`
- **Entries in this guide**: 5
- **Rules covered**: `TFG-SEC-002`, `TFG-SEC-004`, `TFG-SEC-005`, `TFG-SEC-006`

## Focus Areas

- kubernetes_secret and kubernetes_secret_v1 data.* values
- kubeconfig raw client key credentials and auth tokens
- helm_release set_sensitive and metadata database connection URIs

## Entry Index

| Entry | Resource Type | Attribute | Rule | Severity | HCL Sensitive |
| :--- | :--- | :--- | :--- | :--- | :---: |
| [kubernetes-secret-data-password](#kubernetes-secret-data-password) | `kubernetes_secret` | `data.db_password` | `TFG-SEC-006` | HIGH | true |
| [kubernetes-secret-kubeconfig-client-key](#kubernetes-secret-kubeconfig-client-key) | `kubernetes_secret_v1` | `data.kubeconfig` | `TFG-SEC-002` | CRITICAL | true |
| [kubernetes-secret-auth-token](#kubernetes-secret-auth-token) | `kubernetes_secret_v1` | `data.auth_token` | `TFG-SEC-005` | HIGH | true |
| [helm-release-set-sensitive-db-uri](#helm-release-set-sensitive-db-uri) | `helm_release` | `set_sensitive[0].value` | `TFG-SEC-004` | CRITICAL | true |
| [helm-release-metadata-db-uri](#helm-release-metadata-db-uri) | `helm_release` | `metadata[0].db_uri` | `TFG-SEC-004` | CRITICAL | false |

## kubernetes-secret-data-password

- **Provider group**: `kubernetes-helm`
- **Provider registry**: `registry.terraform.io/hashicorp/kubernetes`
- **Resource type / attribute**: `kubernetes_secret` → `data.db_password`
- **State JSON path**: `resources[*].instances[*].attributes.data.db_password`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (32 chars · Secret map entry)`

**Why it lands in `.tfstate`**: `kubernetes_secret.data` values are masked in plan output and marked sensitive, yet Terraform serializes every map entry as raw state JSON. The password remains readable in `.tfstate` unless the entire secret is managed outside Terraform state.

**Redacted export snippet**:

```json
{"data":{"db_password":"[REDACTED]"},"metadata":[{"name":"orders-db","namespace":"production"}],"type":"Opaque"}
```

**Remediation**: Use External Secrets Operator or the Secrets Store CSI driver so credentials stay out of Terraform state and are referenced from a secret manager.

## kubernetes-secret-kubeconfig-client-key

- **Provider group**: `kubernetes-helm`
- **Provider registry**: `registry.terraform.io/hashicorp/kubernetes`
- **Resource type / attribute**: `kubernetes_secret_v1` → `data.kubeconfig`
- **State JSON path**: `resources[*].instances[*].attributes.data.kubeconfig`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-002` — Plaintext private key in state (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (82 chars · Private Key PEM)`

**Why it lands in `.tfstate`**: A kubeconfig blob stored in a Kubernetes secret's `data` map is persisted in state; when it carries raw client key material, Terraform keeps the PEM block in plaintext JSON despite sensitive_attributes. State readers can extract cluster credentials.

**Redacted export snippet**:

```json
{"data":{"kubeconfig":"[REDACTED]"},"metadata":[{"name":"cluster-access","namespace":"production"}],"type":"Opaque"}
```

**Remediation**: Rotate the kubeconfig client key, issue short-lived cluster credentials through workload identity or OIDC, and remove raw key material from state.

## kubernetes-secret-auth-token

- **Provider group**: `kubernetes-helm`
- **Provider registry**: `registry.terraform.io/hashicorp/kubernetes`
- **Resource type / attribute**: `kubernetes_secret_v1` → `data.auth_token`
- **State JSON path**: `resources[*].instances[*].attributes.data.auth_token`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-005` — Hardcoded API or authentication token in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (38 chars · API / Auth Token)`

**Why it lands in `.tfstate`**: Bearer credentials inside a Kubernetes secret's `data` map are written to state as raw strings, even when sensitive_attributes masks them in the UI. The token can be copied directly from the state file.

**Redacted export snippet**:

```json
{"data":{"auth_token":"[REDACTED]"},"metadata":[{"name":"ci-hook","namespace":"production"}],"type":"Opaque"}
```

**Remediation**: Revoke and rotate the bearer token, inject it at runtime with a secret operator, and remove the static token from Terraform state.

## helm-release-set-sensitive-db-uri

- **Provider group**: `kubernetes-helm`
- **Provider registry**: `registry.terraform.io/hashicorp/helm`
- **Resource type / attribute**: `helm_release` → `set_sensitive[0].value`
- **State JSON path**: `resources[*].instances[*].attributes.set_sensitive[0].value`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-004` — Database connection URI with embedded password (`CRITICAL`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (88 chars · Database URI Credential)`

**Why it lands in `.tfstate`**: `helm_release.set_sensitive` is designed to hide values in Helm CLI output, but Terraform still stores each `{name, value}` pair, including the DB connection URI, as plaintext state JSON. `sensitive = true` never encrypts the state attribute.

**Redacted export snippet**:

```json
{"chart":"example/orders","name":"orders","namespace":"production","set_sensitive":[{"name":"database_url","type":"string","value":"[REDACTED]"}]}
```

**Remediation**: Rotate the database password, pass credentials through an external secret reference or chart values sourced from a secret manager, and stop storing the URI in set_sensitive.

## helm-release-metadata-db-uri

- **Provider group**: `kubernetes-helm`
- **Provider registry**: `registry.terraform.io/hashicorp/helm`
- **Resource type / attribute**: `helm_release` → `metadata[0].db_uri`
- **State JSON path**: `resources[*].instances[*].attributes.metadata[0].db_uri`
- **Nesting depth**: `5` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-004` — Database connection URI with embedded password (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `•••••••• (72 chars · Database URI Credential)`

**Why it lands in `.tfstate`**: Helm release metadata persisted in state can echo chart values such as a database URI; the URI string is serialized verbatim under `metadata`. State readers obtain the embedded password without querying the cluster.

**Redacted export snippet**:

```json
{"chart":"example/orders","metadata":[{"chart":"orders","db_uri":"[REDACTED]","revision":3}],"name":"orders","namespace":"production"}
```

**Remediation**: Rotate the Redis password, inject the connection string from a Kubernetes secret populated outside Terraform, and scrub it from Helm metadata values.

## Related Guides

- [Amazon Web Services (AWS)](aws.md)
- [Google Cloud Platform (GCP)](gcp.md)
- [Microsoft Azure](azure.md)
- [TLS, Random, Vault & Sensitive Outputs](tls-random-outputs.md)
- [Redacted Incident Report Sample](../../samples/redacted-incident-report.sample.md)

_Generated from `data/tfstate_risk_dictionary.json` · TFState Guard #37226 v0.1.1 · 100% offline reference._

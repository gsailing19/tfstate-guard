# Microsoft Azure `.tfstate` Sensitive Fields & CIS Exposures

[← Back to Encyclopedia Index](README.md)

PostgreSQL administrator passwords, storage account access keys, Key Vault secret values, Redis access keys, and open NSG inbound rules persisted in `.tfstate`.

- **Provider group**: `azure`
- **Providers**: `hashicorp/azurerm`
- **Provider registries**: `registry.terraform.io/hashicorp/azurerm`
- **Entries in this guide**: 6
- **Rules covered**: `TFG-CIS-002`, `TFG-CIS-003`, `TFG-SEC-006`

## Focus Areas

- PostgreSQL administrator passwords
- Storage account primary access keys
- Key Vault secret values
- Redis Cache primary access keys
- NSG inbound 0.0.0.0/0 rules for port 3389 and non-web ports

## Entry Index

| Entry | Resource Type | Attribute | Rule | Severity | HCL Sensitive |
| :--- | :--- | :--- | :--- | :--- | :---: |
| [azure-postgres-admin-password](#azure-postgres-admin-password) | `azurerm_postgresql_server` | `administrator_login_password` | `TFG-SEC-006` | HIGH | true |
| [azure-storage-primary-access-key](#azure-storage-primary-access-key) | `azurerm_storage_account` | `primary_access_key` | `TFG-SEC-006` | HIGH | true |
| [azure-keyvault-secret-value](#azure-keyvault-secret-value) | `azurerm_key_vault_secret` | `value` | `TFG-SEC-006` | HIGH | true |
| [azure-redis-primary-access-key](#azure-redis-primary-access-key) | `azurerm_redis_cache` | `primary_access_key` | `TFG-SEC-006` | HIGH | true |
| [azure-nsg-open-rdp](#azure-nsg-open-rdp) | `azurerm_network_security_rule` | `destination_port_range` | `TFG-CIS-002` | CRITICAL | false |
| [azure-nsg-nonweb-ingress](#azure-nsg-nonweb-ingress) | `azurerm_network_security_rule` | `destination_port_range` | `TFG-CIS-003` | HIGH | false |

## azure-postgres-admin-password

- **Provider group**: `azure`
- **Provider registry**: `registry.terraform.io/hashicorp/azurerm`
- **Resource type / attribute**: `azurerm_postgresql_server` → `administrator_login_password`
- **State JSON path**: `resources[*].instances[*].attributes.administrator_login_password`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (32 chars · Sensitive field)`

**Why it lands in `.tfstate`**: `administrator_login_password` is marked sensitive in the AzureRM schema, yet Terraform stores it as raw UTF-8 in state for refresh and plan operations. The state file, backups, and CI artifacts therefore hold the database admin password.

**Redacted export snippet**:

```json
{"administrator_login":"tf_demo_admin","administrator_login_password":"[REDACTED]","location":"eastus","name":"orders-pg-example","sku_name":"GP_Gen5_2"}
```

**Remediation**: Rotate the PostgreSQL administrator password, store it in Azure Key Vault, and reference it from the application at runtime.

## azure-storage-primary-access-key

- **Provider group**: `azure`
- **Provider registry**: `registry.terraform.io/hashicorp/azurerm`
- **Resource type / attribute**: `azurerm_storage_account` → `primary_access_key`
- **State JSON path**: `resources[*].instances[*].attributes.primary_access_key`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (35 chars · Sensitive field)`

**Why it lands in `.tfstate`**: `primary_access_key` is a computed secret returned by Azure and persisted in state so dependent resources can reference it. The provider marks it sensitive, but state still contains the raw key string.

**Redacted export snippet**:

```json
{"account_tier":"Standard","location":"eastus","name":"exampleprodstorage","primary_access_key":"[REDACTED]","primary_location":"eastus"}
```

**Remediation**: Rotate the storage account keys, disable shared key access, and use Azure AD role assignments or managed identity instead.

## azure-keyvault-secret-value

- **Provider group**: `azure`
- **Provider registry**: `registry.terraform.io/hashicorp/azurerm`
- **Resource type / attribute**: `azurerm_key_vault_secret` → `value`
- **State JSON path**: `resources[*].instances[*].attributes.value`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (39 chars · Terraform sensitive)`

**Why it lands in `.tfstate`**: `azurerm_key_vault_secret` stores the secret payload in `attributes.value` as plaintext state JSON despite sensitive schema metadata. Copying a key vault secret through Terraform puts the value into state unless state access is tightly restricted.

**Redacted export snippet**:

```json
{"key_vault_id":"/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/example-rg/providers/Microsoft.KeyVault/vaults/example-kv","name":"orders-db-password","value":"[REDACTED]"}
```

**Remediation**: Keep secret material in Key Vault and reference it via managed identity or data-plane lookups instead of persisting it in Terraform state.

## azure-redis-primary-access-key

- **Provider group**: `azure`
- **Provider registry**: `registry.terraform.io/hashicorp/azurerm`
- **Resource type / attribute**: `azurerm_redis_cache` → `primary_access_key`
- **State JSON path**: `resources[*].instances[*].attributes.primary_access_key`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `secret` · `TFG-SEC-006` — Plaintext password or client secret in state (`HIGH`)
- **HCL sensitive marked**: `true`
- **Safe inspector preview**: `•••••••• (33 chars · Sensitive field)`

**Why it lands in `.tfstate`**: `primary_access_key` is a computed Azure Cache for Redis credential persisted in plaintext state for downstream connection strings. The provider masks it in CLI output only, not in the `.tfstate` file.

**Redacted export snippet**:

```json
{"capacity":1,"family":"C","hostname":"example-cache.redis.cache.windows.net","name":"example-cache","primary_access_key":"[REDACTED]","sku_name":"Standard"}
```

**Remediation**: Rotate the Redis access key, enable Azure AD authentication and private endpoints, and avoid persisting keys in state.

## azure-nsg-open-rdp

- **Provider group**: `azure`
- **Provider registry**: `registry.terraform.io/hashicorp/azurerm`
- **Resource type / attribute**: `azurerm_network_security_rule` → `destination_port_range`
- **State JSON path**: `resources[*].instances[*].attributes.destination_port_range`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-002` — Unrestricted ingress to a sensitive port (`CRITICAL`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `0.0.0.0/0 → tcp port 3389`

**Why it lands in `.tfstate`**: Network security rule attributes are stored as plain JSON in state, including `source_address_prefix: 0.0.0.0/0` and `destination_port_range: 3389`. State readers can immediately see that RDP is exposed to the internet.

**Redacted export snippet**:

```json
{"access":"Allow","description":"EXAMPLE RDP ingress rule","destination_port_range":"3389","direction":"Inbound","name":"allow-rdp-public-EXAMPLE","priority":100,"protocol":"Tcp","source_address_prefix":"0.0.0.0/0"}
```

**Remediation**: Restrict RDP ingress to trusted management CIDRs or Azure Bastion and remove the 0.0.0.0/0 allow rule.

## azure-nsg-nonweb-ingress

- **Provider group**: `azure`
- **Provider registry**: `registry.terraform.io/hashicorp/azurerm`
- **Resource type / attribute**: `azurerm_network_security_rule` → `destination_port_range`
- **State JSON path**: `resources[*].instances[*].attributes.destination_port_range`
- **Nesting depth**: `4` dotted path segments from the state root
- **Pillar / rule**: `cis` · `TFG-CIS-003` — Unrestricted ingress to a non-web port (`HIGH`)
- **HCL sensitive marked**: `false`
- **Safe inspector preview**: `0.0.0.0/0 → tcp port 8080`

**Why it lands in `.tfstate`**: The NSG rule's non-web port and open source prefix are plain configuration values persisted in state. `0.0.0.0/0` ingress to port 8080 shows that an application port is internet-facing.

**Redacted export snippet**:

```json
{"access":"Allow","description":"EXAMPLE non-web ingress rule","destination_port_range":"8080","direction":"Inbound","name":"allow-app-debug-EXAMPLE","priority":110,"protocol":"Tcp","source_address_prefix":"0.0.0.0/0"}
```

**Remediation**: Remove the 0.0.0.0/0 rule for the non-web port and route traffic through Azure Application Gateway or Front Door with restricted backend access.

## Related Guides

- [Amazon Web Services (AWS)](aws.md)
- [Google Cloud Platform (GCP)](gcp.md)
- [Kubernetes & Helm](kubernetes-helm.md)
- [TLS, Random, Vault & Sensitive Outputs](tls-random-outputs.md)
- [Redacted Incident Report Sample](../../samples/redacted-incident-report.sample.md)

_Generated from `data/tfstate_risk_dictionary.json` · TFState Guard #37226 v0.1.1 · 100% offline reference._

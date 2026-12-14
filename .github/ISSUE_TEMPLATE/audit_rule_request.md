---
name: Audit Rule / Feature Request
about: Suggest a new offline secret detection or CIS misconfiguration rule (AWS, GCP, Azure, K8s, OpenTofu)
title: "[Rule Request] "
labels: enhancement
---

### Cloud Provider / Terraform Resource Type
(e.g., `azurerm_storage_account`, `google_sql_database_instance`, `aws_eks_cluster`, OpenTofu encrypted state)

### Risk / Misconfiguration to Detect
Describe what attribute or pattern inside `.tfstate` indicates a security risk or leaked secret.

### Synthetic Example Snippet (No real secrets!)
```json
{
  "type": "example_resource",
  "attributes": {
    "example_flag": false
  }
}
```

### Suggested Severity & Remediation
- Severity: `CRITICAL` / `HIGH` / `MEDIUM`
- Recommended fix: ...

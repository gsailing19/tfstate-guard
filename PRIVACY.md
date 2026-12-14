# Privacy Policy — TFState Guard

**Effective Date**: December 10, 2026  
**Developer**: sailing G (`https://plugins.jetbrains.com/vendor/sailing-g`)  
**Plugin**: TFState Guard (`com.sailingg.tfstateguard`)

## 1. Zero Data Collection (100% Local & Air-Gapped)

**TFState Guard does not collect, transmit, store remotely, or share any personal data, infrastructure data, or telemetry.**

- **Zero Network Requests**: The plugin makes no outbound HTTP/HTTPS, WebSocket, DNS, or telemetry requests of any kind.
- **Local-Only File Processing**: All `.tfstate`, `.tfstate.backup`, and `.tfstate.*.backup` parsing, secret masking, security/CIS auditing, and redacted Markdown/JSON exports execute strictly in local memory inside your JetBrains IDE.
- **No Analytics or Tracking**: No usage beacons, crash uploaders, advertising SDKs, or third-party trackers are embedded in the plugin.

## 2. Local IDE Operations

- **Clipboard / File Export**: Only when you explicitly click **Copy** or **Save** in the Redacted Export tab does the plugin write the sanitized (redacted) text to your local system clipboard or a local file path that you choose.
- **Temporary In-Memory Reveal**: Clicking to reveal a masked field displays the value locally in your IDE view only and never persists unmasked copies to disk or external services.

## 3. JetBrains Marketplace Platform Data

When you browse, install, or update TFState Guard through JetBrains Marketplace, JetBrains s.r.o. may collect platform-level installation and download metrics under the [JetBrains Privacy Policy](https://www.jetbrains.com/legal/docs/privacy/privacy/). The Developer receives only aggregated, anonymized Marketplace statistics provided by JetBrains.

## 4. Contact

For questions or issue reports regarding TFState Guard or this Privacy Policy, please reach the Developer via the **sailing G** vendor page on JetBrains Marketplace (`https://plugins.jetbrains.com/vendor/sailing-g`).

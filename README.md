# VOIPALBANIA Billing Enterprise — v1.0.45 / r67

Clean Ubuntu Server 24.04 amd64 installation. In a root shell on the new machine:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

The installation runs unattended. No configuration file, manual credentials or answers are required. The installer discovers the local address and available machine resources, generates private credentials, and prints the portal URL, administrator username and password at completion. Open the local IP first using standard ports 80/443; configure company, domain and public SSL later through the web panel. The first administrator login presents license activation. Existing installations are refused, never overwritten.

Git distributes only the protected package. Local open and protected bundles use their adjacent signed archive and metadata with the same `./install.sh` entry point. No operating-company data, customer/carrier identities, CDRs, invoices, balances, sessions or runtime credentials are included.

New in r67: additive feature-detected native MySQL AppArmor sys_nice permission, request-scoped recursive CLI plugin bootstrap reuse, conditional monthly reporting discovery and narrow23-column reporting projection instead of254. Native aggregates, financial writers, reporting zones and existing web permission boundaries retained. All previous r66 corrections and version1.0.45 retained. No working email recipients or retention activation choices are copied.

This release retains earlier clean-install corrections and includes the final deployed GO queue/admission/boot/completed-receipt changes, dynamic endpoint reconciliation, stable CDR customer identity, editable FS profile addressing/names and native retirement, dashboard aggregation, typed metadata reads, elimination of housekeeping queries when no cycle can run, indexed security lookups, native temporary read-only SSH payloads and incremental FS journal cursors, conditional dirty/call-map triggers and the optional cron argument default. Financial calculations, routing, roles and existing UI are preserved.

Resource planning follows the installation environment and existing maintenance configuration. The MySQL I/O policy feature-detects supported variables and preserves administrator overrides and durability (commit=1, binlog=1, doublewrite enabled). Startup doublewrite grouping128 follows a documented upstream default; this is not live hardware autotuning. No RAID/controller/drive-cache policy is applied. Automatic security updates remain enabled; automatic reboot is disabled. Financial retention remains Protected on fresh installs; working-server activation choices and private recipients are not shipped.

Acceptance scope and limitations are in the release notes. Isolated Ubuntu systems share the host kernel; these checks do not replace physical-server/kernel, public-CA, external SMTP/merchant or full real-FreeSWITCH traffic/load acceptance. No guarantee that all future latency exceeds/never exceeds a threshold is made. Transient package download failures are retried within the target APT retry policy (native default3); partial repository-index failures are detected instead of continuing with missing packages. Permanent dependency/signature errors remain failures, with root-only diagnostics retained on the target.

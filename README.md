# VOIPALBANIA Billing Enterprise — 1.0.55 / r83

On a clean Ubuntu Server 24.04 amd64 host, as root:

```sh
curl -fsSL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

Use the new installation credentials printed by the installer. For a local archive installation, keep the protected archive and its signature adjacent to the installer. The bootstrap verifies SHA256 and the Ed25519 signature. Existing installations are protected against accidental overwrite.

## r83 approved corrections

- DNC and Blocked CLI use the saved account-specific number or prefix at its full length. Fixed ten-digit truncation and an unnecessary four-digit minimum are removed. Native destination normalization, required-field validation, tenant/account isolation and rejection behavior remain in use.
- Calls reports display filtered global totals for supplier duration, purchase cost and sale cost, with Records Count on the same footer row. Totals include all matching records rather than only the visible page; existing pagination, customer/reseller scope, identity filters and exports remain intact.
- Duration totals follow the existing seconds or minutes:seconds selector without changing stored clocks. The compact footer inherits the native CDR typography and theme colors, including light/dark appearance.
- Exact decimal sums and count share the report aggregate, avoiding an additional full CDR read. Existing historical currency units remain authoritative; this revision does not introduce new conversion into the administrator reference currency.

All prior qualified central multi-FS reservation, independent native supplier/customer billing, routing, tax, bundle, report, maintenance, security, role and deployment behavior is inherited unchanged. The Go binary and original-vendor unpatched FreeSWITCH installer are unchanged. No individual RAID/cache setting is distributed.

Clean packages contain no operating customers, carriers, personal rates, CDRs, invoices, wallets, sessions, credentials or network/SSH settings. Credentials and runtime configuration are generated/discovered on the new installation. Financial retention starts Protected. Native web write privileges remain scoped to the required data/work paths; application code and root secrets stay protected.

Both local setup variants receive actual unattended ./install.sh installation and installed financial, reservation, permissions, role/export and browser checks before release publication. The public raw-main bootstrap receives a separate fresh-install verification after publication, recorded in the release notes. Tests share the test-host kernel; physical reboot/power-loss, peak traffic, external SMTP/merchant/public-CA acceptance and universal latency guarantees are outside this evidence. Historical latency attribution remains a separate investigation.

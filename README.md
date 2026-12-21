## Release 1.0.58 / r86

Includes the approved 21 December corrections: saved browser live-refresh preferences scoped by viewer and FreeSWITCH server; fewer duplicate MySQL metadata reads in dynamic resource capacity checks; index-based domain-job retention preserving the existing age/count policy. Two PHP pools, native rating/wallet/reservation/CDR/invoice behavior, viewer currency/time zones, UI and unpatched FreeSWITCH installer are preserved. No operational data or credentials shipped.

The open distribution installs only from its adjacent local archive and signature; this repository distributes the protected Git installer. Local candidate acceptance and a full public raw-main fresh installation are verified separately. See the release notes for completed acceptance evidence and limitations.

# VOIPALBANIA Billing Enterprise — 1.0.58 / r86

Protected Git distribution. On a clean Ubuntu Server 24.04 amd64 host, as root:

```sh
curl -fsSL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

The protected bootstrap fetches the pinned signed Git release, verifies SHA256/Ed25519 and performs the complete native unattended installation. Use the new generated installation credentials printed at completion. Existing installations are protected against accidental overwrite. The separate unprotected distribution uses its adjacent LOCAL archive and local installer only; its entry point has no Git download/fallback.

## Approved 19 December corrections

- Monetary reports follow the configured viewer currency: the administrator active web base currency; customers/resellers their own account currency. Existing native exchange-rate refresh and decimal Billing_fx arithmetic are reused, without a fixed operational currency or exchange rate.
- CDR costs, complete filtered totals and exports, Monin/dashboard, QoS aggregation/sorting, business/payment/call-usage reports, account-list balances and destination rate lists use the selected viewer denomination. Missing required nonzero conversion rates fail explicitly rather than silently relabelling or zeroing money.
- Purchase/sale/reseller display precision follows the native recorded financial precision. Unnecessary trailing zeros are removed, without changing stored CDRs, ledgers, wallets, reservations, invoices or tariff write inputs. Existing CDR footer layout, columns, seconds/minutes control and theme styling are preserved.
- Customer/reseller This Month dashboard links open the current calendar month in the viewer reporting zone; Today opens that day. Existing CDR filters and role isolation remain intact.
- Incoming rate CSV export checks its result after fetching it. Native billing/routing/tax/bundle/invoice engines and original contractual currency are preserved. Reporting valuation at latest available rates does not rerate historical transactions or rewrite original financial documents.
- Monin shares the required monetary aggregate, reuses the existing connection and avoids per-row FX queries. Cached/native read representation includes financial precision metadata. No new server-specific constants, FS patches or installed FS agents are introduced.

All previous approved fixes, including account-scoped DNC/CLI prefix rules, central multi-FS reservations, independent supplier/customer billing, native time zones, maintenance/security/deployment and two PHP pools, remain included. The Go binary and original vendor FreeSWITCH installer are unchanged. No individual RAID/cache setting is distributed.

Both distributions are clean fresh-install packages: no working customers, carriers, personal rates, CDRs, invoices, wallets, sessions, credentials or network/SSH settings. Runtime configuration and credentials are generated/discovered on installation. Financial retention starts Protected. Required web work/upload/XML paths remain writable; application code and private secrets remain protected.

The two local full-install candidates receive installation, generated-login, actual installed correction, web-permission, financial and reservation tests before publication. The published raw-main Git entry point receives its own full fresh installation and acceptance after publication. Tests share the test-host kernel; physical reboot/power loss, peak traffic, operational external licence/SMTP/merchant/public-CA acceptance and universal latency guarantees are outside this evidence.

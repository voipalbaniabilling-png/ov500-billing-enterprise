# Release 1.0.60 / r88

Includes the approved 23 December independent per-call admission and renewal, shorter validated financial transactions, and reduced ringing renewal work. Completed disk receipts no longer consume the working-RAM budget. The intermediate per-write disk capacity probes are excluded. Native rating, central multi-FS reservations, financial results, currencies, time zones, UI and the unpatched FreeSWITCH installer are preserved. Clean packages contain no operating records or credentials.

Both package installation entry points are verified through clean unattended installations with generated admin credentials, web permissions and two PHP pools. The open distribution installs exclusively from its adjacent local archive and signature; the public protected distribution uses this Git bootstrap. Public standalone network installation is verified separately after publication. No physical reboot, peak traffic or universal latency guarantee.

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

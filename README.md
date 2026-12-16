# VOIPALBANIA Billing Enterprise — 1.0.52 / r80

On a clean Ubuntu Server 24.04 amd64 host, as root:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

The protected clean distribution installs without manual configuration and generates new private credentials. Configure the company/domain and license through the existing web interface. No working customer/carrier records, wallets, CDRs, invoices, sessions or operating-server credentials are distributed. Financial retention remains Protected.

For a separate clean Debian 12 FreeSWITCH host, as root:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install-fs.sh -o install-fs.sh
chmod +x install-fs.sh
./install-fs.sh
```

The FS installer builds pinned ORIGINAL vendor sources: FreeSWITCH 1.11.4 and Sofia-SIP 1.13.19, without local core/Sofia patches or a third-party G729 adapter. It embeds no existing SSH connection, IP, password, traffic profile or account configuration. A fresh unique local ESL secret is generated. Connect and configure the new server through Billing afterwards; no customer SIP profile is opened by the bootstrap.

G729 passthrough uses the original module. Full G729 encode/decode is not installed; official G729 conversion requires a compatible vendor module and licence. PCMA/PCMU transcoding uses native supported codecs.

r78 aligns Billing's no-transcoding codec selection across both call legs using documented native FS variables, preserves configured user/carrier policies and the independent A/B financial clocks, and withdraws the earlier local FS media patches. Existing UI, roles, currencies, report time zones, financial engines, web permissions and other prior corrections remain. The public FS script and the copy in each Billing setup are identical.

Only the protected archive, signature and checksums are published as release assets. Source/installer history and detailed release notes remain available. Isolated acceptance shares the host kernel; physical reboot/power loss, peak traffic, external SMTP/merchant/public-CA acceptance are separate operational checks.

## r79 updates

- Shared central prepaid/postpaid reservations use the qualified R3 deadline controller, with fresh reauthorization when a delayed grant can no longer be safely used. The existing configured minimum remains supported; no universal fixed lifetime or new traffic cap is introduced. Billing adapts to native multi-FS servers; no FreeSWITCH patch.
- Reuse the parsed immutable credit snapshot in each PHP worker only when the freshly locked SQL snapshot still matches its digest. Central balances and reservations remain authoritative in SQL. Retire cache entries with the worker's current call group/settlement.
- Calls reporting supports Seconds or Minutes (min:sec) in existing columns and CSV/TXT/XLS/XLSX for administrator/customer/reseller. Filtering uses the same original seconds; costs, rating, roles, currencies and time zones are unchanged. Advanced filters start closed with +.
- Fresh installation enables the same approved adaptive reservation mode. Both clean variants retain empty schemas and Protected financial retention; no working-server configuration, credentials or data are packaged.

The vendor-original FS installer is byte-identical to r78 and remains unpatched. Only the protected setup is published. Local/full public installation and acceptance results are recorded in the release after completion. Isolated guests share the133host kernel; external SMTP/merchant/CA, physical reboot/power loss and universal peak-load guarantees are not implied.

## r80 approved corrections

- Native final `GATEWAY_DOWN` with no answer, billed time or created supplier-leg identity now follows the existing native Billing closure instead of waiting indefinitely for a nonexistent carrier CDR. Source failure reporting is retained; real supplier legs and their independent clocks still require native financial evidence.
- Unchanged `pending` credit checkpoints are no longer rewritten merely for a new unused proposal token/deadline. All identity/source/clock validations remain; real checkpoint changes, active authorizations, central reservations and native final settlement remain authoritative.
- Both clean variants retain r79 central adaptive multi-FS prepaid/postpaid reservation, immutable parsed snapshot caching and Calls seconds/min:sec display/export. Native finance, currencies, time zones, roles, UI and configured web privileges are preserved.

No working-server customers, carriers, CDRs, invoices, balances, sessions, runtime credentials or personal network/SSH configuration are included. Financial retention remains Protected on fresh installation. Individual RAID/cache settings are excluded.

The original-vendor FreeSWITCH installer is unchanged and unpatched. Full G729 encode/decode is not bundled.

Both local ./install.sh installations and installed regression/permission checks are verified before publication. The public raw-main bootstrap receives its own fresh-install verification after publication. Guests share the test-host kernel; no physical reboot/power-loss, peak-traffic, external SMTP/merchant/public-CA or universal latency guarantee is implied. These changes do not constitute a guarantee that every source of processing latency has been eliminated.

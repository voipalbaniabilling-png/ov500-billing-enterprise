# VOIPALBANIA Billing Enterprise — 1.0.50 / r77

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

r77 aligns Billing's no-transcoding codec selection across both call legs using documented native FS variables, preserves configured user/carrier policies and the independent A/B financial clocks, and withdraws the earlier local FS media patches. Existing UI, roles, currencies, report time zones, financial engines, web permissions and other prior corrections remain. The public FS script and the copy in each Billing setup are identical.

Only the protected archive, signature and checksums are published as release assets. Source/installer history and detailed release notes remain available. Isolated acceptance shares the host kernel; physical reboot/power loss, peak traffic, external SMTP/merchant/public-CA acceptance are separate operational checks.

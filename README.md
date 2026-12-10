# VOIPALBANIA Billing Enterprise — v1.0.48 / r74

On a clean Ubuntu Server 24.04 amd64 machine, as root:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

Unattended installation discovers the environment and generates private credentials. Configure company/domain/public SSL through the web afterwards; first login presents license activation. Existing installations are refused. Git distributes only the protected clean setup; no operating customer/carrier data, CDRs, invoices, wallets, sessions or runtime credentials are included. Financial retention remains Protected. Existing native financial, role, routing, time-zone and UI semantics are preserved.

For a separate clean Debian12 FreeSWITCH host, as root:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install-fs.sh -o install-fs.sh
chmod +x install-fs.sh
./install-fs.sh
```

FS installation includes pinned native proxy/early-SDP corrections and full G729 encode/decode backend with upstream source/licenses retained. Native module identity remains mod_g729. No customer traffic profile is opened until validated Billing integration/deploy. Addresses, profiles and credentials come from the actual installation and panel; no test-server constants.

r74 contains the three approved 10 December corrections: dedicated maintenance capacity/log-rotation ownership without duplicate cron work; SSL activation avoids rewriting/reloading only when actual served TLS and configuration are unchanged; Live Calls opens CDR only when required and reuses unchanged table rows. Filters, UI, financial/routing engines, two PHP pools, dynamic per-FS configuration and reporting zones remain. All r73 corrections are retained. The journal-write investigation was not applied and is excluded. FS installer unchanged. Fresh-install operational wiring validates the dedicated retention owner instead of requiring the removed redundant cron.

See release notes for acceptance and limitations. Isolated fresh installations share the host kernel; physical reboot, peak-load, external SMTP/PayPal and public-CA acceptance are separate operational checks.

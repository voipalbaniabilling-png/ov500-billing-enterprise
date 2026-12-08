# VOIPALBANIA Billing Enterprise — v1.0.48 / r72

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

r72 retains all r71 functionality and the exact already-qualified FS installer. Its only application change is lazy typed-column metadata lookup in the normal and credit adapters: nonempty INSERT values avoid unnecessary metadata reads; empty values retain native defaults, NULL and error behavior. No financial formula, route, UI, role, time-zone or schema change. No global cache, TTL or test-host operational constants.

See release notes for acceptance and limitations. Isolated fresh installations share the host kernel; physical reboot, peak-load, external SMTP/PayPal and public-CA acceptance are separate operational checks.

# VOIPALBANIA Billing — v1.0.40 Enterprise

Clean installation for Ubuntu Server 24.04 amd64. Existing installations and databases are never overwritten.

## Install

Use a root terminal on a new Ubuntu Server. Internet access and a working server network are required.

Download the installer and make it executable:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh && chmod +x install.sh
```

Run:

```bash
./install.sh
```

The script downloads the pinned, signed protected package, verifies its signature and every manifest entry, installs dependencies and completes installation without questions or configuration files supplied by you. It prints the local panel HTTPS URL and newly generated administrator username/password at the end. Sign in with those credentials; the first protected entry requires license activation.

## Automatic configuration

- Discovers the server network address and configured IANA time zone. The portal initially opens by local IP; configure your domain and public SSL from the web panel afterward.
- Uses portal ports 80 and 443, with separate native API and browser PHP pools.
- Coordinates Apache, PHP, MySQL and dedicated Go worker capacity from the installation environment. Go redistributes its shared worker budget using observed work when multiple FreeSWITCH servers are configured.
- Installs native schedules, log rotation, diagnostic permissions and service startup dependencies. Financial retention stays Protected until deliberately configured and accepted.
- Keeps Ubuntu security updates enabled and automatic reboot/release upgrades disabled. Needrestart-driven Billing service restarts are deferred to planned maintenance; updated libraries may require a planned restart.
- Generates new administrator, database and application secrets locally. No working-server customer records, CDRs, invoices, balances, sessions, company identity or private credentials are included.

Credentials are also retained in `/opt/ov500/config/install-private.json`, accessible only to root. Keep this file private. Configure company details, mail, payments, reporting choices and FreeSWITCH connections through the existing web panel. There is no preset license key.

The accompanying `install-fs.sh` is a separate Debian 12 FreeSWITCH installer; it is not required to install this Ubuntu Billing portal.

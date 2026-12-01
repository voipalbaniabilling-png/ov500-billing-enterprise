# VOIPALBANIA Billing Enterprise — v1.0.43 / r63

Clean Ubuntu Server 24.04 amd64 installation. Open a root shell on the new server, download the script and grant executable permission:

```bash
curl -fL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

After `./install.sh`, installation runs unattended to completion. Do not create a configuration file or enter credentials during installation. The installer discovers the machine's hardware and local address, generates new private credentials and prints the portal URL, administrator username and password at completion. Use the local IP first, on standard web ports 80/443. Company, domain and public SSL are configured later through the portal. The first administrator login presents license activation. Existing OV500 installations are refused, never overwritten.

Git distributes only the protected package. No operating-company data, customer/carrier records, CDRs, invoices, balances, sessions or working-server credentials are included. Both local package variants use the same unattended entry point with their adjacent files. Resource planning uses the installation environment and existing dynamic maintenance controls; no source-server hardware values are copied. Security updates remain enabled and automatic reboot disabled.

This revision includes r62 Monitoring and live Engine presentation, terminal technical cleanup eligibility, cleanup lock isolation, complete resumable cleanup cycles, removal of duplicate Engine hover text, payment-form response Content-Type correction and version 1.0.43. It also initializes the previous day's empty monthly CDR structures when a fresh installation occurs on a month boundary, allowing native daily processing and verified backup to proceed. Native rating, routing, wallets, CDR/financial precision and GO–FS recovery are preserved.

Checks and limits: release notes state exact completed installation and permission tests. Isolated fresh-install tests share the host kernel; they are not external SMTP/merchant acceptance, public-CA issuance, peak-load or complete real-FS traffic acceptance. Financial retention remains protected by default. No experimental snapshot cache or MySQL/RAM policy changes are included.

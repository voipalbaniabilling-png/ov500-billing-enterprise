# VOIPALBANIA Billing — clean installation

Ubuntu Server 24.04 amd64, clean host, root shell and Internet access required. Keep all files in this folder together. Run:

```bash
./install.sh
```

No configuration input is requested during installation. The installer discovers hardware capacity and local addresses, generates new private identities and prints the portal URL, administrator username and password at completion. Open the local IP first; configure company, domain and public SSL afterwards in the portal. The first authenticated visit presents license activation. Only security updates are automatic; automatic reboot is disabled. No company/customer/carrier/CDR/invoice/balance or working-server credentials are included.

Revision r60, application 1.0.41. Both variants passed complete isolated fresh installation, first browser login, two-pool checks, schema checks, private TLS renewal, encrypted backup/isolated restore and restart acceptance. See VERIFICATION.json and SETUP-CORRECTIONS.md. Public-domain issuance and real FS traffic are outside this isolated acceptance.

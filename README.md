# VOIPALBANIA Billing Enterprise — 1.0.53 / r81

On a clean Ubuntu Server 24.04 amd64 host, as root:

```sh
curl -fsSL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

Use the newly generated credentials printed by the installer. Keep the protected archive and signature adjacent for local offline archive selection. The installer verifies the signed archive and refuses to overwrite an existing installation.

## r81 approved corrections

- Native final `GATEWAY_DOWN` with no answer, billed time or created supplier-leg identity now follows the existing native Billing closure instead of waiting indefinitely for a nonexistent carrier CDR. Source failure reporting is retained; real supplier legs and their independent clocks still require native financial evidence.
- Unchanged `pending` credit checkpoints are no longer rewritten merely for a new unused proposal token/deadline. All identity/source/clock validations remain; real checkpoint changes, active authorizations, central reservations and native final settlement remain authoritative.
- Both clean variants retain r79 central adaptive multi-FS prepaid/postpaid reservation, immutable parsed snapshot caching and Calls seconds/min:sec display/export. Native finance, currencies, time zones, roles, UI and configured web privileges are preserved.

No working-server customers, carriers, CDRs, invoices, balances, sessions, runtime credentials or personal network/SSH configuration are included. Financial retention remains Protected on fresh installation. Individual RAID/cache settings are excluded.

The original-vendor FreeSWITCH installer is unchanged and unpatched. Full G729 encode/decode is not bundled.

Both local ./install.sh installations and installed regression/permission checks are verified before publication. The public raw-main bootstrap receives its own fresh-install verification after publication. Guests share the test-host kernel; no physical reboot/power-loss, peak-traffic, external SMTP/merchant/public-CA or universal latency guarantee is implied. Prior historical 4.9-second request attribution remains a separate investigation; r81 does not claim it solved.

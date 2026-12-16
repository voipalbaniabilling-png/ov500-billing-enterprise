# VOIPALBANIA Billing Enterprise — 1.0.53 / r81

On a clean Ubuntu Server 24.04 amd64 host, as root:

```sh
curl -fsSL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

Use the newly generated credentials printed by the installer. Keep the protected archive and signature adjacent for local offline archive selection. The installer verifies the signed archive and refuses to overwrite an existing installation.

## r81 approved corrections

- Owner-authorized Deploy & Apply may proceed with active channels; native activation verification and rollback are retained. A required native profile restart can interrupt calls.
- Go distinguishes native-confirmed channel disappearance before admission from genuine engine errors. The admission remains refused without creating a financial session; wrong-profile/uncertain failures remain errors.
- Native final INVALID_GATEWAY without answer, billed clocks or supplier-leg identity closes through the existing failed-call path instead of waiting for a nonexistent carrier receipt. Real supplier legs retain independent native clock and settlement checks.
- All r80 GATEWAY_DOWN closure and unchanged pending-checkpoint write deduplication corrections are inherited, together with qualified adaptive central multi-FS reservations and Calls seconds/min:sec display/export. Native finance, currencies, time zones, roles, UI and configured web privileges are preserved.

No working-server customers, carriers, CDRs, invoices, balances, sessions, runtime credentials or personal network/SSH configuration are included. Financial retention remains Protected on fresh installation. Individual RAID/cache settings are excluded.

The original-vendor FreeSWITCH installer is unchanged and unpatched. Full G729 encode/decode is not bundled.

Both local ./install.sh installations and installed regression/permission checks are verified before publication. The public raw-main bootstrap receives its own fresh-install verification after publication. Guests share the test-host kernel; no physical reboot/power-loss, peak-traffic, external SMTP/merchant/public-CA or universal latency guarantee is implied. Prior historical 4.9-second request attribution remains a separate investigation; r81 does not claim it solved.

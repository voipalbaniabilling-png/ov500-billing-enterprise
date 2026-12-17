# VOIPALBANIA Billing Enterprise — 1.0.54 / r82

On a clean Ubuntu Server 24.04 amd64 host, as root:

```sh
curl -fsSL https://raw.githubusercontent.com/voipalbaniabilling-png/ov500-billing-enterprise/main/install.sh -o install.sh
chmod +x install.sh
./install.sh
```

Use the newly generated credentials printed by the installer. Keep the protected archive and signature adjacent for local offline archive selection. The installer verifies the signed archive and refuses to overwrite an existing installation.

## r82 approved corrections

- Native final INVALID_PROFILE and INVALID_URL join the qualified pre-carrier failure closure: final no-answer, no billed clocks, no supplier identity and matching native failure evidence are required. Real supplier legs remain protected.
- Private PHP→Go reservation quotes omit an informational actual-cost calculation that the Go consumer does not use. Input validation, protected exposure, grants, locked central funds, native final settlement and legacy callers retain their established behavior.
- All previously qualified r81/r80 corrections and adaptive central multi-FS prepaid/postpaid reservations are inherited, together with Calls seconds/min:sec display and exports. Native customer/carrier finance, currencies, time zones, roles, UI and web privileges are preserved.

No working-server customers, carriers, CDRs, invoices, balances, sessions, runtime credentials or personal network/SSH configuration are included. Financial retention remains Protected on fresh installation. Individual RAID/cache settings are excluded.

The original-vendor FreeSWITCH installer is unchanged and unpatched. Full G729 encode/decode is not bundled.

Both local ./install.sh installations and installed regression/permission checks are verified before publication. The public raw-main bootstrap receives its own fresh-install verification after publication. Guests share the test-host kernel; no physical reboot/power-loss, peak-traffic, external SMTP/merchant/public-CA or universal latency guarantee is implied. Prior historical 4.9-second request attribution remains a separate investigation; r82 does not claim it solved.

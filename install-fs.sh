#!/usr/bin/env bash
# FreeSWITCH 1.11.4 / Sofia-SIP 1.13.19; pinned official sources.
# OV500 FreeSWITCH bootstrap for a NEW Debian 12 host. No Billing credentials embedded.
set -Eeuo pipefail
umask 027
FS_COMMIT=795228ad43ecc8ebd679d15fc189e66de94c252a
SOFIA_COMMIT=6dce59d35535e6dd3945c7b0f76dbf1ba884202d
SPAN_COMMIT=8f1e1646bdec99eac5fd2cd92c35563f736b9b89
PREFIX=/usr/local/freeswitch
STATE=/var/lib/ov500-fs-install
MODE=${1:---install}
usage(){ echo 'Usage: sudo bash install-fs.sh [--check|--install|--verify|--security-check|--security-prepare]'; }
[[ $MODE == --help ]] && { usage; exit 0; }
[[ $MODE == --check || $MODE == --install || $MODE == --verify || $MODE == --security-check || $MODE == --security-prepare ]] || { usage; exit 2; }
[[ $EUID == 0 ]] || { echo 'Root/sudo required'; exit 1; }
source /etc/os-release
[[ $ID == debian && $VERSION_ID == 12 ]] || { echo 'This tested installer requires Debian 12'; exit 1; }
# Security policy stays in Billing. This only prepares native SSH/nft prerequisites.
security_check(){
 command -v python3 >/dev/null || { echo 'Security prerequisite missing: python3'; return 1; }
 command -v nft >/dev/null || { echo 'Security prerequisite missing: nftables'; return 1; }
 command -v sshd >/dev/null || { echo 'Security prerequisite missing: openssh-server'; return 1; }
 python3 - <<'SECURITY_PY'
import json,subprocess,os
subprocess.run(['nft','-j','list','ruleset'],check=True,stdout=subprocess.DEVNULL)
print(json.dumps({'security_prerequisites_ready':True,'management':'Existing Billing Security over pinned SSH','agent_installed':False,'firewall_policy_created_by_installer':False,'policies_from_panel':True,'requires_root_or_existing_passwordless_sudo':True,'reboot_recovery':'Billing periodic SSH synchronization after network/SSH availability'}))
SECURITY_PY
}
security_prepare(){
 local missing=0
 for executable in python3 nft sshd; do command -v "$executable" >/dev/null || missing=1; done
 if (( missing )); then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y --no-install-recommends python3 nftables openssh-server sudo
 fi
 security_check
}
if [[ $MODE == --security-check ]]; then security_check; exit; fi
if [[ $MODE == --security-prepare ]]; then security_prepare; exit; fi
# Tested native proxy packet / SDP ordering correction, revision v4-20261208.
# Software correction only: operational profile/directory XML remains managed by Billing.
apply_media_source_patch(){
 python3 - "$STATE/source/freeswitch" <<'OV500_MEDIA_SOURCE'
from pathlib import Path
import hashlib,sys
root=Path(sys.argv[1]);edits={'src/switch_core_media.c': {'before': '00996f2ffee829bb1d0c04d3bd303eb6a01ef38d3d290c7c409f2f49dab9f10b', 'after': '9de37e580f0e29f3e45e06b10aa1973305e6714e4c20883b8fb8ee5427bf969e', 'changes': [['\tif (type == SWITCH_MEDIA_TYPE_AUDIO) {\n\t\tswitch_media_flow_t audio_flow = switch_core_session_media_flow(session, SWITCH_MEDIA_TYPE_AUDIO);\n\n\t\tif (audio_flow != SWITCH_MEDIA_FLOW_SENDRECV && audio_flow != SWITCH_MEDIA_FLOW_SENDONLY) {\n\t\t\treturn SWITCH_STATUS_SUCCESS;\n\t\t}\n\t}\n', '\tif (type == SWITCH_MEDIA_TYPE_AUDIO) {\n\t\tswitch_media_flow_t audio_flow = switch_core_session_media_flow(session, SWITCH_MEDIA_TYPE_AUDIO);\n\n\t\tif (audio_flow != SWITCH_MEDIA_FLOW_SENDRECV && audio_flow != SWITCH_MEDIA_FLOW_SENDONLY &&\n            !(audio_flow == SWITCH_MEDIA_FLOW_DISABLED &&\n              switch_channel_test_flag(session->channel, CF_PROXY_MEDIA) &&\n              switch_test_flag(frame, SFF_PROXY_PACKET))) {\n\t\t\treturn SWITCH_STATUS_SUCCESS;\n\t\t}\n\t}\n']]}, 'src/mod/endpoints/mod_sofia/sofia.c': {'before': '963f54597708152b0f0efc55a7ba27f80ec8ee686c42aafb10a2e0b5e6ec495d', 'after': 'ed3f922b2d01da91dd5693079cbe85ca0402368bf2136653fdac5f16e826ed51', 'changes': [['\t\t\t} else {\n\t\t\t\tswitch_log_printf(SWITCH_CHANNEL_SESSION_LOG(session), SWITCH_LOG_DEBUG, "Remote SDP:\\n%s\\n", r_sdp);\n\t\t\t\ttech_pvt->mparams.remote_sdp_str = switch_core_session_strdup(session, r_sdp);\n\t\t\t\tif (switch_channel_direction(channel) == SWITCH_CALL_DIRECTION_OUTBOUND && status < 200) {\n\t\t\t\t\tswitch_channel_mark_pre_answered(channel);\n\t\t\t\t}\n                //if ((sofia_test_flag(tech_pvt, TFLAG_LATE_NEGOTIATION) || switch_channel_direction(channel) == SWITCH_CALL_DIRECTION_OUTBOUND)) {\n\t\t\t\t//\tswitch_core_media_set_sdp_codec_string(session, r_sdp, status < 200 ? SDP_OFFER : SDP_ANSWER);\n\t\t\t\t//}\n', '\t\t\t} else {\n\t\t\t\tswitch_log_printf(SWITCH_CHANNEL_SESSION_LOG(session), SWITCH_LOG_DEBUG, "Remote SDP:\\n%s\\n", r_sdp);\n\t\t\t\ttech_pvt->mparams.remote_sdp_str = switch_core_session_strdup(session, r_sdp);\n                //if ((sofia_test_flag(tech_pvt, TFLAG_LATE_NEGOTIATION) || switch_channel_direction(channel) == SWITCH_CALL_DIRECTION_OUTBOUND)) {\n\t\t\t\t//\tswitch_core_media_set_sdp_codec_string(session, r_sdp, status < 200 ? SDP_OFFER : SDP_ANSWER);\n\t\t\t\t//}\n'], ['\t\t\t\tswitch_core_media_set_sdp_codec_string(session, r_sdp, SDP_OFFER);\n\t\t\t\tsofia_glue_pass_sdp(tech_pvt, (char *) r_sdp);\n\t\t\t\tsofia_set_flag(tech_pvt, TFLAG_NEW_SDP);\n\n\t\t\t}\n\t\t}\n', '\t\t\t\tswitch_core_media_set_sdp_codec_string(session, r_sdp, SDP_OFFER);\n\t\t\t\tsofia_glue_pass_sdp(tech_pvt, (char *) r_sdp);\n\t\t\t\tsofia_set_flag(tech_pvt, TFLAG_NEW_SDP);\n\t\t\t\tif (switch_channel_direction(channel) == SWITCH_CALL_DIRECTION_OUTBOUND && status < 200) {\n\t\t\t\t\tswitch_channel_mark_pre_answered(channel);\n\t\t\t\t}\n\n\t\t\t}\n\t\t}\n']]}}
for rel,d in edits.items():
 p=root/rel;data=p.read_text();h=hashlib.sha256(data.encode()).hexdigest()
 if h==d['after']:continue
 if h!=d['before']:raise SystemExit('Unsupported FreeSWITCH source for media correction: '+rel)
 for old,new in d['changes']:
  if data.count(old)!=1:raise SystemExit('Media patch context mismatch: '+rel)
  data=data.replace(old,new,1)
 if hashlib.sha256(data.encode()).hexdigest()!=d['after']:raise SystemExit('Media patch hash mismatch')
 p.write_text(data)
OV500_MEDIA_SOURCE
}
record_media_patch(){
 python3 - "$PREFIX" "$STATE" <<'OV500_MEDIA_RECEIPT'
from pathlib import Path
import hashlib,json,sys
prefix,state=map(Path,sys.argv[1:]);files=['lib/libfreeswitch.so.1.0.0','lib/freeswitch/mod/mod_sofia.so']
receipt={'revision':'proxy-sdp-v4-20261208','source_commit':'795228ad43ecc8ebd679d15fc189e66de94c252a','files':{rel:hashlib.sha256((prefix/rel).read_bytes()).hexdigest()for rel in files}}
(state/'media-patch.json').write_text(json.dumps(receipt,indent=2)+'\n')
OV500_MEDIA_RECEIPT
}
verify_media_patch(){
 python3 - "$PREFIX" "$STATE" <<'OV500_MEDIA_VERIFY'
from pathlib import Path
import hashlib,json,sys
prefix,state=map(Path,sys.argv[1:]);p=state/'media-patch.json'
if not p.is_file():raise SystemExit('Native media correction not installed; existing installation needs the qualified media upgrade, not a fresh configuration reset')
d=json.loads(p.read_text())
if d.get('revision')!='proxy-sdp-v4-20261208':raise SystemExit('Native media correction revision mismatch')
for rel,h in d['files'].items():
 if hashlib.sha256((prefix/rel).read_bytes()).hexdigest()!=h:raise SystemExit('Native media correction binary mismatch: '+rel)
print('Native proxy/SDP correction verified')
OV500_MEDIA_VERIFY
}
# Full G.729 Annex A backend, preserving the mod_g729 identity used by native Deploy.
build_full_g729_backend(){
 local g729_work="$STATE/source/g729-backend"
 mkdir -p "$g729_work"
 fetch BelledonneCommunications/bcg729 faaa895862165acde6df8add722ba4f85a25007d "$g729_work/bcg729"
 fetch xadhoom/mod_bcg729 4203247dee4719545005ec7ab9ea536fc83df1d8 "$g729_work/module-upstream"
 python3 - "$g729_work" <<'OV500_G729_SOURCE'
from pathlib import Path
import base64,hashlib,sys
p=Path(sys.argv[1])/'mod_g729_bcg729.c';data=base64.b64decode('LyogCiAqIFZlcnNpb246IE1QTCAxLjEKICoKICogVGhlIGNvbnRlbnRzIG9mIHRoaXMgZmlsZSBhcmUgc3ViamVjdCB0byB0aGUgTW96aWxsYSBQdWJsaWMgTGljZW5zZSBWZXJzaW9uCiAqIDEuMSAodGhlICJMaWNlbnNlIik7IHlvdSBtYXkgbm90IHVzZSB0aGlzIGZpbGUgZXhjZXB0IGluIGNvbXBsaWFuY2Ugd2l0aAogKiB0aGUgTGljZW5zZS4gWW91IG1heSBvYnRhaW4gYSBjb3B5IG9mIHRoZSBMaWNlbnNlIGF0CiAqIGh0dHA6Ly93d3cubW96aWxsYS5vcmcvTVBMLwogKgogKiBTb2Z0d2FyZSBkaXN0cmlidXRlZCB1bmRlciB0aGUgTGljZW5zZSBpcyBkaXN0cmlidXRlZCBvbiBhbiAiQVMgSVMiIGJhc2lzLAogKiBXSVRIT1VUIFdBUlJBTlRZIE9GIEFOWSBLSU5ELCBlaXRoZXIgZXhwcmVzcyBvciBpbXBsaWVkLiBTZWUgdGhlIExpY2Vuc2UKICogZm9yIHRoZSBzcGVjaWZpYyBsYW5ndWFnZSBnb3Zlcm5pbmcgcmlnaHRzIGFuZCBsaW1pdGF0aW9ucyB1bmRlciB0aGUKICogTGljZW5zZS4KICoKICogVGhlIE9yaWdpbmFsIENvZGUgaXMgRnJlZVNXSVRDSCBNb2R1bGFyIE1lZGlhIFN3aXRjaGluZyBTb2Z0d2FyZSBMaWJyYXJ5IC8gU29mdC1Td2l0Y2ggQXBwbGljYXRpb24KICoKICogUG9ydGlvbnMgY3JlYXRlZCBieSB0aGUgSW5pdGlhbCBEZXZlbG9wZXIgYXJlIENvcHlyaWdodCAoQykKICogdGhlIEluaXRpYWwgRGV2ZWxvcGVyLiBBbGwgUmlnaHRzIFJlc2VydmVkLgogKgogKiBDb250cmlidXRvcihzKToKICogCiAqIDxta3JpdnVzaGluQHlhbmRleC5ydT4gZm9yIGZzZzcyOSAoIHdoaWNoIHVzZWQgSVBQIG1lZGlhIGxpYnJhcmllcyApCiAqIE1hdHRlbyBCcmFuY2FsZW9uaSA8bWJyYW5jYWxlb25pQGdtYWlsLmNvbT4KICoKICogVGhlIGJjZzcyOSBjb2RlYyBpdHNlbGYgaXMgbm90IGRpc3RyaWJ1dGVkIHdpdGggdGhpcyBtb2R1bGUuCiAqCiAqIG1vZF9iY2c3MjkuYyAtLSBHLjcyOSBDb2RlYyBNb2R1bGUKICoKICovCgojaW5jbHVkZSAic3dpdGNoLmgiCiNpbmNsdWRlICJiY2c3MjkvZW5jb2Rlci5oIgojaW5jbHVkZSAiYmNnNzI5L2RlY29kZXIuaCIKClNXSVRDSF9NT0RVTEVfTE9BRF9GVU5DVElPTihtb2RfYmNnNzI5X2xvYWQpOwpTV0lUQ0hfTU9EVUxFX0RFRklOSVRJT04obW9kX2c3MjksIG1vZF9iY2c3MjlfbG9hZCwgTlVMTCwgTlVMTCk7CgovKiBPVjUwMCBjb21wYXRpYmlsaXR5IGJ1aWxkOiBwcmVzZXJ2ZSBuYXRpdmUgbW9kX2c3MjkgaWRlbnRpdHkgdXNlZCBieSBEZXBsb3kuCiAqIGJjZzcyOSAxLjEuMSBiYWNrZW5kOyBwcmVmbGlnaHQgb3V0cHV0IGNhcGFjaXRpZXMsIGNvcnJlY3QgUExDIGxlbmd0aCwKICogYW5kIGRlc3Ryb3kgb25seSBhbGxvY2F0ZWQgY2hhbm5lbCBjb250ZXh0cy4gUHJvdG9jb2wgc2l6ZXMgYXJlIEcuNzI5IDEwIG1zLiAqLwpzdHJ1Y3QgYmNnNzI5X2NvbnRleHQgewoJYmNnNzI5RGVjb2RlckNoYW5uZWxDb250ZXh0U3RydWN0ICpkZWNvZGVyX29iamVjdDsKCWJjZzcyOUVuY29kZXJDaGFubmVsQ29udGV4dFN0cnVjdCAqZW5jb2Rlcl9vYmplY3Q7Cn07CgpzdGF0aWMgc3dpdGNoX3N0YXR1c190IHN3aXRjaF9iY2c3MjlfaW5pdChzd2l0Y2hfY29kZWNfdCAqY29kZWMsIHN3aXRjaF9jb2RlY19mbGFnX3QgZmxhZ3MsIGNvbnN0IHN3aXRjaF9jb2RlY19zZXR0aW5nc190ICpjb2RlY19zZXR0aW5ncykKewogICAgc3RydWN0IGJjZzcyOV9jb250ZXh0ICpjb250ZXh0OwogICAgKHZvaWQpY29kZWNfc2V0dGluZ3M7CiAgICBpZiAoIShmbGFncyAmIChTV0lUQ0hfQ09ERUNfRkxBR19FTkNPREUgfCBTV0lUQ0hfQ09ERUNfRkxBR19ERUNPREUpKSkgcmV0dXJuIFNXSVRDSF9TVEFUVVNfRkFMU0U7CiAgICBjb250ZXh0ID0gc3dpdGNoX2NvcmVfYWxsb2MoY29kZWMtPm1lbW9yeV9wb29sLCBzaXplb2YoKmNvbnRleHQpKTsKICAgIGlmICghY29udGV4dCkgcmV0dXJuIFNXSVRDSF9TVEFUVVNfRkFMU0U7CiAgICBtZW1zZXQoY29udGV4dCwgMCwgc2l6ZW9mKCpjb250ZXh0KSk7CiAgICBpZiAoZmxhZ3MgJiBTV0lUQ0hfQ09ERUNfRkxBR19FTkNPREUpIGNvbnRleHQtPmVuY29kZXJfb2JqZWN0ID0gaW5pdEJjZzcyOUVuY29kZXJDaGFubmVsKDApOwogICAgaWYgKGZsYWdzICYgU1dJVENIX0NPREVDX0ZMQUdfREVDT0RFKSBjb250ZXh0LT5kZWNvZGVyX29iamVjdCA9IGluaXRCY2c3MjlEZWNvZGVyQ2hhbm5lbCgpOwogICAgaWYgKCgoZmxhZ3MgJiBTV0lUQ0hfQ09ERUNfRkxBR19FTkNPREUpICYmICFjb250ZXh0LT5lbmNvZGVyX29iamVjdCkgfHwKICAgICAgICAoKGZsYWdzICYgU1dJVENIX0NPREVDX0ZMQUdfREVDT0RFKSAmJiAhY29udGV4dC0+ZGVjb2Rlcl9vYmplY3QpKSB7CiAgICAgICAgaWYgKGNvbnRleHQtPmVuY29kZXJfb2JqZWN0KSBjbG9zZUJjZzcyOUVuY29kZXJDaGFubmVsKGNvbnRleHQtPmVuY29kZXJfb2JqZWN0KTsKICAgICAgICBpZiAoY29udGV4dC0+ZGVjb2Rlcl9vYmplY3QpIGNsb3NlQmNnNzI5RGVjb2RlckNoYW5uZWwoY29udGV4dC0+ZGVjb2Rlcl9vYmplY3QpOwogICAgICAgIHJldHVybiBTV0lUQ0hfU1RBVFVTX0ZBTFNFOwogICAgfQogICAgY29kZWMtPmZtdHBfb3V0ID0gc3dpdGNoX2NvcmVfc3RyZHVwKGNvZGVjLT5tZW1vcnlfcG9vbCwgImFubmV4Yj1ubyIpOwogICAgY29kZWMtPnByaXZhdGVfaW5mbyA9IGNvbnRleHQ7CiAgICByZXR1cm4gU1dJVENIX1NUQVRVU19TVUNDRVNTOwp9CgpzdGF0aWMgc3dpdGNoX3N0YXR1c190IHN3aXRjaF9iY2c3MjlfZGVzdHJveShzd2l0Y2hfY29kZWNfdCAqY29kZWMpCnsKICAgIHN0cnVjdCBiY2c3MjlfY29udGV4dCAqY29udGV4dCA9IGNvZGVjLT5wcml2YXRlX2luZm87CiAgICBpZiAoY29udGV4dCkgewogICAgICAgIGlmIChjb250ZXh0LT5lbmNvZGVyX29iamVjdCkgY2xvc2VCY2c3MjlFbmNvZGVyQ2hhbm5lbChjb250ZXh0LT5lbmNvZGVyX29iamVjdCk7CiAgICAgICAgaWYgKGNvbnRleHQtPmRlY29kZXJfb2JqZWN0KSBjbG9zZUJjZzcyOURlY29kZXJDaGFubmVsKGNvbnRleHQtPmRlY29kZXJfb2JqZWN0KTsKICAgIH0KICAgIGNvZGVjLT5wcml2YXRlX2luZm8gPSBOVUxMOwogICAgcmV0dXJuIFNXSVRDSF9TVEFUVVNfU1VDQ0VTUzsKfQoKc3RhdGljIHN3aXRjaF9zdGF0dXNfdCBzd2l0Y2hfYmNnNzI5X2VuY29kZShzd2l0Y2hfY29kZWNfdCAqY29kZWMsIHN3aXRjaF9jb2RlY190ICpvdGhlcl9jb2RlYywKICAgIHZvaWQgKmRlY29kZWRfZGF0YSwgdWludDMyX3QgZGVjb2RlZF9kYXRhX2xlbiwgdWludDMyX3QgZGVjb2RlZF9yYXRlLAogICAgdm9pZCAqZW5jb2RlZF9kYXRhLCB1aW50MzJfdCAqZW5jb2RlZF9kYXRhX2xlbiwgdWludDMyX3QgKmVuY29kZWRfcmF0ZSwgdW5zaWduZWQgaW50ICpmbGFnKQp7CiAgICBzdHJ1Y3QgYmNnNzI5X2NvbnRleHQgKmNvbnRleHQgPSBjb2RlYy0+cHJpdmF0ZV9pbmZvOwogICAgdWludDMyX3QgaSwgZnJhbWVzOwogICAgaW50MTZfdCAqaW5wdXQgPSBkZWNvZGVkX2RhdGE7CiAgICB1aW50OF90ICpvdXRwdXQgPSBlbmNvZGVkX2RhdGE7CiAgICAodm9pZClvdGhlcl9jb2RlYzsgKHZvaWQpZmxhZzsKICAgIGlmICghY29udGV4dCB8fCAhY29udGV4dC0+ZW5jb2Rlcl9vYmplY3QgfHwgIWlucHV0IHx8ICFvdXRwdXQgfHwgIWVuY29kZWRfZGF0YV9sZW4gfHwKICAgICAgICAhZGVjb2RlZF9kYXRhX2xlbiB8fCBkZWNvZGVkX3JhdGUgIT0gODAwMCB8fCBkZWNvZGVkX2RhdGFfbGVuICUgMTYwKSByZXR1cm4gU1dJVENIX1NUQVRVU19GQUxTRTsKICAgIGZyYW1lcyA9IGRlY29kZWRfZGF0YV9sZW4gLyAxNjA7CiAgICBpZiAoKmVuY29kZWRfZGF0YV9sZW4gPCBmcmFtZXMgKiAxMCkgcmV0dXJuIFNXSVRDSF9TVEFUVVNfRkFMU0U7CiAgICBmb3IgKGkgPSAwOyBpIDwgZnJhbWVzOyArK2kpIHsKICAgICAgICB1aW50OF90IHNpemUgPSAwOwogICAgICAgIGJjZzcyOUVuY29kZXIoY29udGV4dC0+ZW5jb2Rlcl9vYmplY3QsIGlucHV0ICsgaSAqIDgwLCBvdXRwdXQgKyBpICogMTAsICZzaXplKTsKICAgICAgICBpZiAoc2l6ZSAhPSAxMCkgcmV0dXJuIFNXSVRDSF9TVEFUVVNfRkFMU0U7CiAgICB9CiAgICAqZW5jb2RlZF9kYXRhX2xlbiA9IGZyYW1lcyAqIDEwOwogICAgaWYgKGVuY29kZWRfcmF0ZSkgKmVuY29kZWRfcmF0ZSA9IDgwMDA7CiAgICByZXR1cm4gU1dJVENIX1NUQVRVU19TVUNDRVNTOwp9CgpzdGF0aWMgc3dpdGNoX3N0YXR1c190IHN3aXRjaF9iY2c3MjlfZGVjb2RlKHN3aXRjaF9jb2RlY190ICpjb2RlYywgc3dpdGNoX2NvZGVjX3QgKm90aGVyX2NvZGVjLAogICAgdm9pZCAqZW5jb2RlZF9kYXRhLCB1aW50MzJfdCBlbmNvZGVkX2RhdGFfbGVuLCB1aW50MzJfdCBlbmNvZGVkX3JhdGUsCiAgICB2b2lkICpkZWNvZGVkX2RhdGEsIHVpbnQzMl90ICpkZWNvZGVkX2RhdGFfbGVuLCB1aW50MzJfdCAqZGVjb2RlZF9yYXRlLCB1bnNpZ25lZCBpbnQgKmZsYWcpCnsKICAgIHN0cnVjdCBiY2c3MjlfY29udGV4dCAqY29udGV4dCA9IGNvZGVjLT5wcml2YXRlX2luZm87CiAgICB1aW50MzJfdCB2b2ljZXMsIHNpZCwgZnJhbWVzLCBpOwogICAgdWludDhfdCAqaW5wdXQgPSBlbmNvZGVkX2RhdGE7CiAgICBpbnQxNl90ICpvdXRwdXQgPSBkZWNvZGVkX2RhdGE7CiAgICAodm9pZClvdGhlcl9jb2RlYzsgKHZvaWQpZmxhZzsKICAgIGlmICghY29udGV4dCB8fCAhY29udGV4dC0+ZGVjb2Rlcl9vYmplY3QgfHwgIW91dHB1dCB8fCAhZGVjb2RlZF9kYXRhX2xlbiB8fCBlbmNvZGVkX3JhdGUgIT0gODAwMCkKICAgICAgICByZXR1cm4gU1dJVENIX1NUQVRVU19GQUxTRTsKICAgIGlmICghZW5jb2RlZF9kYXRhX2xlbikgewogICAgICAgIGlmICgqZGVjb2RlZF9kYXRhX2xlbiA8IDE2MCkgcmV0dXJuIFNXSVRDSF9TVEFUVVNfRkFMU0U7CiAgICAgICAgYmNnNzI5RGVjb2Rlcihjb250ZXh0LT5kZWNvZGVyX29iamVjdCwgTlVMTCwgMCwgMSwgMCwgMCwgb3V0cHV0KTsKICAgICAgICAqZGVjb2RlZF9kYXRhX2xlbiA9IDE2MDsKICAgIH0gZWxzZSB7CiAgICAgICAgdm9pY2VzID0gZW5jb2RlZF9kYXRhX2xlbiAvIDEwOwogICAgICAgIHNpZCA9IGVuY29kZWRfZGF0YV9sZW4gJSAxMDsKICAgICAgICBpZiAoIWlucHV0IHx8IChzaWQgIT0gMCAmJiBzaWQgIT0gMikpIHJldHVybiBTV0lUQ0hfU1RBVFVTX0ZBTFNFOwogICAgICAgIGZyYW1lcyA9IHZvaWNlcyArIChzaWQgPT0gMik7CiAgICAgICAgaWYgKCFmcmFtZXMgfHwgZnJhbWVzID4gKmRlY29kZWRfZGF0YV9sZW4gLyAxNjApIHJldHVybiBTV0lUQ0hfU1RBVFVTX0ZBTFNFOwogICAgICAgIGZvciAoaSA9IDA7IGkgPCB2b2ljZXM7ICsraSkKICAgICAgICAgICAgYmNnNzI5RGVjb2Rlcihjb250ZXh0LT5kZWNvZGVyX29iamVjdCwgaW5wdXQgKyBpICogMTAsIDEwLCAwLCAwLCAwLCBvdXRwdXQgKyBpICogODApOwogICAgICAgIGlmIChzaWQpIGJjZzcyOURlY29kZXIoY29udGV4dC0+ZGVjb2Rlcl9vYmplY3QsIGlucHV0ICsgdm9pY2VzICogMTAsIDIsIDAsIDEsIDAsIG91dHB1dCArIHZvaWNlcyAqIDgwKTsKICAgICAgICAqZGVjb2RlZF9kYXRhX2xlbiA9IGZyYW1lcyAqIDE2MDsKICAgIH0KICAgIGlmIChkZWNvZGVkX3JhdGUpICpkZWNvZGVkX3JhdGUgPSA4MDAwOwogICAgcmV0dXJuIFNXSVRDSF9TVEFUVVNfU1VDQ0VTUzsKfQoKU1dJVENIX01PRFVMRV9MT0FEX0ZVTkNUSU9OKG1vZF9iY2c3MjlfbG9hZCkKewoJc3dpdGNoX2NvZGVjX2ludGVyZmFjZV90ICpjb2RlY19pbnRlcmZhY2U7CglpbnQgbXBmID0gMTAwMDAsIHNwZiA9IDgwLCBicGYgPSAxNjAsIGVicGYgPSAxMCwgY291bnQ7CgoJLyogY29ubmVjdCBteSBpbnRlcm5hbCBzdHJ1Y3R1cmUgdG8gdGhlIGJsYW5rIHBvaW50ZXIgcGFzc2VkIHRvIG1lICovCgkqbW9kdWxlX2ludGVyZmFjZSA9IHN3aXRjaF9sb2FkYWJsZV9tb2R1bGVfY3JlYXRlX21vZHVsZV9pbnRlcmZhY2UocG9vbCwgbW9kbmFtZSk7CgoJU1dJVENIX0FERF9DT0RFQyhjb2RlY19pbnRlcmZhY2UsICJHLjcyOSIpOwoJZm9yIChjb3VudCA9IDEyOyBjb3VudCA+IDA7IGNvdW50LS0pIHsKCSAgICBzd2l0Y2hfY29yZV9jb2RlY19hZGRfaW1wbGVtZW50YXRpb24ocG9vbCwgY29kZWNfaW50ZXJmYWNlLCBTV0lUQ0hfQ09ERUNfVFlQRV9BVURJTywgCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIDE4LCAvKiB0aGUgSUFOQSBjb2RlIG51bWJlciAqLwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAiRzcyOSIsIC8qIHRoZSBJQU5BIGNvZGUgbmFtZSAqLwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAiYW5uZXhiPW5vIiwgLyogZGVmYXVsdCBmbXRwIHRvIHNlbmQgKGNhbiBiZSBvdmVycmlkZGVuIGJ5IHRoZSBpbml0IGZ1bmN0aW9uKSAqLwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA4MDAwLCAvKiBzYW1wbGVzIHRyYW5zZmVycmVkIHBlciBzZWNvbmQgKi8KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgODAwMCwgLyogYWN0dWFsIHNhbXBsZXMgdHJhbnNmZXJyZWQgcGVyIHNlY29uZCAqLwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA4MDAwLCAvKiBiaXRzIHRyYW5zZmVycmVkIHBlciBzZWNvbmQgKi8KCQkJCQkJCQkJCQkgICAgbXBmICogY291bnQsIC8qIG51bWJlciBvZiBtaWNyb3NlY29uZHMgcGVyIGZyYW1lICovCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHNwZiAqIGNvdW50LCAvKiBudW1iZXIgb2Ygc2FtcGxlcyBwZXIgZnJhbWUgKi8KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgYnBmICogY291bnQsIC8qIG51bWJlciBvZiBieXRlcyBwZXIgZnJhbWUgZGVjb21wcmVzc2VkICovCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIGVicGYgKiBjb3VudCwgLyogbnVtYmVyIG9mIGJ5dGVzIHBlciBmcmFtZSBjb21wcmVzc2VkICovCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIDEsIC8qIG51bWJlciBvZiBjaGFubmVscyByZXByZXNlbnRlZCAqLwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBjb3VudCAqIDEwLCAvKiBudW1iZXIgb2YgZnJhbWVzIHBlciBuZXR3b3JrIHBhY2tldCAqLwoJCQkJCQkJCQkJCSAgICBzd2l0Y2hfYmNnNzI5X2luaXQsIC8qIGZ1bmN0aW9uIHRvIGluaXRpYWxpemUgYSBjb2RlYyBoYW5kbGUgdXNpbmcgdGhpcyBpbXBsZW1lbnRhdGlvbiAqLwogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICBzd2l0Y2hfYmNnNzI5X2VuY29kZSwgLyogZnVuY3Rpb24gdG8gZW5jb2RlIHJhdyBkYXRhIGludG8gZW5jb2RlZCBkYXRhICovCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIHN3aXRjaF9iY2c3MjlfZGVjb2RlLCAvKiBmdW5jdGlvbiB0byBkZWNvZGUgZW5jb2RlZCBkYXRhIGludG8gcmF3IGRhdGEgKi8KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgc3dpdGNoX2JjZzcyOV9kZXN0cm95KTsgLyogZGVpbml0YWxpemUgYSBjb2RlYyBoYW5kbGUgdXNpbmcgdGhpcyBpbXBsZW1lbnRhdGlvbiAqLwoJfQoJLyogaW5kaWNhdGUgdGhhdCB0aGUgbW9kdWxlIHNob3VsZCBjb250aW51ZSB0byBiZSBsb2FkZWQgKi8KCXJldHVybiBTV0lUQ0hfU1RBVFVTX1NVQ0NFU1M7Cn0KCi8qIEZvciBFbWFjczoKICogTG9jYWwgVmFyaWFibGVzOgogKiBtb2RlOmMKICogaW5kZW50LXRhYnMtbW9kZTp0CiAqIHRhYi13aWR0aDo0CiAqIGMtYmFzaWMtb2Zmc2V0OjQKICogRW5kOgogKiBGb3IgVklNOgogKiB2aW06c2V0IHNvZnR0YWJzdG9wPTQgc2hpZnR3aWR0aD00IHRhYnN0b3A9NDoKICovCg==')
if hashlib.sha256(data).hexdigest()!='2f15ef863fdb4dd46725c9b7e4c842d41e3461978336137a84b6b48411c31011':raise SystemExit('G729 adapter source hash mismatch')
p.write_bytes(data)
OV500_G729_SOURCE
 cmake -S "$g729_work/bcg729" -B "$g729_work/build" -DENABLE_SHARED=NO -DENABLE_STATIC=YES -DCMAKE_POSITION_INDEPENDENT_CODE=YES -DCMAKE_BUILD_TYPE=Release
 cmake --build "$g729_work/build" --parallel "${JOBS:-$(nproc)}"
 cc -O2 -fPIC -Wall -Wextra -Werror=implicit-function-declaration -std=gnu99 -I"$PREFIX/include/freeswitch" -I"$g729_work/bcg729/include" -shared -o "$g729_work/mod_g729.so" "$g729_work/mod_g729_bcg729.c" "$g729_work/build/src/libbcg729.a" -lm
 install -m 0755 "$g729_work/mod_g729.so" "$PREFIX/lib/freeswitch/mod/mod_g729.so"
 install -d -m 0755 "$PREFIX/share/licenses/ov500-g729"
 install -m 0644 "$g729_work/bcg729/LICENSE.txt" "$PREFIX/share/licenses/ov500-g729/BCG729-LICENSE.txt"
 install -m 0644 "$g729_work/module-upstream/LICENSE" "$PREFIX/share/licenses/ov500-g729/MODULE-LICENSE"
 python3 - "$PREFIX" "$STATE" <<'OV500_G729_RECEIPT'
from pathlib import Path
import hashlib,json,sys
prefix,state=map(Path,sys.argv[1:]);p=prefix/'lib/freeswitch/mod/mod_g729.so';d={'backend':'bcg729','version':'1.1.1','bcg729_commit':'faaa895862165acde6df8add722ba4f85a25007d','module_upstream_commit':'4203247dee4719545005ec7ab9ea536fc83df1d8','adapter_sha256':'2f15ef863fdb4dd46725c9b7e4c842d41e3461978336137a84b6b48411c31011','module_sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'native_identity':'mod_g729'};(state/'g729-backend.json').write_text(json.dumps(d,indent=2)+'\n')
OV500_G729_RECEIPT
}
verify_full_g729_backend(){
 python3 - "$PREFIX" "$STATE" <<'OV500_G729_VERIFY'
from pathlib import Path
import hashlib,json,sys
prefix,state=map(Path,sys.argv[1:]);p=state/'g729-backend.json'
if not p.is_file():raise SystemExit('Full G729 backend has not been installed; existing servers require the qualified module upgrade')
d=json.loads(p.read_text());module=prefix/'lib/freeswitch/mod/mod_g729.so'
if d.get('backend')!='bcg729' or d.get('adapter_sha256')!='2f15ef863fdb4dd46725c9b7e4c842d41e3461978336137a84b6b48411c31011' or hashlib.sha256(module.read_bytes()).hexdigest()!=d.get('module_sha256'):raise SystemExit('G729 backend verification failed')
print('Full G729 encoder/decoder module hash verified')
OV500_G729_VERIFY
}
verify(){
 verify_media_patch
 verify_full_g729_backend
 python3 - <<'PY'
import socket,xml.etree.ElementTree as E,json
from pathlib import Path
c=E.parse('/etc/freeswitch/autoload_configs/event_socket.conf.xml');secret=next(p.get('value') for p in c.iter('param') if p.get('name')=='password')
host=next(p.get('value') for p in c.iter('param') if p.get('name')=='listen-ip');port=int(next(p.get('value') for p in c.iter('param') if p.get('name')=='listen-port'));host='127.0.0.1' if host=='0.0.0.0' else host
s=socket.create_connection((host,port),5);s.settimeout(5);buf=b''
def frame():
 global buf
 while b'\n\n' not in buf:buf+=s.recv(65536)
 h,buf=buf.split(b'\n\n',1);headers=dict(x.split(': ',1) for x in h.decode().splitlines() if ': ' in x);n=int(headers.get('Content-Length','0'))
 while len(buf)<n:buf+=s.recv(65536)
 body,buf=buf[:n],buf[n:];return headers,body.decode(errors='replace')
h,_=frame();assert h.get('Content-Type')=='auth/request';s.sendall(('auth '+secret+'\n\n').encode());h,_=frame();assert h.get('Reply-Text','').startswith('+OK')
result={}
for cmd in ['version','status','show channels count','sofia status','module_exists mod_sofia','module_exists mod_dialplan_xml','module_exists mod_xml_curl','module_exists mod_xml_cdr','module_exists mod_event_socket','module_exists mod_dptools','module_exists mod_g729']:
 s.sendall(('api '+cmd+'\n\n').encode());_,body=frame();result[cmd]=body.strip()
 for key in ['module_exists mod_sofia','module_exists mod_dialplan_xml','module_exists mod_xml_curl','module_exists mod_xml_cdr','module_exists mod_event_socket','module_exists mod_dptools','module_exists mod_g729']:
  if cmd==key:assert body.strip()=='true',key
s.close();print(json.dumps({'passed':True,'runtime':result},indent=2))
PY
 systemctl is-active --quiet freeswitch
 security_check
}
if [[ $MODE == --verify ]]; then verify; exit; fi
if [[ ! -f $STATE/owned ]]; then
 for path in "$PREFIX" /etc/freeswitch /etc/systemd/system/freeswitch.service; do
  [[ ! -e $path ]] || { echo "Existing unmanaged installation: $path; refusing replacement"; exit 1; }
 done
 ! command -v freeswitch >/dev/null || { echo 'Existing binary detected'; exit 1; }
 ! systemctl is-active --quiet freeswitch || { echo 'Existing service active'; exit 1; }
fi
[[ $(df -Pk /usr/local | awk 'NR==2{print $4}') -ge 4194304 ]] || { echo 'Need at least4GiB free'; exit 1; }
if [[ $MODE == --check ]]; then echo 'Preflight passed: Debian12, fresh/owned installation, disk capacity'; exit; fi
install -d -m 0700 "$STATE" "$STATE/backups" "$STATE/source"
exec 9>"$STATE/install.lock"; flock -n 9 || { echo 'Installer already running'; exit 1; }
if [[ -f $STATE/complete ]]; then security_prepare; verify; echo 'Already installed; existing configuration preserved'; exit; fi
if [[ ! -f $STATE/owned ]]; then
 stamp=$(date -u +%Y%m%dT%H%M%SZ); tar -czf "$STATE/backups/os-before-$stamp.tgz" /etc/apt /etc/systemd/system /etc/passwd /etc/group /etc/shadow 2>/dev/null
 chmod 600 "$STATE/backups/os-before-$stamp.tgz"
 printf '%s\n' "$FS_COMMIT" > "$STATE/owned"
fi
[[ $(cat "$STATE/owned") == "$FS_COMMIT" ]] || { echo 'Different installer version owns this installation'; exit 1; }
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl git build-essential autoconf automake libtool libtool-bin pkg-config cmake python3 uuid-dev libssl-dev zlib1g-dev libsqlite3-dev libedit-dev libpcre2-dev libminiupnpc-dev libnatpmp-dev libcurl4-openssl-dev libspeex-dev libspeexdsp-dev libldns-dev libopus-dev libsndfile1-dev libjpeg-dev libtiff-dev libncurses-dev libogg-dev libvorbis-dev liblua5.2-dev yasm nasm nftables openssh-server sudo logrotate
JOBS=$(nproc); ((JOBS>4)) && JOBS=4; export MAKEFLAGS="-j$JOBS"
fetch(){
 local repo=$1 commit=$2 dest=$3
 if [[ ! -d $dest/.git ]]; then
  [[ ! -e $dest ]] || { echo 'Refusing unrelated source directory'; exit 1; }
  git init "$dest"; git -C "$dest" remote add origin "https://github.com/$repo.git"
 fi
 [[ $(git -C "$dest" remote get-url origin) == "https://github.com/$repo.git" ]] || exit 1
 git -C "$dest" fetch --depth 1 origin "$commit"
 git -C "$dest" checkout --detach FETCH_HEAD
 [[ $(git -C "$dest" rev-parse HEAD) == "$commit" ]]
}
export PKG_CONFIG_PATH=/usr/local/lib/pkgconfig:/usr/local/lib64/pkgconfig:${PKG_CONFIG_PATH:-}
if [[ ! -f $STATE/sofia-complete ]]; then
 fetch freeswitch/sofia-sip "$SOFIA_COMMIT" "$STATE/source/sofia-sip"
 (cd "$STATE/source/sofia-sip"; ./bootstrap.sh; ./configure --prefix=/usr/local --disable-static; make; make install)
 ldconfig; touch "$STATE/sofia-complete"
fi
if [[ ! -f $STATE/spandsp-complete ]]; then
 fetch freeswitch/spandsp "$SPAN_COMMIT" "$STATE/source/spandsp"
 (cd "$STATE/source/spandsp"; ./bootstrap.sh; ./configure --prefix=/usr/local --disable-static; make; make install)
 ldconfig; touch "$STATE/spandsp-complete"
fi
if [[ ! -f $STATE/build-complete ]]; then
 fetch signalwire/freeswitch "$FS_COMMIT" "$STATE/source/freeswitch"
 cd "$STATE/source/freeswitch"
 apply_media_source_patch
 ./bootstrap.sh -j
 cat > modules.conf <<'MODULES'
applications/mod_commands
applications/mod_dptools
applications/mod_db
applications/mod_hash
applications/mod_expr
applications/mod_curl
applications/mod_spandsp
applications/mod_voicemail
codecs/mod_g723_1
codecs/mod_g729
codecs/mod_amr
codecs/mod_opus
codecs/mod_b64
dialplans/mod_dialplan_xml
endpoints/mod_sofia
endpoints/mod_loopback
formats/mod_native_file
formats/mod_sndfile
formats/mod_tone_stream
formats/mod_local_stream
loggers/mod_console
loggers/mod_logfile
say/mod_say_en
xml_int/mod_xml_curl
event_handlers/mod_event_socket
xml_int/mod_xml_cdr
MODULES
 ./configure --prefix="$PREFIX" --disable-dependency-tracking
 make
 make install
 build_full_g729_backend
 record_media_patch
 ldconfig; touch "$STATE/build-complete"
fi
getent group freeswitch >/dev/null || groupadd --system freeswitch
id freeswitch >/dev/null 2>&1 || useradd --system --gid freeswitch --home-dir /var/lib/freeswitch --shell /usr/sbin/nologin freeswitch
# Source installs inherit the private build umask; grant only the service group runtime access.
chgrp -R freeswitch "$PREFIX"
chmod -R g+rX "$PREFIX"
install -d -o freeswitch -g freeswitch -m 0750 /var/lib/freeswitch /var/lib/freeswitch/db /var/lib/freeswitch/storage /var/lib/freeswitch/recordings /var/lib/freeswitch/cdr /var/log/freeswitch /var/log/freeswitch/cdr /etc/freeswitch /etc/freeswitch/autoload_configs /etc/freeswitch/sip_profiles /etc/freeswitch/dialplan /etc/freeswitch/directory
# Fresh, deliberately isolated base: no default users, public SIP listener or PSTN routes.
if [[ ! -f /etc/freeswitch/freeswitch.xml ]]; then
 python3 - <<'PY'
from pathlib import Path
import secrets,os,grp,xml.etree.ElementTree as ET
root=Path('/etc/freeswitch');gid=grp.getgrnam('freeswitch').gr_gid
files={
'freeswitch.xml':'''<document type="freeswitch/xml"><X-PRE-PROCESS cmd="include" data="vars.xml"/><section name="configuration"><X-PRE-PROCESS cmd="include" data="autoload_configs/*.xml"/></section><section name="dialplan"><X-PRE-PROCESS cmd="include" data="dialplan/*.xml"/></section><section name="directory"><X-PRE-PROCESS cmd="include" data="directory/*.xml"/></section></document>''',
'vars.xml':'''<include><X-PRE-PROCESS cmd="set" data="sound_prefix=/usr/local/freeswitch/sounds"/><X-PRE-PROCESS cmd="set" data="recordings_dir=/var/lib/freeswitch/recordings"/><X-PRE-PROCESS cmd="set" data="storage_dir=/var/lib/freeswitch/storage"/></include>''',
'autoload_configs/modules.conf.xml':'''<configuration name="modules.conf" description="OV500 SIP Billing modules"><modules>'''+''.join('<load module="'+m+'"/>' for m in ['mod_console','mod_logfile','mod_event_socket','mod_sofia','mod_dialplan_xml','mod_commands','mod_dptools','mod_db','mod_hash','mod_expr','mod_curl','mod_spandsp','mod_voicemail','mod_g723_1','mod_g729','mod_amr','mod_opus','mod_b64','mod_loopback','mod_native_file','mod_sndfile','mod_tone_stream','mod_say_en','mod_xml_curl','mod_xml_cdr'])+'''</modules></configuration>''',
'autoload_configs/event_socket.conf.xml':'<configuration name="event_socket.conf"><settings><param name="listen-ip" value="127.0.0.1"/><param name="listen-port" value="8021"/><param name="password" value="'+secrets.token_hex(32)+'"/><param name="apply-inbound-acl" value="loopback.auto"/></settings></configuration>',
'autoload_configs/sofia.conf.xml':'<configuration name="sofia.conf"><global_settings><param name="log-level" value="0"/></global_settings><profiles><X-PRE-PROCESS cmd="include" data="../sip_profiles/*.xml"/></profiles></configuration>',
'autoload_configs/voicemail.conf.xml':'<configuration name="voicemail.conf"><settings/><profiles><profile name="default"><param name="max-login-attempts" value="3"/><param name="digit-timeout" value="10000"/><param name="max-record-len" value="300"/></profile></profiles></configuration>',
'autoload_configs/db.conf.xml':'<configuration name="db.conf"><settings/></configuration>',
'autoload_configs/curl.conf.xml':'<configuration name="curl.conf"><settings/></configuration>',
'autoload_configs/opus.conf.xml':'<configuration name="opus.conf"><settings/></configuration>',
'autoload_configs/xml_curl.conf.xml':'<configuration name="xml_curl.conf"><bindings><binding name="unconfigured-loopback-only"><param name="gateway-url" value="http://127.0.0.1:9/" bindings="dialplan"/><param name="timeout" value="1"/></binding></bindings></configuration>',
'autoload_configs/switch.conf.xml':'<configuration name="switch.conf"><settings><param name="max-sessions" value="1000"/><param name="sessions-per-second" value="30"/><param name="rtp-start-port" value="16384"/><param name="rtp-end-port" value="32768"/><param name="loglevel" value="info"/></settings></configuration>',
'autoload_configs/xml_cdr.conf.xml':'<configuration name="xml_cdr.conf"><settings><param name="log-dir" value="/var/lib/freeswitch/cdr"/><param name="log-b-leg" value="true"/></settings></configuration>',
'autoload_configs/logfile.conf.xml':'<configuration name="logfile.conf"><settings><param name="rotate-on-hup" value="true"/></settings><profiles><profile name="default"><settings><param name="logfile" value="/var/log/freeswitch/freeswitch.log"/><param name="rollover" value="10485760"/><param name="maximum-rotate" value="20"/></settings><mappings><map name="all" value="warning,err,crit,alert"/></mappings></profile></profiles></configuration>',
'autoload_configs/console.conf.xml':'<configuration name="console.conf"><mappings><map name="all" value="info,notice,warning,err,crit,alert"/></mappings></configuration>',
'dialplan/public.xml':'<include><context name="public"><X-PRE-PROCESS cmd="include" data="public/*.xml"/><extension name="deny-unmapped"><condition><action application="hangup" data="CALL_REJECTED"/></condition></extension></context></include>',
'dialplan/00-deny.xml':'<include><context name="default"><extension name="deny"><condition><action application="hangup" data="CALL_REJECTED"/></condition></extension></context></include>'}
for rel,body in files.items():
 p=root/rel;tree=ET.fromstring(body);ET.indent(tree);p.write_text(ET.tostring(tree,encoding='unicode')+'\n');os.chmod(p,0o640);os.chown(p,0,gid)
PY
fi
if [[ ! -f /etc/systemd/system/freeswitch.service ]]; then
 cat > /etc/systemd/system/freeswitch.service <<'UNIT'
[Unit]
Description=FreeSWITCH for OV500 Billing
After=network-online.target
Wants=network-online.target
[Service]
Type=simple
User=freeswitch
Group=freeswitch
RuntimeDirectory=freeswitch
RuntimeDirectoryMode=0750
ExecStart=/usr/local/freeswitch/bin/freeswitch -nf -nonat -conf /etc/freeswitch -log /var/log/freeswitch -db /var/lib/freeswitch/db -run /run/freeswitch
Restart=on-failure
RestartSec=5
LimitRTPRIO=89
LimitNICE=-10
LimitNOFILE=65536
LimitCORE=0
UMask=0027
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=/var/lib/freeswitch /var/log/freeswitch /run/freeswitch
TimeoutStopSec=60
[Install]
WantedBy=multi-user.target
UNIT
fi
systemd-analyze verify /etc/systemd/system/freeswitch.service
systemctl daemon-reload
systemctl enable --now freeswitch
for i in {1..30}; do if verify > "$STATE/verification.json" 2> "$STATE/verification-error.log"; then touch "$STATE/complete"; echo 'Installed and verified. No traffic admitted until Billing integration.'; exit 0; fi; sleep 1; done
echo "Verification failed; inspect $STATE/verification-error.log and journalctl -u freeswitch"; exit 1

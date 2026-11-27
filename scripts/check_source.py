from pathlib import Path
import plistlib
p=Path(__file__).resolve().parents[1]
for f in p.rglob('*.plist'):plistlib.loads(f.read_bytes())
radio=(p/'daemon/WPRadio.m').read_text()
for forbidden in ('WiFiNetworkCopyPassword','WiFiNetworkSetPassword','WiFiDeviceClientDisassociate','WiFiDeviceClientSetPower','WiFiManagerClientRemoveNetwork'):
 assert forbidden not in radio,forbidden
job=plistlib.loads((p/'layout/Library/LaunchDaemons/local.wifipilot.daemon.plist').read_bytes())
assert job['KeepAlive'] is False
assert job['ProgramArguments']==['/var/jb/usr/libexec/wifipilotd']
assert '"/var/mobile/' not in (p/'daemon/main.m').read_text()
assert 'getpeereid' in (p/'daemon/main.m').read_text()
assert 'firmware (<< 17.0)' in (p/'control').read_text()
print('PASS: plist syntax, rootless scope, non-respawning service, IPC peer check and forbidden API audit')

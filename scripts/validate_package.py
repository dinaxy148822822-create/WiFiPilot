from pathlib import Path
import io,plistlib,subprocess,sys,tarfile,tempfile
package=Path(sys.argv[1]).resolve()
def run(*args):return subprocess.check_output(args)
assert run('dpkg-deb','-f',str(package),'Package').strip()==b'local.wifipilot'
assert run('dpkg-deb','-f',str(package),'Architecture').strip()==b'iphoneos-arm64'
with tempfile.TemporaryDirectory() as directory:
 root=Path(directory);subprocess.run(['dpkg-deb','-x',str(package),directory],check=True)
 app=root/'var/jb/Applications/WiFiPilot.app'; daemon=root/'var/jb/usr/libexec/wifipilotd'
 for binary in (app/'WiFiPilot',daemon):
  assert binary.is_file(),str(binary)
  archs=run('lipo','-archs',str(binary)).decode().split();assert 'arm64' in archs and 'arm64e' in archs,archs
  for arch in ('arm64','arm64e'):
   thin=root/(binary.name+'-'+arch)
   subprocess.run(['lipo',str(binary),'-thin',arch,'-output',str(thin)],check=True)
   ent=plistlib.loads(run('ldid','-e',str(thin)))
   assert ent.get('platform-application') is True
   assert not any(k in ent for k in ('get-task-allow','task_for_pid-allow','keychain-access-groups'))
   if binary==daemon:assert ent.get('com.apple.wifi.manager-access') is True
   thin.unlink()
 assert (app/'Icon60@3x.png').is_file()
 assert plistlib.loads((app/'Info.plist').read_bytes())['CFBundleIdentifier']=='local.wifipilot.app'
 job=root/'var/jb/Library/LaunchDaemons/local.wifipilot.daemon.plist';assert job.is_file()
 for f in root.rglob('*'):
  if f.is_file():assert str(f.relative_to(root)).startswith('var/jb/'),str(f)
archive=run('dpkg-deb','--ctrl-tarfile',str(package))
with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
 for name in ('postinst','prerm'):
  member=next(m for m in tar.getmembers() if m.name.lstrip('./')==name);assert member.mode&0o111,name
print('PASS: real DEB contents, architecture slices, rootless paths, signatures/entitlements, launch job and executable maintainer scripts')

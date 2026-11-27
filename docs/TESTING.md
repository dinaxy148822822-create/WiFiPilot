# Device test checklist / Проверка на устройстве

## Recorded scope

Portable C policy tests and static checks can be run locally; CI compiles/signs and inspects the DEB. **No device runtime result is asserted in this repository's initial version. No native UIKit screenshot, battery benchmark or private API compatibility test has been performed by the authoring environment.** A green build is not a device test.

## Before enabling automation

- Confirm real model, actual Settings iOS version, jailbreak, rootless standard /var/jb and active jailbreak. The requested iPhone X + reported iOS version is not independent evidence of compatibility.
- Install experimental DEB, launch icon, check large text/dark mode and that UI is responsive. Check diagnostics with Wi-Fi on/off and unavailable API.
- Save two distinct SSIDs in Settings. In the app, select them; unknown names and duplicate selection must be rejected. No passwords should be requested.
- Manually join A and B. Confirm **actual Settings SSID**, working internet separately, error reporting and connection interruptions. Both success flags should only reflect actual SSID checks.
- Scan at ≥5-second intervals; validate negative dBm against a trusted instrument. Missing/zero/positive RSSI must prevent auto decisions.
- Only then enable and move cautiously between coverage areas. At least two qualifying scans over ≥5 seconds; no repeated flapping. Do not conduct an important call/transfer during tests.
- Choose a third network manually, turn Wi-Fi off, enable Low Power Mode or Personal Hotspot: automation must turn off rather than fight the change. Let iOS switch inside the selected pair: monitoring must remain enabled but impose a 30 s hold. Some system events can occur between 2-second observations or during an in-flight association; verify behavior.
- Close the app: opt-in daemon should continue. Reinstall/restart daemon: automation must be OFF and manual success flags cleared, pair retained.
- Check cooldown/attempt limit without toggling-induced resets. Measure real battery/CPU cost before judging day-to-day suitability.
- Simulate API failure/timeouts only with safe test tooling; no force-killing system Wi-Fi services. The prototype must pause and report, never loop or request passwords.
- Uninstall: daemon and app removed; no wifid or SpringBoard restart; original saved networks remain.

## Report safely

Share model, OS build, jailbreak version, package version and diagnostic code. Redact SSIDs from screenshots; never share Wi-Fi passwords, device identifiers or tokens. Report issue severity honestly: unsupported diagnostics, manual join failed, or verified handover. Do not describe a package install as a successful radio test.

Room-to-room test: select your actual 5G/plain SSIDs; test weak 5G → stronger plain SSID and the reverse. Good current signal must not cause band-chasing; a transient spike or tiny advantage must not switch. Check the 30 s cooldown, 12/hour attempt cap and >30 s scan-gap reset.

0.3.0 device tests: measure actual time from coverage change to handover vs 0.2.0, separately from the OS association gap. With good signal verify ~15 s scan requests, weak signal/candidate ~5 s, missing passive RSSI ~10 s. The timer is not a guaranteed scan cadence. Verify battery/temperature impact with screen locked. Confirm audio/calls/streams yourself; no zero-interruption result has been established by a build. User reported 0.2.0 working; that is feedback, not independent measurement of this update.

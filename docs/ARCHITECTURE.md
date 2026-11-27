# Architecture / Безопасность

`app/main.m` is an ordinary UIKit configuration/status client. `daemon/main.m` owns the state machine and `WPRadio.m` is a runtime-loaded MobileWiFi adapter. There is no host-app injection, packet interception, VPN, custom DHCP, internet probe or reachability claim. Rootless standard `/var/jb` paths only.

## Boundaries

- Daemon operations and callbacks serialize onto the main run loop. UI socket I/O uses a background queue. The serial socket worker authenticates peers with `getpeereid`, allowing only uid 501/mobile and root, then processes one bounded request.
- Socket `/var/run/local.wifipilot.sock`, mode 0600, owner mobile. **This trusts the local mobile UID, not a cryptographic identity of this particular app**. Other unsandboxed software running as mobile/root can issue the same limited commands. Do not install untrusted jailbreak packages.
- Messages: 4-byte network-order length + JSON dictionary, maximum 64 KiB, socket read/write timeout. Slow local clients can make this small serial control channel temporarily unavailable; it is not a hostile multi-user service.
- Allowlisted commands: status, configure two saved SSIDs, scan, join slot 0/1, enable and pause. No shell execution, arbitrary paths, entitlement modification, password methods, forget-network API or radio power setter.
- Root-owned directory `/var/jb/var/lib/wifipilot`, no group/other writes; root-owned selection file mode 0600. No root writes to mobile-writable preference files. Config persists only the pair, never enabled state. A failed config write reports an error; the pair can remain selected in memory until restart.
- Scanner discards unknown-network entries, retaining only SSID/RSSI for saved networks. No BSSID/location/history tracking. Selected SSIDs are personal data but remain local.
- Every automatic decision requires a fresh successful scan, valid negative RSSI for both candidates, a whitelisted current network and rate/stability gates. Leaving the selected pair, disconnected/radio-off states and failures turn automation OFF. Version 0.3.0 adopts an external handover within the selected pair and applies a 30 s hold without resetting the attempt budget. Manual success is checked against the actual current SSID, not merely a zero submission error.
- Policy attempt/cooldown history survives switch toggles but not daemon restarts. Manual tests are required again after daemon restart.
- An undocumented operation timeout marks this adapter unusable, turns automation off and avoids recycling objects while callbacks may still arrive. Reinstall restarts the daemon. LaunchDaemon has RunAtLoad=true and **KeepAlive=false**: no automatic crash-respawn loop.
- Native app uses platform-application/no-container for jailbreak installation and IPC. Daemon adds wifi.manager-access. These are candidate jailbreak entitlements, not a promise of access on a given OS. No keychain or task-port entitlements.

## Limitations

An export existing does not prove its ABI or behavior has stayed unchanged. A private API can reject access, fail authentication or crash; even argument checks cannot remove that compatibility risk. A crash may leave iOS completing an already-requested handover. No packet-level continuity is provided. The optional historical hotspot state export is used when available; no hotspot settings are changed. RSSI can be absent on newer frameworks; the policy then performs no handover. System Wi-Fi policy may itself change networks: a change within the selected pair is adopted with a 30 s hold; leaving that pair pauses automation.

This is experimental code, not a security-audited or device-certified product. Real UIKit layout, battery impact, entitlements, signed arm64e execution and radio behavior need the device checklist.

Version 0.3.0: a 2 s observation timer reads passive current RSSI; it does not itself request active scans. Pure C WPScanDelay selects a ≥5 s fast, 15 s idle or 10 s unknown-RSSI scan interval. The adapter enforces a global ≥5 s scan limit, including UI requests. Missing passive data only changes scan timing, never fabricates a candidate signal. Decisions still require fresh scan results. No pre-disconnect or OS networking changes were added. SSID confirmation checks immediately after callback, with bounded 0.5 s retries for at most 2 s, not a fixed UI delay.

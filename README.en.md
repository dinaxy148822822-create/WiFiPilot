# WiFiPilot · English guide

[Русский](README.ru.md) · [English](README.en.md)

## What it does

An experimental native control app and background daemon that switches between **two already-saved networks with different SSIDs**, one connection at a time. Initial packaging targets standard `/var/jb` rootless jailbreaks, iOS 16.x, arm64/arm64e. Private MobileWiFi signatures are historical; neither a successful build nor the selected entitlements proves runtime compatibility or saved-credential reuse.

## Install and test

1. Download `WiFiPilot_0.2.0_rootless.deb` from an experimental [prerelease](https://github.com/dinaxy148822822-create/WiFiPilot/releases), not Source code. No Windows compiler is needed. If there is no release, inspect Actions; a binary has not been published yet.
2. On a jailbroken iPhone, share/open the DEB in Sileo or Zebra; a file manager may be needed. Install the package and open **WiFiPilot**. No automatic respring.
3. Save both networks and their passwords in ordinary iOS Settings first. Never give passwords to the developer or this app.
4. Read diagnostics. Missing symbols, device access or service means **unsupported/not operating**, not a working switcher.
5. Select two different saved networks and save the pair. Manually test each using the two Test buttons, waiting for the current-SSID confirmation. Do not test during an important call or transfer. Verify internet access yourself.
6. Scan signals. Scans are limited to one per 15 seconds. Missing/invalid negative dBm measurements cannot trigger automation.
7. Only after both manual tests succeed, enable Smart switching while connected to a network in the pair. Automation runs in the daemon when the app is closed. It is OFF after every daemon restart; only the selected SSIDs are persisted.

## Conservative policy

- Automatic scans approximately every 15 seconds. They may increase battery usage; no battery-saving claim.
- Weak current signal ≤−75 dBm: alternative ≥−75 dBm and ≥8 dB better. Alternatively, current ≤−65 dBm with an alternative ≥−67 dBm and ≥15 dB better.
- At least two qualifying observations spanning ≥15 s, ≥60 s cooldown and at most twelve automatic attempts/hour in a daemon session. Toggling automation does not reset these limits.
- No automatic join from an unrelated network, a disconnected state or radio-off. Leaving the selected pair, losing the connection, an API error, Low Power Mode or hotspot disables automation and requires explicit re-enabling. If iOS switches within the selected pair first, monitoring continues after a 60 s hold instead of turning itself off.
- No pre-disconnection, Wi-Fi power toggle, profile removal or password extraction. Disabling automation stops future attempts; a request already handed to iOS can still complete.
- This is RSSI selection, not internet-quality detection. SSID changes can interrupt games, calls and downloads. No simultaneous dual-Wi-Fi, bonding, guaranteed seamless handover or support claim for other iOS/jailbreak variants.

## Recovery and privacy

If an undocumented operation times out, further radio operations are blocked to avoid reusing a client with late callbacks. Reinstall the package to restart **only WiFiPilot**. Neither wifid nor SpringBoard is restarted. Also check that the jailbreak is active.

Turn automation off, then uninstall WiFiPilot in Sileo/Zebra to stop/remove the service and app. System Wi-Fi profiles remain untouched. The root-owned file `/var/jb/var/lib/wifipilot/selection.json` contains only your selected SSIDs and is retained for reinstall; remove it manually with a root file manager if desired.

No analytics, remote server, password collection or external connectivity probes. Settings include local SSIDs; hide personal network names in screenshots. Device model/iOS/jailbreak and diagnostic codes are useful bug-report details.

Experimental WiFiPilot is available in the rootless sayadev source; refresh and search for WiFiPilot. [Architecture](docs/ARCHITECTURE.md) · [Testing](docs/TESTING.md) · [Historical API sources](docs/SOURCES.md).

## Room-to-room 5G / plain-SSID use, version 0.2.0

Choose your saved SSIDs, such as `Home 5G` and `Home`. When the first becomes weak in another room and the other remains clearly stronger across two fresh observations, request a handover. The reverse works equally. Names are examples, not a naming requirement: no suffix is parsed and no band gets unconditional priority. A 5G suffix usually means 5 GHz Wi-Fi, not cellular 5G.

The service requests scans about every 15 s and needs another qualifying observation ≥15 s later. A request may therefore occur roughly 15–30 s after a coverage change under ordinary scan timing and without safety gates, but this is not a guaranteed deadline: cooldown, attempt limits, OS scanning and association apply. Signal is measured in dBm, not exact status-bar bars or internet speed. A >45 s scan gap resets confirmation.

# WiFiPilot · English guide

[Русский](README.ru.md) · [English](README.en.md)

## What it does

An experimental native control app and background daemon that switches between **two already-saved networks with different SSIDs**, one connection at a time. Initial packaging targets standard `/var/jb` rootless jailbreaks, iOS 16.x, arm64/arm64e. Private MobileWiFi signatures are historical; neither a successful build nor the selected entitlements proves runtime compatibility or saved-credential reuse.

## Install and test

1. Download `WiFiPilot_0.3.0_rootless.deb` from an experimental [prerelease](https://github.com/dinaxy148822822-create/WiFiPilot/releases), not Source code. No Windows compiler is needed. If there is no release, inspect Actions; a binary has not been published yet.
2. On a jailbroken iPhone, share/open the DEB in Sileo or Zebra; a file manager may be needed. Install the package and open **WiFiPilot**. No automatic respring.
3. Save both networks and their passwords in ordinary iOS Settings first. Never give passwords to the developer or this app.
4. Read diagnostics. Missing symbols, device access or service means **unsupported/not operating**, not a working switcher.
5. Select two different saved networks and save the pair. Manually test each using the two Test buttons, waiting for the current-SSID confirmation. Do not test during an important call or transfer. Verify internet access yourself.
6. Scan signals. Scans are limited to one per 5 seconds. Missing/invalid negative dBm measurements cannot trigger automation.
7. Only after both manual tests succeed, enable Smart switching while connected to a network in the pair. Automation runs in the daemon when the app is closed. It is OFF after every daemon restart; only the selected SSIDs are persisted.

## Conservative policy

- Adaptive automatic scans: about 5 s when signal degrades/confirming, 15 s with good passive RSSI, 10 s if passive RSSI is unavailable. They may increase battery usage; no battery-saving claim.
- Weak current signal ≤−72 dBm: alternative ≥−72 dBm and ≥8 dB better. Alternatively, current ≤−65 dBm with an alternative ≥−67 dBm and ≥15 dB better.
- At least two qualifying observations spanning ≥5 s, ≥30 s cooldown and at most twelve automatic attempts/hour in a daemon session. Toggling automation does not reset these limits.
- No automatic join from an unrelated network, a disconnected state or radio-off. Leaving the selected pair, losing the connection, an API error, Low Power Mode or hotspot disables automation and requires explicit re-enabling. If iOS switches within the selected pair first, monitoring continues after a 30 s hold instead of turning itself off.
- No pre-disconnection, Wi-Fi power toggle, profile removal or password extraction. Disabling automation stops future attempts; a request already handed to iOS can still complete.
- This is RSSI selection, not internet-quality detection. SSID changes can interrupt games, calls and downloads. No simultaneous dual-Wi-Fi, bonding, guaranteed seamless handover or support claim for other iOS/jailbreak variants.

## Recovery and privacy

If an undocumented operation times out, further radio operations are blocked to avoid reusing a client with late callbacks. Reinstall the package to restart **only WiFiPilot**. Neither wifid nor SpringBoard is restarted. Also check that the jailbreak is active.

Turn automation off, then uninstall WiFiPilot in Sileo/Zebra to stop/remove the service and app. System Wi-Fi profiles remain untouched. The root-owned file `/var/jb/var/lib/wifipilot/selection.json` contains only your selected SSIDs and is retained for reinstall; remove it manually with a root file manager if desired.

No analytics, remote server, password collection or external connectivity probes. Settings include local SSIDs; hide personal network names in screenshots. Device model/iOS/jailbreak and diagnostic codes are useful bug-report details.

Experimental WiFiPilot is available in the rootless sayadev source; refresh and search for WiFiPilot. [Architecture](docs/ARCHITECTURE.md) · [Testing](docs/TESTING.md) · [Historical API sources](docs/SOURCES.md).

## Room-to-room 5G / plain-SSID use, version 0.3.0

Choose your saved SSIDs, such as `Home 5G` and `Home`. When the first becomes weak in another room and the other remains clearly stronger across two fresh observations, request a handover. The reverse works equally. Names are examples, not a naming requirement: no suffix is parsed and no band gets unconditional priority. A 5G suffix usually means 5 GHz Wi-Fi, not cellular 5G.

Version 0.3.0 reads passive current-network RSSI about every 2 s without requesting an extra radio scan. Scan requests are limited to ≥5 s when signal degrades or a candidate is being confirmed, ~15 s with good passive RSSI, and ~10 s if unavailable. Two fresh qualifying observations ≥5 s apart are required; a >30 s gap resets confirmation. Cooldown is 30 s, attempt cap remains 12/hour. Faster scanning can increase battery use.

Handover is considered earlier: current signal ≤−72 dBm with a usable alternative ≥8 dB stronger, or the existing clearly-stronger alternative rule. This accelerates the decision, not guaranteed OS authentication/DHCP timing. Association confirmation checks actual SSID immediately after callback, retrying for up to 2 s when needed, rather than always waiting 2 s; it is not an internet test.

## Why zero interruption cannot be promised

Different SSIDs require association with another network on this single-radio connection. No pre-disconnect, power toggle, VPN, proxy or cellular bypass is added, but the OS handover itself may pause traffic/change IP. For smoother native roaming, consider router-side common SSID/password/security, the same LAN, and compatible Smart Connect / 802.11k/v/r settings when supported. That is not implemented by this tweak and still does not guarantee zero packet loss. Reconfigure the selected pair if you rename networks.

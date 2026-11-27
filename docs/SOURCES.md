# API evidence, not compatibility certification

Only function/type facts have been redeclared; historical sample implementations and full headers were not copied. Original implementation, policy and UI are in this repository.

- [davidmurray/ios-reversed-headers](https://github.com/davidmurray/ios-reversed-headers/tree/b8fd3093e0e72107034792ed65272880820fecd5/MobileWiFi): WiFiManager.h, WiFiDeviceClient.h, WiFiNetwork.h. Historical create/copy/runloop/scan/association signatures. In particular AssociateAsync's fourth argument is CFDictionaryRef, not an arbitrary callback context.
- [davidmurray/wifi](https://github.com/davidmurray/wifi/tree/f6e44972682fac834c2b4e36e156cba562df3a2e/src): historical evidence that RSSI is a CFNumber and an empty scan-options dictionary was used. Its disconnect/password features are NOT used here.
- [iOS14 daemon entitlement dumps](https://github.com/lechium/iOS14Headers/blob/c0b7e9f0049c6b2571358584eed67c841140624f/entitlements/Daemons/iapd.plist): com.apple.wifi.manager-access. This does not prove sufficiency on iOS 16.
- [Theos rootless](https://theos.dev/docs/rootless), [arm64e](https://theos.dev/docs/arm64e-deployment).
- [Apple Wi-Fi roaming](https://support.apple.com/en-us/102002): normal Wi-Fi roaming is not an iOS-18-only invention. Switching different SSIDs does not preserve an IP session by itself.

Never infer hardware dual-STA support, credential reuse or successful association from these historical references. Read the device checklist before enabling automation.

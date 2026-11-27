# WiFiPilot

**Русский / English** · [Русская инструкция](README.ru.md) · [English guide](README.en.md)

Experimental, opt-in switching between **two saved Wi-Fi networks with different SSIDs** on a jailbroken iPhone.

Экспериментальное переключение между **двумя сохранёнными сетями Wi-Fi с разными SSID**. Не объединяет каналы: в каждый момент подключена одна сеть.

- Native UIKit control app + separate launch daemon. No SpringBoard injection.
- Manual saved-network tests before enabling automation; OFF after every service start.
- RSSI hysteresis, stable observations, cooldown and attempt limit. No passwords extracted.
- Initial packaging target: **rootless / standard `/var/jb` / iOS 16.x / arm64 + arm64e**.
- **Private APIs are based on historical signatures. Building successfully does not demonstrate runtime compatibility, entitlement sufficiency or saved-credential reuse on iOS 16. Device testing is required.**

[Releases / Скачать DEB](https://github.com/dinaxy148822822-create/WiFiPilot/releases) · [Build / Сборки](https://github.com/dinaxy148822822-create/WiFiPilot/actions)

## Scope / Ограничения

This is an experimental source project, not a guaranteed radio/driver upgrade. It does not provide simultaneous dual-Wi-Fi, combined bandwidth, seamless IP continuity or internet-quality failover. It cannot make an unavailable private API work. Switching networks can interrupt calls, games and downloads. It does not add Wi-Fi roaming to iOS: built-in roaming already existed before iOS 18.

Нет гарантии работы на конкретной прошивке. Переключение может оборвать активные соединения; уровень сигнала не равен качеству интернета. Совместимость с rootful, rootless relocation variants, iOS 15/17/18 не заявляется. Начните с диагностики и ручных проверок.

## Development

`cc -std=c11 -Wall -Wextra -Werror tests/test_policy.c -o /tmp/wp-test && /tmp/wp-test`

`python3 scripts/check_source.py` validates plists and regression guards. These are tests of source/policy, **not radio or device tests**. GitHub Actions uses macOS, Theos and iOS SDKs to build/sign/package, then checks the actual DEB. First builds fetch current upstream build dependencies; they are not bit-for-bit reproducible. No binary is fabricated if compilation fails.

On a configured Theos macOS host: run `python3 scripts/make_icons.py`, then `gmake clean package FINALPACKAGE=1 DEBUG=0`. Ordinary code changes after publication need a new version in `control`, app Info.plist and status code. Existing release assets are not silently overwritten.

[Architecture and security](docs/ARCHITECTURE.md) · [API evidence](docs/SOURCES.md) · [Device test checklist](docs/TESTING.md) · [Security](SECURITY.md)

WiFiPilot is available as an explicitly experimental package in the rootless **sayadev** APT source. Real device feedback is still required. Version 0.3.0 improves room-to-room handover between saved 5 GHz / 2.4 GHz SSIDs: adaptive ~5/10/15 s scans, earlier handover, and two qualifying observations ≥5 s apart, with anti-flapping protection.

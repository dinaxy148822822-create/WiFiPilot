# WiFiPilot 0.1.0 · Experimental / Экспериментальная версия

Initial rootless iOS 16 source/build prototype: native RU/EN app, saved-SSID diagnostics, manual connection checks and opt-in RSSI handover daemon. One network at a time. Auto OFF at startup, both manual checks required, stability/cooldown/rate limits and failure shutdown. No password extraction, no SpringBoard injection, no Wi-Fi power/profile changes.

**Not device certified. Historical private API signatures and candidate entitlements must be verified on your device. A compiled package does not prove radio access or saved-credential reuse. Switching can interrupt connections; internet quality and seamless handover are not promised.**

Для первого запуска: диагностика → выбор двух сохранённых сетей → сохранить пару → ручная проверка каждой → проверка интернета самостоятельно → только затем разрешить автоматику. При ошибках не повторяйте бесконечно; отправьте диагностический код без паролей и личных SSID.

Install only on standard rootless `/var/jb`, iOS 16.x. Other variants/versions not claimed. Remove in Sileo/Zebra to stop the service. See README.ru.md / README.en.md for installation, limitations, privacy and recovery.

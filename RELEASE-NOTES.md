# WiFiPilot 0.3.0 · Experimental

## Русский

- Быстрее реагирует на смену комнаты: пассивное наблюдение RSSI примерно раз в 2 с, радиосканирование адаптивно — минимум 5 с при ухудшении/подтверждении, 15 с при хорошем сигнале, 10 с при неизвестном пассивном RSSI.
- Два подходящих свежих наблюдения с интервалом ≥5 с вместо ≥15 с. Начало перехода раньше: слабый порог −72 dBm вместо −75 dBm, пригодная альтернатива и запас ≥8 dB. Нет приоритета по суффиксу 5G.
- Защитная пауза 30 с вместо 60 с; лимит 12 попыток/час сохранён. Подтверждение сбрасывается при пропуске >30 с.
- Проверка фактического SSID сразу после callback вместо обязательного ожидания 2 с; если SSID ещё не обновился, ограниченные повторы до 2 с.

**Нулевой разрыв между разными SSID не гарантируется. Предварительного отключения и выключения Wi-Fi нет, но сам переход iOS может прерывать трафик. Нет VPN, сотового обхода или объединения сетей. Ускоряется решение о переходе, а не гарантируется время аутентификации/DHCP. Частые сканирования могут дополнительно расходовать батарею.**

Rootless /var/jb, iOS 16.x. После обновления автоматика выключена: вручную подтвердите обе сети и включите её заново. Код/пакет проверяются автоматически; скорость и паузы нужно измерить на устройстве. Предыдущая 0.2.0 получила положительный отзыв пользователя, но это не измерение 0.3.0.

## English

Adaptive faster room-to-room decisions: passive RSSI observation ~2 s; scans ≥5 s when weak/confirming, ~15 s when good, ~10 s when passive RSSI unavailable. Two fresh observations ≥5 s apart; earlier −72 dBm weak threshold with usable ≥8 dB stronger alternative. 30 s cooldown; 12 attempts/hour; >30 s stale gap reset. Actual-SSID confirmation is checked immediately after callback, with bounded retries up to 2 s, not a mandatory wait.

**Not zero-interruption roaming. No pre-disconnect, Wi-Fi power change, VPN, cellular bypass or bonding. OS reassociation/authentication/DHCP may still pause traffic. Faster scans can increase battery use.** Standard rootless /var/jb, iOS 16.x. OFF after update; manually verify both networks again. Device timing/battery tests remain necessary. Prior 0.2.0 working feedback does not independently validate this update.

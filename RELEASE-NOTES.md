# WiFiPilot 0.2.0 · Experimental / Экспериментальная версия

## Русский

Ускорена логика для перехода между комнатами: выберите две сохранённые сети (например, вашу с 5G и без приписки). Сравнивается фактический RSSI; суффикс и диапазон не получают приоритета. Сканирование запрашивается примерно раз в 15 секунд, нужны два подходящих наблюдения с интервалом ≥15 секунд. При слабом сигнале достаточно преимущества ≥8 dB и пригодной альтернативы; при посредственном сигнале нужен значительно более сильный кандидат (≥15 dB). Защита от скачков: ≥60 с между попытками, ≤12 автоматических попыток/час, сброс подтверждения при про��уске сканирований >45 с. В приложении показаны ожидание подтверждения и защитные паузы.

Если iOS сама сменила сеть внутри пары, наблюдение не выключается: новая сеть принимается с паузой 60 с. Переход на постороннюю сеть по-прежнему выключает автоматику.

Автоматика после установки/обновления выключена. Снова вручную проверьте обе сети, затем разрешите переключение. Пара SSID сохраняется. Экспериментальный rootless-пакет добавляется в источник sayadev после проверки собранного файла.

**Работа частных API на устройстве не подтверждена. RSSI не равен качеству интернета; точные полоски и гарантированное время перехода не обещаются. Переход может прервать соединения. Rootless /var/jb, iOS 16.x; остальные варианты не заявляются.**

## English

Faster room-to-room handover between two saved SSIDs, e.g. 5G/plain names. No name-based or unconditional band preference: measured RSSI decides. ~15 s scan requests; two qualifying observations ≥15 s apart. Weak coverage needs a usable alternative ≥8 dB stronger; mediocre coverage requires ≥15 dB advantage. Anti-flapping: ≥60 s cooldown, ≤12 attempts/hour, >45 s stale-observation reset, plus visible confirmation/cooldown status.

An iOS-initiated handover inside the pair is adopted with a 60 s hold; leaving the pair still disables automation.

OFF after install/update; manually verify both networks again before enabling. Selected pair is retained. Published as an experimental rootless sayadev package after binary validation. Device compatibility/private API access remain unverified. No internet-quality or seamless-handover claims; connections may be interrupted. Standard rootless /var/jb, iOS 16.x only.

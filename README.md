# 3X-UI Universal Installer

Автоматический установщик панели **3x-ui** с полной настройкой протоколов, Nginx reverse proxy, маскировкой сайта и защитой.

## 🚀 Возможности

- **Автоматическая установка** 3x-ui панели
- **9 протоколов** настроены из коробки:
  - REALITY (XTLS) — прямой TCP
  - Hysteria2 (QUIC) — прямой UDP
  - TUIC (QUIC) — прямой UDP
  - XHTTP — через Nginx
  - VLESS-WS — через Nginx
  - Trojan-gRPC — через Nginx
  - VMess-WS — через Nginx
  - Shadowsocks-WS — через Nginx
  - MTProto-WS — через Nginx
- **Nginx reverse proxy** — панель скрыта, наружу светится только Nginx
- **SSL сертификат** — Let's Encrypt (домен или IP)
- **Маскировка сайта** — свой сайт с доменом или decoy-сайт
- **Блокировка IP-диапазонов** через ufw (12 диапазонов)
- **Fail2ban** — 4 jail-а (SSH, Panel, Nginx-badreq, Nginx-limit)
- **Полное удаление** — панель, подписка, сертификаты, настройки

## 📋 Требования

- Linux сервер (Ubuntu, Debian, CentOS, Fedora, Arch и др.)
- Root доступ
- Порт 80 открыт (для Let's Encrypt)
- Домен (опционально, для SSL)

## ⚡ Установка

```bash
# Скачай и запусти
curl -sSfL https://raw.githubusercontent.com/AvocadoINC-CR/3xui-installer/main/3x-ui-installer.sh -o 3x-ui-installer.sh
chmod +x 3x-ui-installer.sh
sudo bash 3x-ui-installer.sh
```

## 🛠 Процесс установки

При запуске скрипт интерактивно запросит:

1. **Метод SSL**:
   - Let's Encrypt с доменом (рекомендуется)
   - Let's Encrypt IP-сертификат (автообновление ~6 дней)
   - Пропустить (только Nginx reverse proxy)

2. **Домен** (если выбран SSL с доменом)

3. **Порт Nginx** (по умолчанию 443)

После установки скрипт покажет:
- Логин и пароль от панели
- URL панели
- Порты протоколов
- Подписку

## 🌐 Протоколы

| Протокол | Подключение | Порт |
|----------|------------|------|
| REALITY | Прямой TCP (XTLS) | Случайный 10000-60000 |
| Hysteria2 | Прямой QUIC/UDP | 2443 |
| TUIC | Прямой QUIC/UDP | 4430 |
| XHTTP | Через Nginx | path `/xhttp` |
| VLESS-WS | Через Nginx | path `/vless` |
| Trojan-gRPC | Через Nginx | service `trojan` |
| VMess-WS | Через Nginx | path `/vmess` |
| Shadowsocks-WS | Через Nginx | path `/ss` |
| MTProto-WS | Через Nginx | path `/mtproto` |

> **Почему 3 протокола напрямую?**
> - REALITY использует XTLS — работает на уровне Xray, не HTTP
> - Hysteria2 и TUIC используют QUIC/UDP — Nginx не умеет проксировать QUIC
> - Остальные 6 протоколов HTTP-совместимые — идут через Nginx на твой порт

## 🗑 Удаление

```bash
sudo bash 3x-ui-installer.sh --uninstall
```

Удаляет: панель, подписку, конфиги Nginx, сертификаты, маски-сайты.
**НЕ трогает**: SSH, другие сертификаты, Nginx (если был), Fail2Ban (если был), ufw.

## 📁 Конфигурационные файлы

| Файл | Описание |
|------|----------|
| `/etc/nginx/sites-enabled/3xui-main` | Nginx конфиг |
| `/etc/fail2ban/jail.local` | Fail2Ban конфиг |
| `/etc/fail2ban/filter.d/x-ui-panel.conf` | Фильтр панели |
| `/etc/fail2ban/filter.d/nginx-badreq.conf` | Фильтр Nginx |
| `/etc/fail2ban/filter.d/nginx-limit-req.conf` | Фильтр rate limit |
| `/root/cert/` | SSL сертификаты |
| `/var/www/mask-*` | Маскировочные сайты |
| `/etc/x-ui/install-result.env` | Данные установки |

## 🔧 Управление

```bash
# Панель
x-ui

# Nginx
systemctl {start|stop|restart|reload} nginx

# Fail2Ban
fail2ban-client status

# Firewall
ufw status
```

## 📝 Примечания

- Все протоколы настраиваются через API панели автоматически
- REALITY, Hysteria2, TUIC — на прямых портах (невозможно через Nginx)
- Остальные 6 протоколов — через Nginx на один порт
- Маскировочный сайт можно заменить своим контентом
- IP-диапазоны блокируются через ufw

## 📄 Лицензия

GPL-3.0

## 🙏 Благодарности

- [3x-ui](https://github.com/MHSanaei/3x-ui) — панель управления
- [Xray-core](https://github.com/XTLS/Xray-core) — ядро прокси

# 3X-UI Universal Installer

Автоматический установщик панели **3x-ui** с полной настройкой протоколов, Nginx reverse proxy, маскировкой сайта и защитой.

## 🚀 Возможности

- **Автоматическая установка** 3x-ui панели
- **9 протоколов** настроены из коробки (через SQLite):
  - REALITY (XTLS) — прямой TCP
  - Hysteria2 (QUIC) — прямой UDP (требует SSL)
  - TUIC (QUIC) — прямой UDP (требует SSL)
  - XHTTP — через Nginx
  - VLESS-WS — через Nginx
  - Trojan-gRPC — через Nginx
  - VMess-WS — через Nginx
  - Shadowsocks-WS — через Nginx
  - MTProto-WS — через Nginx
- **Nginx reverse proxy** — панель скрыта, наружу светится только Nginx
- **SSL сертификат** — Let's Encrypt (домен или IP)
- **Маскировка сайта** — decoy-сайт по умолчанию
- **Блокировка IP-диапазонов** через ufw (12 диапазонов)
- **Fail2ban** — 2 jail-а (SSH, Nginx)
- **Полное удаление** — панель, подписка, конфиги, сертификаты

## 📋 Требования

- Linux сервер (Ubuntu, Debian, CentOS, Fedora, Arch и др.)
- Root доступ
- Порт 80 открыт (для Let's Encrypt)
- Домен (опционально, для SSL)

## ⚡ Установка

```bash
sudo bash -c "$(curl -sSfL https://raw.githubusercontent.com/AvocadoINC-CR/3xui-installer/main/3x-ui-installer.sh)"
```

## 🛠 Процесс установки

Скрипт запускается интерактивно и запрашивает:

1. **Порт панели 3x-ui** (можно оставить предложенный)
2. **Режим подключения**:
   - Домен + Let's Encrypt (рекомендуется)
   - IP + Let's Encrypt (краткосрочный, ~6 дней)
   - Без SSL (только HTTP через Nginx)
3. **Домен** (если выбран режим с доменом)
4. **Порт Nginx** (по умолчанию 443)

После установки скрипт покажет:
- Логин и пароль от панели
- URL панели (через `/panel/`)
- URL подписки
- Порты протоколов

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
sudo 3xui-installer --uninstall
```

Удаляет: панель, подписку, конфиги Nginx, сертификаты, маски-сайты, логи.
**НЕ трогает**: SSH, другие сертификаты, Nginx (если был), Fail2Ban (если был), ufw.

## 📁 Конфигурационные файлы

| Файл | Описание |
|------|----------|
| `/etc/nginx/sites-enabled/3xui-main` | Nginx конфиг |
| `/etc/fail2ban/jail.local` | Fail2Ban конфиг |
| `/etc/fail2ban/filter.d/nginx-badreq.conf` | Фильтр Nginx |
| `/etc/fail2ban/filter.d/nginx-limit-req.conf` | Фильтр rate limit |
| `/root/cert/` | SSL сертификаты |
| `/var/www/3xui-mask` | Маскировочный сайт |
| `/etc/x-ui/` | Данные панели |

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

- Все протоколы настраиваются **напрямую через SQLite** базу панели
- REALITY, Hysteria2, TUIC — на прямых портах (невозможно через Nginx)
- Остальные 6 протоколов — через Nginx на один порт
- Маскировочный сайт — decoy по умолчанию
- IP-диапазоны блокируются через ufw
- IP-сертификаты Let's Encrypt живут ~6 дней и обновляются автоматически
- **Подписка (Subscription)** — включается через настройки панели (SQLite), автоматически настраивает `/sub/` proxy в Nginx на порт 2096
- **pub_host** — переменная домена/IP используется в `externalProxy` stream_settings, чтобы ссылки в подписке содержали реальный хост/порт, а не `localhost`
- **AUTO_ANSWERS** — переменная окружения для бесшумной (non-interactive) установки, скрипт сам отвечает на вопросы
- **Hysteria2/TUIC** — приведены к формату, совместимому с этим форком xray (исправлены ошибки `unknown config id: hysteria2` и `certificate or private key missing`)

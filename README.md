# 🎀 3X-UI Universal Installer

**Автоматический установщик панели 3x-ui с полной настройкой 9 протоколов, Nginx reverse proxy, SSL-сертификатами и защитой.**

<div align="center">

![Installer Logo](https://raw.githubusercontent.com/AvocadoINC-CR/3xui-installer/main/assets/logo.png)

</div>

---

## ✨ Возможности

| Возможность | Описание |
|------------|----------|
| 🚀 **Автоматическая установка** | Полная установка 3x-ui панели одной командой |
| 🌐 **9 протоколов** | REALITY, Hysteria2, XHTTP, VLESS-WS, Trojan-gRPC, VMess-WS, Shadowsocks-WS, TUIC, MTProto-WS |
| 🔄 **Nginx reverse proxy** | Панель скрыта внутри, наружу светится только Nginx на порту 443 |
| 🔒 **SSL сертификаты** | Let's Encrypt (домен/IP) или self-signed (3650 дней) |
| 🎭 **Маскировка сайта** | Декоy-сайт по умолчанию на порту Nginx |
| 🛡 **Блокировка IP** | 12 диапазонов через ufw |
| 👮 **Fail2Ban** | 2 jail-a: SSH и Nginx |
| 🗑 **Полное удаление** | Удаляет панель, конфиги, сертификаты, маску, правила ufw, логи |
| 📜 **Подписка (Subscription)** | Через SQLite, `externalProxy` с реальными хостами |
| ⚡ **AUTO_ANSWERS** | Переменная окружения для бесшумной установки |
| 🔧 **HY2/TUIC fixes** | Исправлены ошибки `unknown config id` и `certificate missing` |

---

## 📋 Требования

- Linux сервер (Ubuntu, Debian, CentOS, Fedora, Arch и др.)
- Root доступ
- Порт 80 открыт (для Let's Encrypt с доменом)
- Домен (опционально, для тривиального SSL) или используйте IP-сертификат
- Минимально 512MB RAM

---

## ⚡ Установка

```bash
sudo bash -c "$(curl -sSfL https://raw.githubusercontent.com/AvocadoINC-CR/3xui-installer/main/3x-ui-installer.sh)"
```

### Процесс установки

Скрипт запускается интерактивно и запрашивает:

1. **Порт панели 3x-ui** (по умолчанию: 2096)
2. **Режим подключения**:
   - 🌐 **Домен + Let's Encrypt** (рекомендуется — надежный SSL)
   - 🏢 **IP + Self-signed** (авто-генерация на 3650 дней для IP-адресов)
   - 🔓 **Без SSL** (только HTTP через Nginx)
3. **Домен** (если выбран режим с доменом)
4. **Порт Nginx** (по умолчанию: 443)

### После установки скрипт покажет:

- 🔐 Логин и пароль от панели (автоматически сгенерированы)
- 📍 URL панели (через `/panel/`)
- 📎 URL подписки (https://IP/sub/ или https://domain/sub/)
- 🔢 Порты всех 9 протоколов
- 💡 Информацию о смене SSH-пароля

---

## 🌐 Протоколы

| Протокол | Тип подключения | Порт / Path |
|----------|----------------|-----------|
| 🟣 **REALITY** | Прямой TCP (XTLS) | Случайный порт 10000-60000 |
| 🟢 **Hysteria2** | Прямой QUIC/UDP | 2443 |
| 🔵 **TUIC** | Прямой QUIC/UDP | 4430 |
| 🟠 **XHTTP** | Через Nginx | path `/xhttp` |
| 🟡 **VLESS-WS** | Через Nginx | path `/vless` |
| 🟠 **Trojan-gRPC** | Через Nginx | service `trojan` |
| 🟣 **VMess-WS** | Через Nginx | path `/vmess` |
| 🟢 **Shadowsocks-WS** | Через Nginx | path `/ss` |
| 🔵 **MTProto-WS** | Через Nginx | path `/mtproto` |

> **Почему 3 протокола идут напрямую, а 6 — через Nginx?**
> - **REALITY** использует XTLS — работает на уровне Xray, Nginx не может проксировать Traffic
> - **Hysteria2** и **TUIC** используют QUIC/UDP протокол — Nginx не умеет работать с QUIC
> - Остальные 6 протоколов (VLESS, Trojan, VMess, Shadowsocks, XHTTP, MTProto) — HTTP-совместимые идут через Nginx на ваш порт

---

## 🗑 Удаление

```bash
sudo 3xui-installer --uninstall
```

### Что удаляет скрипт:

- ✅ Панель 3x-ui
- ✅ Настройки подписки (SQLite)
- ✅ Конфигурационные файлы Nginx
- ✅ SSL-сертификаты (из `/root/cert/`)
- ✅ Маскировочный сайт (`/var/www/3xui-mask/`)
- ✅ Логи установки
- ✅ Правила ufw для портов панели и протоколов
- ✅ Fail2Ban jail'ы и фильтры

### Что **НЕ трогает** скрипт:

- ❌ SSH доступ
- ❌ Другие SSL-сертификаты, установленные вручную
- ❌ Nginx (если был настроен до установки)
- ❌ Fail2Ban (если был настроен до установки)
- ❌ UFW правила, не связанные с 3x-ui

---

## 📁 Конфигурационные файлы

| Файл | Описание |
|------|----------|
| `/etc/nginx/sites-enabled/3xui-main` | Nginx reverse proxy конфиг с поддержкой всех протоколов |
| `/etc/fail2ban/jail.local` | Fail2Ban jail'ы (SSH, Nginx) |
| `/etc/fail2ban/filter.d/nginx-badreq.conf` | Фильтр блокировки вредоносных запросов |
| `/etc/fail2ban/filter.d/nginx-limit-req.conf` | Фильтр rate limiting |
| `/root/cert/ip/` | SSL сертификаты (fullchain.pem + privkey.pem) |
| `/var/www/3xui-mask` | Маскировочный сайт (декоy-сайт) |
| `/etc/x-ui/` | Данные панели (база данных, настройки) |

---

## 🔧 Управление

```bash
# Панель 3x-ui
x-ui

# Nginx
systemctl {start|stop|restart|reload} nginx

# Fail2Ban
fail2ban-client status

# Firewall
ufw status

# Перезапуск x-ui
systemctl restart x-ui
```

---

## 🙏 Благодарности

<div align="center">

| Поддержка | Ссылка |
|----------|--------|
| 🐙 **GitHub** | [AvocadoINC-CR/3xui-installer](https://github.com/AvocadoINC-CR/3xui-installer) |
| 💬 **Discussion** | [GitHub Discussions](https://github.com/AvocadoINC-CR/3xui-installer/discussions) |
| 📦 **Inspiration** | 3X-UI_KIT (v1.2.1) — за идею подписки через API |
| 🛠 **Testing** | Все тестировщики и пользователи проекта |
| 💖 **Спец.** | Пользователям, которые помогают развивать проект |

</div>

---

## 📝 Примечания

- Все протоколы настраиваются **напрямую через SQLite** базу панели
- REALITY, Hysteria2, TUIC — идут на прямых портах (невозможно через Nginx)
- Остальные 6 протоколов — идут через Nginx на один порт
- Маскировочный сайт — decoy по умолчанию (можете заменить свои картинки в `/var/www/3xui-mask/`)
- IP-сертификаты Let's Encrypt живут ~6 дней и обновляются автоматически
- **Подписка (Subscription)** — включается через настройки панели (SQLite), автоматически настраивает `/sub/` proxy в Nginx на порт 2096
- **pub_host** — переменная домена/IP используется в `externalProxy` stream_settings, чтобы ссылки в подписке содержали реальный хост/порт, а не `localhost`
- **AUTO_ANSWERS** — переменная окружения для бесшумной (non-interactive) установки, скрипт сам отвечает на вопросы
- **Hysteria2/TUIC** — приведены к формату, совместимому с этим форком xray (исправлены ошибки `unknown config id: hysteria2` и `certificate or private key missing`)

---

<div align="center">

**✨ Установка завершена! Наслаждайтесь своими 9 протоколами с reales hosts в ссылках! ✨**

</div>
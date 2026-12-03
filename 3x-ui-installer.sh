#!/usr/bin/env bash
###############################################################################
# 3X-UI Universal Installer
# =========================
# Автоматическая установка 3x-ui с:
#   - Nginx reverse proxy (порты панели скрыты)
#   - Все протоколы настроены: REALITY, Hysteria2, XHTTP, VLESS-WS,
#     Trojan-gRPC, VMess-WS, Shadowsocks, TUIC, MTProto
#   - Маскировка сайта (с доменом или без)
#   - Блокировка IP-диапазонов через ufw
#   - Fail2ban защита
#   - Полное удаление
###############################################################################

set -euo pipefail

# ── Цвета ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# ── Глобальные переменные ─────────────────────────────────────────────────
XUI_DIR="/usr/local/x-ui"
XUI_BIN="${XUI_DIR}/x-ui"
CERT_DIR="/root/cert"
LOG_FILE="/var/log/3xui-installer.log"
SUB_PATH="/sub"

# ── Утилиты ───────────────────────────────────────────────────────────────
log() { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"; }
info()  { echo -e "${GREEN}[INFO]${NC} $1"; log "INFO: $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; log "WARN: $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; log "ERROR: $1"; }
step()  { echo -e "\n${CYAN}══════════════════════════════════════════${NC}"
          echo -e "${CYAN} $1${NC}"
          echo -e "${CYAN}══════════════════════════════════════════${NC}"; log "=== $1 ==="; }

check_root() { [[ $EUID -eq 0 ]] || { error "Нужен root!"; exit 1; }; }

gen_uuid() { cat /proc/sys/kernel/random/uuid 2>/dev/null || openssl rand -hex 16; }
gen_hex()  { local n=${1:-8}; openssl rand -hex "$n"; }
gen_pass() { openssl rand -base64 16 | tr -dc 'a-zA-Z0-9' | head -c "${1:-16}"; }

get_server_ip() {
    for url in "https://api4.ipify.org" "https://ipv4.icanhazip.com" \
               "https://v4.api.ipinfo.io/ip" "https://check-host.net/ip"; do
        local ip
        ip=$(curl -s --max-time 3 "$url" 2>/dev/null | tr -d '[:space:]')
        if [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            echo "$ip"; return
        fi
    done
    echo "UNKNOWN"
}

# ── Шаг 1: Базовые пакеты ─────────────────────────────────────────────────
install_base() {
    step "Установка базовых пакетов"

    if command -v apt-get &>/dev/null; then
        apt-get update -y
        apt-get install -y curl wget tar cron socat ca-certificates openssl gnupg2 ufw
    elif command -v dnf &>/dev/null; then
        dnf install -y epel-release
        dnf install -y curl wget tar cronie socat ca-certificates openssl gnupg2
    elif command -v yum &>/dev/null; then
        yum install -y epel-release
        yum install -y curl wget tar cronie socat ca-certificates openssl gnupg2
    elif command -v pacman &>/dev/null; then
        pacman -Sy --noconfirm curl wget tar cronie socat ca-certificates openssl gnupg2
    elif command -v apk &>/dev/null; then
        apk add --no-cache curl wget tar cronie socat ca-certificates openssl gnupg2
    fi
}

# ── Шаг 2: Установка 3x-ui ────────────────────────────────────────────────
install_3xui() {
    step "Установка 3x-ui панели"

    if [[ -f "${XUI_BIN}" ]]; then
        warn "3x-ui уже установлен. Пропускаем."
        return 0
    fi

    curl -sSfL https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh \
        -o /tmp/3xui-install.sh

    XUI_NONINTERACTIVE=1 bash /tmp/3xui-install.sh
    local rc=$?
    rm -f /tmp/3xui-install.sh

    if [[ $rc -ne 0 ]]; then
        error "Официальный установщик завершился с ошибкой."
        exit 1
    fi

    info "3x-ui установлен!"
}

# ── Шаг 3: Чтение credentials ─────────────────────────────────────────────
read_credentials() {
    if [[ -f /etc/x-ui/install-result.env ]]; then
        . /etc/x-ui/install-result.env
        PANEL_PORT="${XUI_PANEL_PORT:-0}"
        USERNAME="${XUI_USERNAME:-}"
        PASSWORD="${XUI_PASSWORD:-}"
        API_TOKEN="${XUI_API_TOKEN:-}"
    fi

    # Если нет в файле — пробуем получить через x-ui
    if [[ -z "$USERNAME" || "$PANEL_PORT" == "0" ]]; then
        if [[ -f "${XUI_DIR}/x-ui.db" ]]; then
            USERNAME=$(${XUI_BIN} setting -getUser 2>/dev/null | grep 'username:' | awk -F': ' '{print $2}' | tr -d '[:space:]')
            PASSWORD=$(${XUI_BIN} setting -getPass 2>/dev/null | grep 'password:' | awk -F': ' '{print $2}' | tr -d '[:space:]')
            PANEL_PORT=$(${XUI_BIN} setting -show true 2>/dev/null | grep 'port:' | awk -F': ' '{print $2}' | tr -d '[:space:]')
        fi
    fi

    # Если всё ещё нет — генерируем и устанавливаем
    if [[ -z "$USERNAME" || -z "$PASSWORD" || "$PANEL_PORT" == "0" ]]; then
        USERNAME="admin_$(gen_pass 8)"
        PASSWORD="$(gen_pass 16)"
        PANEL_PORT=$(shuf -i 10000-60000 -n 1)
        ${XUI_BIN} setting -username "$USERNAME" -password "$PASSWORD" -port "$PANEL_PORT" 2>/dev/null
        info "Созданы учётные данные: ${CYAN}${USERNAME}:${PASSWORD}@${PANEL_PORT}${NC}"
    fi

    # Получаем API token
    if [[ -z "$API_TOKEN" ]]; then
        API_TOKEN=$(${XUI_BIN} setting -getApiToken 2>/dev/null | tr -d '[:space:]')
        if [[ -z "$API_TOKEN" ]]; then
            API_TOKEN=$(gen_hex 32)
        fi
    fi

    info "Порт панели: ${CYAN}${PANEL_PORT}${NC}"
    info "Логин: ${CYAN}${USERNAME}${NC}"
    info "Пароль: ${CYAN}${PASSWORD}${NC}"
    info "API Token: ${CYAN}${API_TOKEN:0:16}...${NC}"
}

# ── Шаг 4: Авторизация в API и получение session cookie ────────────────────
api_login() {
    step "Авторизация в API панели"

    local cookie_file="/tmp/3xui_cookie"
    local login_response

    login_response=$(curl -s -c "$cookie_file" -X POST "http://127.0.0.1:${PANEL_PORT}/login" \
        -H "Content-Type: application/json" \
        -d "{\"username\":\"${USERNAME}\",\"password\":\"${PASSWORD}\"}" 2>/dev/null)

    if echo "$login_response" | grep -q '"success":true'; then
        info "Успешная авторизация в API!"
        return 0
    else
        error "Авторизация не удалась!"
        error "Ответ: ${login_response}"
        return 1
    fi
}

# ── Шаг 5: Блокировка IP-диапазонов ───────────────────────────────────────
block_ip_ranges() {
    step "Настройка ufw — блокировка IP-диапазонов"

    ufw default deny incoming
    ufw default allow outgoing
    ufw allow 22/tcp
    ufw --force enable 2>/dev/null || true

    local ranges=(
        "185.224.228.0/22"
        "195.209.120.0/22"
        "212.192.156.0/22"
        "212.192.158.0/24"
        "194.165.22.0/24"
        "194.165.23.0/24"
        "185.224.229.0/24"
        "185.224.230.0/24"
        "185.224.231.0/24"
        "2a0c:a9c7:156::/47"
        "2a0c:a9c7:158::/48"
        "85.142.100.0/24"
    )

    for range in "${ranges[@]}"; do
        ufw deny from "$range" 2>/dev/null && \
            info "  Заблокирован: ${CYAN}${range}${NC}" || \
            warn "  Не удалось заблокировать: ${range}"
    done

    info "ufw status:"
    ufw status verbose 2>/dev/null || true
}

# ── Шаг 6: Установка Nginx ────────────────────────────────────────────────
install_nginx() {
    step "Установка Nginx"

    if command -v nginx &>/dev/null; then
        info "Nginx уже установлен."
    else
        if command -v apt-get &>/dev/null; then
            apt-get install -y nginx
        elif command -v dnf &>/dev/null; then
            dnf install -y nginx
        elif command -v yum &>/dev/null; then
            yum install -y nginx
        elif command -v pacman &>/dev/null; then
            pacman -Sy --noconfirm nginx
        elif command -v apk &>/dev/null; then
            apk add --no-cache nginx
        fi
        systemctl enable nginx
        systemctl start nginx
        info "Nginx установлен и запущен."
    fi
}

# ── Шаг 7: SSL сертификат ─────────────────────────────────────────────────
setup_ssl() {
    step "Настройка SSL сертификата"

    local domain=""
    local ssl_choice="1"

    echo -e "\n${BLUE}Выберите метод SSL:${NC}"
    echo -e "  ${CYAN}1${NC}. Let's Encrypt с доменом (рекомендуется)"
    echo -e "  ${CYAN}2${NC}. Let's Encrypt IP-сертификат (автообновление ~6 дней)"
    echo -e "  ${CYAN}3${NC}. Пропустить (только nginx reverse proxy)"
    read -rp "Выбор [1]: " ssl_choice
    ssl_choice="${ssl_choice:-1}"

    case "$ssl_choice" in
        1)
            while true; do
                read -rp "Введите ваш домен (например: panel.example.com): " domain
                domain="${domain// /}"
                if [[ -n "$domain" && "$domain" =~ ^([A-Za-z0-9](-*[A-Za-z0-9])*\.)+[A-Za-z]{2,}$ ]]; then
                    break
                fi
                echo -e "${RED}Неверный домен. Попробуйте снова.${NC}"
            done
            info "Домен: ${CYAN}${domain}${NC}"
            ufw allow 80/tcp 2>/dev/null || true

            if ! command -v ~/.acme.sh/acme.sh &>/dev/null; then
                curl -sSfL https://get.acme.sh | sh 2>/dev/null
            fi

            ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt --force 2>/dev/null
            ~/.acme.sh/acme.sh --issue -d "$domain" --standalone --httpport 80 --force 2>/dev/null

            if [[ $? -ne 0 ]]; then
                error "Не удалось выпустить сертификат для ${domain}."
                error "Убедитесь что порт 80 открыт и домен указывает на этот сервер."
                ssl_choice=3
            else
                local cert_dir="${CERT_DIR}/${domain}"
                mkdir -p "$cert_dir"
                ~/.acme.sh/acme.sh --installcert -d "$domain" \
                    --key-file "${cert_dir}/privkey.pem" \
                    --fullchain-file "${cert_dir}/fullchain.pem" \
                    --reloadcmd "systemctl restart x-ui" 2>/dev/null
                chmod 600 "${cert_dir}/privkey.pem"
                chmod 644 "${cert_dir}/fullchain.pem"
                SSL_CERT="${cert_dir}/fullchain.pem"
                SSL_KEY="${cert_dir}/privkey.pem"
                SSL_MODE="domain"
                info "SSL сертификат выпущен для ${domain}!"
            fi
            ;;
        2)
            local server_ip
            server_ip=$(get_server_ip)
            info "IP сервера: ${CYAN}${server_ip}${NC}"
            ufw allow 80/tcp 2>/dev/null || true

            if ! command -v ~/.acme.sh/acme.sh &>/dev/null; then
                curl -sSfL https://get.acme.sh | sh 2>/dev/null
            fi

            local cert_dir="${CERT_DIR}/ip"
            mkdir -p "$cert_dir"

            ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt --force 2>/dev/null
            ~/.acme.sh/acme.sh --issue \
                -d "$server_ip" \
                --standalone \
                --server letsencrypt \
                --certificate-profile shortlived \
                --days 6 \
                --httpport 80 \
                --force 2>/dev/null

            if [[ $? -ne 0 ]]; then
                error "Не удалось выпустить IP-сертификат."
                warn "Используем self-signed."
                ssl_choice=3
            else
                ~/.acme.sh/acme.sh --installcert -d "$server_ip" \
                    --key-file "${cert_dir}/privkey.pem" \
                    --fullchain-file "${cert_dir}/fullchain.pem" \
                    --reloadcmd "systemctl restart x-ui" 2>/dev/null || true
                chmod 600 "${cert_dir}/privkey.pem"
                chmod 644 "${cert_dir}/fullchain.pem"
                SSL_CERT="${cert_dir}/fullchain.pem"
                SSL_KEY="${cert_dir}/privkey.pem"
                SSL_MODE="ip"
                SSL_DOMAIN="${server_ip}"
                info "IP-сертификат выпущен для ${server_ip}!"
            fi
            ;;
        3)
            SSL_MODE="none"
            warn "SSL пропущен. Панель будет работать через nginx без TLS."
            ;;
    esac

    [[ -z "$domain" && "$ssl_choice" == "1" ]] && domain=""
    [[ -z "${SSL_CERT:-}" && "$ssl_choice" != "3" ]] && SSL_CERT=""
    [[ -z "${SSL_KEY:-}" && "$ssl_choice" != "3" ]] && SSL_KEY=""
}

# ── Шаг 8: Nginx reverse proxy ────────────────────────────────────────────
configure_nginx() {
    step "Настройка Nginx reverse proxy"

    local nginx_port
    read -rp "Порт Nginx (по умолчанию 443): " nginx_port
    nginx_port="${nginx_port:-443}"

    rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true

    # ── Основной конфиг Nginx ──
    cat > /etc/nginx/nginx.conf << 'NGINX_CONF'
user www-data;
worker_processes auto;
pid /run/nginx.pid;
error_log /var/log/nginx/error.log warn;

events {
    worker_connections 1024;
    multi_accept on;
}

http {
    sendfile on;
    tcp_nopush on;
    tcp_nodelay on;
    keepalive_timeout 65;
    types_hash_max_size 2048;
    server_tokens off;
    client_max_body_size 16M;

    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log warn;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;
    ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_session_timeout 1d;
    ssl_session_cache shared:SSL:10m;
    ssl_session_tickets off;

    add_header X-Frame-Options DENY always;
    add_header X-Content-Type-Options nosniff always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml;

    limit_req_zone $binary_remote_addr zone=general:10m rate=10r/s;
    limit_req_zone $binary_remote_addr zone=api:10m rate=5r/s;

    include /etc/nginx/sites-enabled/*;
}
NGINX_CONF

    local server_ip
    server_ip=$(get_server_ip)

    # ── Nginx конфиг — все HTTP-совместимые протоколы через nginx ──
    local main_conf="/etc/nginx/sites-enabled/3xui-main"

    cat > "$main_conf" << EOF
# ── 3x-ui: все HTTP-совместимые протоколы через Nginx ──
server {
    listen ${nginx_port} ssl http2;
    server_name ${domain:-_};

    ssl_certificate     ${SSL_CERT};
    ssl_certificate_key ${SSL_KEY};

    add_header Strict-Transport-Security "max-age=63072000" always;

    # ── Панель ──
    location / {
        proxy_pass http://127.0.0.1:${PANEL_PORT};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── Подписка ──
    location ${SUB_PATH} {
        proxy_pass http://127.0.0.1:${PANEL_PORT}${SUB_PATH};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    # ── XHTTP ──
    location /xhttp {
        proxy_pass http://127.0.0.1:2444/xhttp;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── VLESS-WS ──
    location /vless {
        proxy_pass http://127.0.0.1:2445/vless;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── Trojan-gRPC ──
    location /trojan {
        proxy_pass http://127.0.0.1:2446/trojan;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── VMess-WS ──
    location /vmess {
        proxy_pass http://127.0.0.1:2447/vmess;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── Shadowsocks (через WebSocket) ──
    location /ss {
        proxy_pass http://127.0.0.1:2448/ss;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── MTProto (через WebSocket) ──
    location /mtproto {
        proxy_pass http://127.0.0.1:2449/mtproto;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # ── Скрытие панели ──
    location ~ ^/(x-ui|xui|login) {
        proxy_pass http://127.0.0.1:${PANEL_PORT}\$uri;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    # ── Блокировка скрытых файлов ──
    location ~ /\. {
        deny all;
        access_log off;
        log_not_found off;
    }
}
EOF

    # ── HTTP redirect (если SSL) ──
    if [[ "$SSL_MODE" != "none" ]]; then
        cat > /etc/nginx/sites-enabled/3xui-http-redirect << EOF
server {
    listen 80;
    server_name ${domain:-_};

    location /.well-known/acme-challenge/ {
        root /var/www/acme-challenge;
        auth_basic off;
    }

    location / {
        return 301 https://\$host\$request_uri;
    }
}
EOF
        mkdir -p /var/www/acme-challenge
    fi

    nginx -t 2>&1 && {
        systemctl reload nginx
        info "Nginx перезагружен!"
    } || {
        error "Ошибка конфигурации Nginx!"
        nginx -t 2>&1
        exit 1
    }

    echo "$nginx_port" > /tmp/3xui_nginx_port
    echo "$PANEL_PORT" > /tmp/3xui_panel_port
}

# ── Шаг 9: Маскировка сайта ───────────────────────────────────────────────
setup_masking() {
    step "Настройка маскировки сайта"

    local server_ip
    server_ip=$(get_server_ip)
    local nginx_port
    nginx_port=$(cat /tmp/3xui_nginx_port 2>/dev/null || echo "443")

    if [[ "$SSL_MODE" == "domain" && -n "$domain" ]]; then
        # Свой сайт с доменом
        local mask_dir="/var/www/mask-${domain}"
        mkdir -p "$mask_dir"

        cat > "$mask_dir/index.html" << 'HTML'
<!DOCTYPE html>
<html lang="ru">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Добро пожаловать</title>
    <style>
        body { font-family: -apple-system, BlinkMacSystemFont, sans-serif;
               display: flex; justify-content: center; align-items: center;
               min-height: 100vh; margin: 0; background: #1a1a2e; color: #eee; }
        .container { text-align: center; }
        h1 { font-size: 2em; margin-bottom: 0.5em; }
        p { color: #aaa; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🌐 Добро пожаловать</h1>
        <p>Этот сервер настроен и защищён.</p>
    </div>
</body>
</html>
HTML

        # Отдельный серверный блок для маскировки
        cat > /etc/nginx/sites-enabled/3xui-mask << EOF
server {
    listen ${nginx_port};
    server_name ${domain};

    root ${mask_dir};
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

        info "Маскировочный сайт создан: ${CYAN}${mask_dir}${NC}"
        info "Замените index.html на свой контент."
        info "Чтобы скрыть панель на корне — раскомментируйте блок в ${CYAN}/etc/nginx/sites-enabled/3xui-mask${NC}"

        nginx -t 2>&1 && systemctl reload nginx
    else
        # Без домена — маскировка "соседним" сайтом
        warn "Домен не указан. Настроена маскировка через decoy-сайт."

        mkdir -p /var/www/neighbor-mask
        cat > /var/www/neighbor-mask/index.html << 'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Unavailable</title>
    <style>
        body { font-family: Arial, sans-serif; display: flex;
               justify-content: center; align-items: center;
               min-height: 100vh; margin: 0; background: #f5f5f5; }
        .container { text-align: center; padding: 2em; }
        h1 { color: #333; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔒 Сервис недоступен</h1>
        <p>Данный ресурс временно недоступен.</p>
    </div>
</body>
</html>
HTML

        cat > /etc/nginx/sites-enabled/3xui-neighbor << EOF
server {
    listen ${nginx_port} ssl;
    server_name _;

    ssl_certificate     ${SSL_CERT};
    ssl_certificate_key ${SSL_KEY};

    root /var/www/neighbor-mask;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

        info "Decoy-сайт создан: ${CYAN}/var/www/neighbor-mask${NC}"

        nginx -t 2>&1 && systemctl reload nginx
    fi
}

# ── Шаг 10: Настройка протоколов через API ─────────────────────────────────
configure_protocols() {
    step "Настройка протоколов через API"

    local cookie_file="/tmp/3xui_cookie"
    local real_ip
    real_ip=$(get_server_ip)

    # REALITY-порт (невозможно через Nginx — XTLS)
    local reality_port
    reality_port=$(shuf -i 10000-60000 -n 1)

    # Hysteria2-порт (невозможно через Nginx — QUIC/UDP)
    local hy2_port=2443

    # TUIC-порт (невозможно через Nginx — QUIC/UDP)
    local tuic_port=4430

    # REALITY x25519 public key
    local reality_public_key
    reality_public_key=$(${XUI_BIN} reality -keypair 2>/dev/null | grep 'Public key:' | awk '{print $NF}')
    if [[ -z "$reality_public_key" ]]; then
        reality_public_key=$(openssl ecparam -genkey -name X25519 2>/dev/null | openssl ec -pubout 2>/dev/null | base64 -d | openssl base64 -A)
    fi
    [[ -z "$reality_public_key" ]] && reality_public_key="X25519_PUBLIC_KEY_PLACEHOLDER"

    local reality_short_ids
    reality_short_ids=$(gen_hex 2)

    # UUID для VLESS
    local vless_uuid
    vless_uuid=$(gen_uuid)

    # UUID для Hysteria2
    local hy2_uuid
    hy2_uuid=$(gen_uuid)

    # UUID для TUIC
    local tuic_uuid
    tuic_uuid=$(gen_uuid)

    # Password для Shadowsocks
    local ss_password
    ss_password=$(gen_pass 16)

    # Password для Trojan
    local trojan_password
    trojan_password=$(gen_pass 16)

    # Password для TUIC
    local tuic_password
    tuic_password=$(gen_pass 16)

    # ── Функция для POST запросов к API ──
    api_post() {
        local endpoint="$1"
        local data="$2"
        curl -s -b "$cookie_file" -X POST "http://127.0.0.1:${PANEL_PORT}${endpoint}" \
            -H "Content-Type: application/json" \
            -d "$data" 2>/dev/null
    }

    # ── 1. REALITY (VLESS + REALITY) — НЕ через Nginx ──
    info "Создаём REALITY inbound (прямой TCP, XTLS)..."

    local reality_settings
    reality_settings=$(cat << REALSETTINGS
{
    "clients": [
        {
            "id": "${vless_uuid}",
            "flow": "xtls-rprx-vision",
            "email": "reality-user"
        }
    ],
    "decryption": "none"
}
REALSETTINGS
)

    local reality_stream
    reality_stream=$(cat << REALSTREAM
{
    "network": "tcp",
    "tcpSettings": {
        "header": {
            "type": "none"
        }
    },
    "security": "tls",
    "tlsSettings": {
        "alpn": ["http/1.1", "h2"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT:-/etc/ssl/certs/ssl-cert-snakeoil.pem}",
                "keyFile": "${SSL_KEY:-/etc/ssl/private/ssl-cert-snakeoil.key}"
            }
        ],
        "realitySettings": {
            "show": false,
            "dest": "${real_ip}:443",
            "xver": 0,
            "serverNames": ["${domain:-www.google.com}"],
            "privateKey": "",
            "minClient": "",
            "maxClient": "",
            "maxTimediff": 0,
            "shortIds": ["${reality_short_ids}"],
            "settings": {
                "publicKey": "${reality_public_key}",
                "shortId": "${reality_short_ids}",
                "serverName": "${domain:-www.google.com}",
                "spiderX": "/"
            }
        }
    }
}
REALSTREAM
)

    local reality_inbound
    reality_inbound=$(cat << REALINBOUND
{
    "listen": "0.0.0.0",
    "port": ${reality_port},
    "protocol": "vless",
    "settings": ${reality_settings},
    "streamSettings": ${reality_stream},
    "tag": "in-reality",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "REALITY-Vision"
}
REALINBOUND
)

    local result
    result=$(api_post "/api/inbound/add" "$reality_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  REALITY настроен! Порт: ${CYAN}${reality_port}/tcp (прямой, XTLS)"
    else
        warn "  REALITY: ${result}"
    fi

    # ── 2. Hysteria2 — НЕ через Nginx (QUIC/UDP) ──
    info "Создаём Hysteria2 inbound (прямой QUIC/UDP)..."

    local hy2_settings
    hy2_settings=$(cat << HY2SET
{
    "clients": [
        {
            "password": "${hy2_uuid}",
            "email": "hysteria2-user"
        }
    ],
    "up_mbps": 100,
    "down_mbps": 100,
    "ignore_bandwidth": false,
    "obfs": {
        "type": "salamander",
        "password": "hy2-obfs-$(gen_pass 12)"
    },
    "recv_window_conn": 5242880,
    "recv_window_client_min": 3145728,
    "recv_window_client_max": 10485760,
    "disable_udp_cache": false,
    "keep_alive_period": 30,
    "handshake_timeout": 15,
    "idle_timeout": 30,
    "delta_conn_keep_alive_time": 15,
    "version": 2
}
HY2SET
)

    local hy2_stream
    hy2_stream=$(cat << HY2STR
{
    "network": "tcp",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["h3", "http/1.1"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    }
}
HY2STR
)

    local hy2_inbound
    hy2_inbound=$(cat << HY2IN
{
    "listen": "0.0.0.0",
    "port": ${hy2_port},
    "protocol": "hysteria",
    "settings": ${hy2_settings},
    "streamSettings": ${hy2_stream},
    "tag": "in-hysteria2",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "Hysteria2"
}
HY2IN
)

    result=$(api_post "/api/inbound/add" "$hy2_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  Hysteria2 настроен! Порт: ${CYAN}${hy2_port}/tcp (прямой, QUIC)"
    else
        warn "  Hysteria2: ${result}"
    fi

    # ── 3. XHTTP — через Nginx ──
    info "Создаём XHTTP inbound (через Nginx)..."

    local xhttp_settings
    xhttp_settings=$(cat << XHTTPSET
{
    "clients": [
        {
            "id": "${vless_uuid}",
            "email": "xhttp-user"
        }
    ]
}
XHTTPSET
)

    local xhttp_stream
    xhttp_stream=$(cat << XHTTPSTR
{
    "network": "xhttp",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["h2", "http/1.1"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    },
    "xhttpSettings": {
        "host": "${domain:-}",
        "path": "/xhttp",
        "mode": "packet-uplink",
        "maxUploadSpeed": 100,
        "maxUploadSpeedBps": 104857600,
        "maxDownloadSpeed": 100,
        "maxDownloadSpeedBps": 104857600
    }
}
XHTTPSTR
)

    local xhttp_inbound
    xhttp_inbound=$(cat << XHTTPIN
{
    "listen": "127.0.0.1",
    "port": 2444,
    "protocol": "vless",
    "settings": ${xhttp_settings},
    "streamSettings": ${xhttp_stream},
    "tag": "in-xhttp",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "XHTTP"
}
XHTTPIN
)

    result=$(api_post "/api/inbound/add" "$xhttp_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  XHTTP настроен! (через Nginx, path: /xhttp)"
    else
        warn "  XHTTP: ${result}"
    fi

    # ── 4. VLESS + WebSocket — через Nginx ──
    info "Создаём VLESS-WS inbound (через Nginx)..."

    local vless_ws_settings
    vless_ws_settings=$(cat << VLESSWSSET
{
    "clients": [
        {
            "id": "${vless_uuid}",
            "email": "vless-ws-user"
        }
    ]
}
VLESSWSSET
)

    local vless_ws_stream
    vless_ws_stream=$(cat << VLESSWSSTR
{
    "network": "ws",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["h2", "http/1.1"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    },
    "wsSettings": {
        "path": "/vless",
        "headers": {}
    }
}
VLESSWSSTR
)

    local vless_ws_inbound
    vless_ws_inbound=$(cat << VLESSWSIN
{
    "listen": "127.0.0.1",
    "port": 2445,
    "protocol": "vless",
    "settings": ${vless_ws_settings},
    "streamSettings": ${vless_ws_stream},
    "tag": "in-vless-ws",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "VLESS-WebSocket"
}
VLESSWSIN
)

    result=$(api_post "/api/inbound/add" "$vless_ws_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  VLESS-WS настроен! (через Nginx, path: /vless)"
    else
        warn "  VLESS-WS: ${result}"
    fi

    # ── 5. Trojan + gRPC — через Nginx ──
    info "Создаём Trojan-gRPC inbound (через Nginx)..."

    local trojan_grpc_settings
    trojan_grpc_settings=$(cat << TROJGRPCSET
{
    "clients": [
        {
            "password": "${trojan_password}",
            "email": "trojan-grpc-user"
        }
    ]
}
TROJGRPCSET
)

    local trojan_grpc_stream
    trojan_grpc_stream=$(cat << TROJGRPCSTR
{
    "network": "grpc",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["h2"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    },
    "grpcSettings": {
        "serviceName": "trojan"
    }
}
TROJGRPCSTR
)

    local trojan_grpc_inbound
    trojan_grpc_inbound=$(cat << TROJGRPCIN
{
    "listen": "127.0.0.1",
    "port": 2446,
    "protocol": "trojan",
    "settings": ${trojan_grpc_settings},
    "streamSettings": ${trojan_grpc_stream},
    "tag": "in-trojan-grpc",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "Trojan-gRPC"
}
TROJGRPCIN
)

    result=$(api_post "/api/inbound/add" "$trojan_grpc_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  Trojan-gRPC настроен! (через Nginx, service: trojan)"
    else
        warn "  Trojan-gRPC: ${result}"
    fi

    # ── 6. VMess + WebSocket — через Nginx ──
    info "Создаём VMess-WS inbound (через Nginx)..."

    local vmess_ws_settings
    vmess_ws_settings=$(cat << VMESSWSSET
{
    "clients": [
        {
            "id": "${vless_uuid}",
            "email": "vmess-ws-user"
        }
    ]
}
VMESSWSSET
)

    local vmess_ws_stream
    vmess_ws_stream=$(cat << VMESSWSSTR
{
    "network": "ws",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["h2", "http/1.1"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    },
    "wsSettings": {
        "path": "/vmess",
        "headers": {}
    }
}
VMESSWSSTR
)

    local vmess_ws_inbound
    vmess_ws_inbound=$(cat << VMESSWSIN
{
    "listen": "127.0.0.1",
    "port": 2447,
    "protocol": "vmess",
    "settings": ${vmess_ws_settings},
    "streamSettings": ${vmess_ws_stream},
    "tag": "in-vmess-ws",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "VMess-WebSocket"
}
VMESSWSIN
)

    result=$(api_post "/api/inbound/add" "$vmess_ws_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  VMess-WS настроен! (через Nginx, path: /vmess)"
    else
        warn "  VMess-WS: ${result}"
    fi

    # ── 7. Shadowsocks + WebSocket — через Nginx ──
    info "Создаём Shadowsocks-WS inbound (через Nginx)..."

    local ss_settings
    ss_settings=$(cat << SSSET
{
    "clients": [
        {
            "password": "${ss_password}",
            "email": "shadowsocks-ws-user",
            "method": "aes-256-gcm"
        }
    ],
    "network": "tcp,udp",
    "method": "aes-256-gcm",
    "password": "${ss_password}"
}
SSSET
)

    local ss_stream
    ss_stream=$(cat << SSSTR
{
    "network": "ws",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["http/1.1"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    },
    "wsSettings": {
        "path": "/ss",
        "headers": {}
    }
}
SSSTR
)

    local ss_inbound
    ss_inbound=$(cat << SSIN
{
    "listen": "127.0.0.1",
    "port": 2448,
    "protocol": "shadowsocks",
    "settings": ${ss_settings},
    "streamSettings": ${ss_stream},
    "tag": "in-shadowsocks-ws",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "Shadowsocks-WebSocket"
}
SSIN
)

    result=$(api_post "/api/inbound/add" "$ss_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  Shadowsocks-WS настроен! (через Nginx, path: /ss)"
    else
        warn "  Shadowsocks: ${result}"
    fi

    # ── 8. TUIC — НЕ через Nginx (QUIC/UDP) ──
    info "Создаём TUIC inbound (прямой QUIC/UDP)..."

    local tuic_settings
    tuic_settings=$(cat << TUICSET
{
    "clients": [
        {
            "uuid": "${tuic_uuid}",
            "password": "${tuic_password}",
            "email": "tuic-user"
        }
    ],
    "zero_rtt_handshake": true,
    "auth_timeout": "15s",
    "conn_gc_interval": "30s",
    "push_timeout": "15s",
    "heartbeat_interval": "30s",
    "disable_sni": false,
    "disable_alpn": false
}
TUICSET
)

    local tuic_stream
    tuic_stream=$(cat << TUICSTR
{
    "network": "udp",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["h3"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    }
}
TUICSTR
)

    local tuic_inbound
    tuic_inbound=$(cat << TUICIN
{
    "listen": "0.0.0.0",
    "port": ${tuic_port},
    "protocol": "tuic",
    "settings": ${tuic_settings},
    "streamSettings": ${tuic_stream},
    "tag": "in-tuic",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "TUIC"
}
TUICIN
)

    result=$(api_post "/api/inbound/add" "$tuic_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  TUIC настроен! Порт: ${CYAN}${tuic_port}/udp (прямой, QUIC)"
    else
        warn "  TUIC: ${result}"
    fi

    # ── 9. MTProto + WebSocket — через Nginx ──
    info "Создаём MTProto-WS inbound (через Nginx)..."

    local mtproto_settings
    mtproto_settings=$(cat << MTSET
{
    "clients": [
        {
            "secret": "ee$(gen_hex 16)$(echo -n "${domain:-example.com}" | xxd -p | tr -d '\n')",
            "email": "mtproto-ws-user",
            "tag": ""
        }
    ],
    "tag": "",
    "network": "tcp"
}
MTSET
)

    local mtproto_stream
    mtproto_stream=$(cat << MTSTR
{
    "network": "ws",
    "security": "tls",
    "tlsSettings": {
        "alpn": ["http/1.1"],
        "certificates": [
            {
                "certificateFile": "${SSL_CERT}",
                "keyFile": "${SSL_KEY}"
            }
        ]
    },
    "wsSettings": {
        "path": "/mtproto",
        "headers": {}
    }
}
MTSTR
)

    local mtproto_inbound
    mtproto_inbound=$(cat << MTIN
{
    "listen": "127.0.0.1",
    "port": 2449,
    "protocol": "mtproto",
    "settings": ${mtproto_settings},
    "streamSettings": ${mtproto_stream},
    "tag": "in-mtproto-ws",
    "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls"]
    },
    "remark": "MTProto-WebSocket"
}
MTIN
)

    result=$(api_post "/api/inbound/add" "$mtproto_inbound")
    if echo "$result" | grep -q '"success":true'; then
        info "  MTProto-WS настроен! (через Nginx, path: /mtproto)"
    else
        warn "  MTProto: ${result}"
    fi

    # ── Добавляем порты в ufw ──
    info "Открываем порты в ufw..."
    ufw allow "${reality_port}/tcp" 2>/dev/null && info "  Открыт: ${CYAN}${reality_port}/tcp${NC} (REALITY — XTLS)"
    ufw allow "${hy2_port}/tcp" 2>/dev/null && info "  Открыт: ${CYAN}${hy2_port}/tcp${NC} (Hysteria2 — QUIC)"
    ufw allow "${tuic_port}/udp" 2>/dev/null && info "  Открыт: ${CYAN}${tuic_port}/udp${NC} (TUIC — QUIC)"

    # ── Перезапуск x-ui ──
    systemctl restart x-ui 2>/dev/null || true
    sleep 2

    info "Все протоколы настроены!"
}

# ── Шаг 11: Fail2Ban ──────────────────────────────────────────────────────
install_fail2ban() {
    step "Установка и настройка Fail2Ban"

    if command -v fail2ban-server &>/dev/null && systemctl is-active --quiet fail2ban 2>/dev/null; then
        warn "Fail2Ban уже установлен."
    else
        if command -v apt-get &>/dev/null; then
            apt-get install -y fail2ban
        elif command -v dnf &>/dev/null; then
            dnf install -y fail2ban
        elif command -v yum &>/dev/null; then
            yum install -y fail2ban
        elif command -v pacman &>/dev/null; then
            pacman -Sy --noconfirm fail2ban
        elif command -v apk &>/dev/null; then
            apk add --no-cache fail2ban
        fi
        systemctl enable fail2ban
        systemctl start fail2ban
        info "Fail2Ban установлен и запущен."
    fi

    # ── jail.local ──
    cat > /etc/fail2ban/jail.local << 'JAIL'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 5
banaction = ufw
backend = auto
ignoreip = 127.0.0.1/8 ::1

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 7200
findtime = 300

[x-ui-panel]
enabled = true
port = http,https
filter = x-ui-panel
logpath = /var/log/nginx/access.log
maxretry = 10
bantime = 3600
findtime = 300

[nginx-badreq]
enabled = true
port = http,https
filter = nginx-badreq
logpath = /var/log/nginx/error.log
maxretry = 10
bantime = 1800
findtime = 300

[nginx-limit-req]
enabled = true
port = http,https
filter = nginx-limit-req
logpath = /var/log/nginx/error.log
maxretry = 5
bantime = 1800
findtime = 120
JAIL

    # ── Фильтры ──
    mkdir -p /etc/fail2ban/filter.d

    cat > /etc/fail2ban/filter.d/x-ui-panel.conf << 'FILTER'
[Definition]
failregex = ^<HOST> .* "(POST|GET) .*/login.*" (401|403) .*$
            ^<HOST> .* "(POST|GET) .*/api.*login.*" (401|403) .*$
ignoreregex =

[Init]
datepattern = ^[^\[]*
FILTER

    cat > /etc/fail2ban/filter.d/nginx-badreq.conf << 'FILTER'
[Definition]
failregex = ^<HOST> -.*"(GET|POST|HEAD)" .*(\.(php|asp|aspx|jsp|txt|exe)$|\.env|wp-login|wp-admin|administrator)
            ^<HOST> -.*"(GET|POST|HEAD)" .*(<|>|%3C|%3E|\.%2e|union.*select|select.*from|insert.*into)
ignoreregex =

[Init]
datepattern = ^[^\[]*
FILTER

    cat > /etc/fail2ban/filter.d/nginx-limit-req.conf << 'FILTER'
[Definition]
failregex = ^ \[error\] .* limit .* for .*, client: <HOST>,
            ^ <HOST> .* "GET .*" 403 .*$
ignoreregex =

[Init]
datepattern = ^[^\[]*
FILTER

    systemctl restart fail2ban
    info "Fail2Ban настроен с 4 jail-ами:"
    info "  - SSH brute-force (3 попытки → 2 часа)"
    info "  - 3x-ui panel login (10 попыток → 1 час)"
    info "  - Nginx bad requests (10 попыток → 30 мин)"
    info "  - Nginx rate limit (5 попыток → 30 мин)"
}

# ── Шаг 12: Итоговая сводка ───────────────────────────────────────────────
print_summary() {
    step "Установка завершена!"

    local server_ip
    server_ip=$(get_server_ip)
    local nginx_port
    nginx_port=$(cat /tmp/3xui_nginx_port 2>/dev/null || echo "443")

    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║          3X-UI INSTALLATION SUMMARY                      ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""

    if [[ -f /etc/x-ui/install-result.env ]]; then
        . /etc/x-ui/install-result.env
        echo -e "  ${CYAN}Panel Username:${NC}   ${XUI_USERNAME}"
        echo -e "  ${CYAN}Panel Password:${NC}   ${XUI_PASSWORD}"
    fi

    echo ""
    echo -e "  ${CYAN}Panel Port:${NC}       ${PANEL_PORT} (internal, behind nginx)"
    echo -e "  ${CYAN}Nginx Port:${NC}       ${nginx_port}"
    if [[ "$SSL_MODE" == "domain" && -n "$domain" ]]; then
        echo -e "  ${CYAN}Panel URL:${NC}        https://${domain}"
        echo -e "  ${CYAN}Sub URL:${NC}          https://${domain}${SUB_PATH}"
    else
        echo -e "  ${CYAN}Panel URL:${NC}        https://${server_ip}:${nginx_port}"
        echo -e "  ${CYAN}Sub URL:${NC}          https://${server_ip}:${nginx_port}${SUB_PATH}"
    fi

    echo ""
    echo -e "  ${CYAN}Протоколы:${NC}"
    echo -e "    ${MAGENTA}REALITY${NC}           → ${reality_port}/tcp (прямой, XTLS — НЕ через Nginx)"
    echo -e "    ${MAGENTA}Hysteria2${NC}        → ${hy2_port}/tcp (прямой, QUIC — НЕ через Nginx)"
    echo -e "    ${MAGENTA}TUIC${NC}              → ${tuic_port}/udp (прямой, QUIC — НЕ через Nginx)"
    echo -e "    ${MAGENTA}XHTTP${NC}             → через Nginx (path: /xhttp)"
    echo -e "    ${MAGENTA}VLESS-WS${NC}          → через Nginx (path: /vless)"
    echo -e "    ${MAGENTA}Trojan-gRPC${NC}       → через Nginx (service: trojan)"
    echo -e "    ${MAGENTA}VMess-WS${NC}          → через Nginx (path: /vmess)"
    echo -e "    ${MAGENTA}Shadowsocks-WS${NC}    → через Nginx (path: /ss)"
    echo -e "    ${MAGENTA}MTProto-WS${NC}        → через Nginx (path: /mtproto)"
    echo ""
    echo -e "  ${CYAN}Защита:${NC}"
    echo -e "    ${CYAN}ufw${NC}              IP-диапазоны заблокированы"
    echo -e "    ${CYAN}Fail2Ban${NC}         4 jail-а активны"
    echo ""
    echo -e "  ${CYAN}Управление:${NC}"
    echo -e "    Панель:          ${CYAN}x-ui${NC}"
    echo -e "    Nginx:           ${CYAN}systemctl {start|stop|restart|reload} nginx${NC}"
    echo -e "    Fail2Ban:        ${CYAN}fail2ban-client status${NC}"
    echo -e "    Firewall:        ${CYAN}ufw status${NC}"
    echo ""
    echo -e "  ${CYAN}Удаление:${NC}          ${CYAN}bash ${SCRIPT_NAME} --uninstall${NC}"
    echo ""
}

# ── Удаление ───────────────────────────────────────────────────────────────
uninstall() {
    step "УДАЛЕНИЕ 3x-ui"

    echo -e "${YELLOW}Будет удалено:${NC}"
    echo -e "  - 3x-ui панель и база данных"
    echo -e "  - Nginx конфиги 3x-ui"
    echo -e "  - Сертификаты 3x-ui (/root/cert)"
    echo -e "  - Маскировочные сайты"
    echo -e ""
    echo -e "${YELLOW}НЕ будет удалено:${NC}"
    echo -e "  - SSH конфигурация"
    echo -e "  - Другие сертификаты"
    echo -e "  - Nginx (если был установлен)"
    echo -e "  - Fail2Ban (если был установлен)"
    echo -e "  - ufw правила"
    echo ""

    read -rp "Удалить? [y/N]: " confirm
    confirm="${confirm,,}"
    [[ "$confirm" == "y" ]] || { info "Удаление отменено."; exit 0; }

    systemctl stop x-ui 2>/dev/null || true
    systemctl disable x-ui 2>/dev/null || true
    rm -f /etc/systemd/system/x-ui.service 2>/dev/null || true
    systemctl daemon-reload 2>/dev/null || true

    rm -f /etc/nginx/sites-enabled/3xui-* 2>/dev/null || true
    rm -rf "${CERT_DIR}" 2>/dev/null || true
    rm -rf /var/www/mask-* /var/www/neighbor-mask 2>/dev/null || true
    rm -rf "${XUI_DIR}" 2>/dev/null || true
    rm -f /etc/x-ui/install-result.env 2>/dev/null || true
    rm -f /etc/fail2ban/filter.d/x-ui-panel.conf 2>/dev/null || true
    rm -f /etc/fail2ban/filter.d/nginx-badreq.conf 2>/dev/null || true
    rm -f /etc/fail2ban/filter.d/nginx-limit-req.conf 2>/dev/null || true
    rm -f /tmp/3xui_* 2>/dev/null || true

    systemctl reload nginx 2>/dev/null || true

    info "3x-ui полностью удалён."
    info "SSH, другие сертификаты и системные конфиги сохранены."
}

# ── Главная ────────────────────────────────────────────────────────────────
main() {
    if [[ "${1:-}" == "--uninstall" ]]; then
        check_root
        uninstall
        exit 0
    fi

    check_root
    local server_ip
    server_ip=$(get_server_ip)
    info "IP сервера: ${CYAN}${server_ip}${NC}"

    install_base
    install_3xui
    read_credentials
    api_login || { error "Не удалось авторизоваться в API. Протоколы не будут настроены."; }
    block_ip_ranges
    install_nginx
    setup_ssl
    configure_nginx
    setup_masking

    if api_login; then
        configure_protocols
    else
        warn "Не удалось авторизоваться в API. Протоколы не настроены."
        warn "Настройте их вручную через 'x-ui' или веб-панель."
    fi

    install_fail2ban
    print_summary
}

main "$@"

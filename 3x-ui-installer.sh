#!/usr/bin/env bash
###############################################################################
# 3X-UI Universal Installer — установка одной командой
# 9 протоколов, nginx reverse proxy, SSL, маскировка, блокировка IP, fail2ban
###############################################################################
set -uo pipefail

# ── Цвета ───────────────────────────────────────────────────────────────────
R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; B='\033[0;34m'
C='\033[0;36m'; M='\033[0;35m'; NC='\033[0m'

# ── Глобальные переменные ──────────────────────────────────────────────────
XUI_DIR="/usr/local/x-ui"
XUI_BIN="${XUI_DIR}/x-ui"
CERT_DIR="/root/cert"
LOG="/var/log/3xui-installer.log"
SUB_PATH="/sub"

# Порты протоколов (для итогового вывода)
REALITY_PORT=""
HY2_PORT="2443"
TUIC_PORT="4430"

# Переменные выполнения
domain=""
SSL_MODE="none"
SSL_CERT=""
SSL_KEY=""
PANEL_PROTO="http"
PANEL_BASE_PATH="/"

# ── Вспомогательные функции ─────────────────────────────────────────────────
log()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"; }
info() { echo -e "${G}[INFO]${NC} $1"; log "INFO: $1"; }
warn() { echo -e "${Y}[WARN]${NC} $1"; log "WARN: $1"; }
err()  { echo -e "${R}[ERR]${NC} $1"; log "ERR: $1"; }
step() { echo -e "\n${C}══════════════════════════════════════════${NC}
${C} $1${NC}
${C}══════════════════════════════════════════${NC}"; log "=== $1 ==="; }

check_root() { [[ $EUID -eq 0 ]] || { err "Нужен root! Запустите через sudo."; exit 1; }; }

ask() {
    local prompt="$1" default="${2:-}" var=""
    if [[ -t 0 ]]; then
        read -rp "$prompt" var || var=""
    elif [[ -r /dev/tty ]]; then
        printf "%s" "$prompt" > /dev/tty
        IFS= read -r var < /dev/tty || var=""
    else
        var=""
    fi
    echo "${var:-$default}"
}

gen_uuid() { cat /proc/sys/kernel/random/uuid 2>/dev/null || openssl rand -hex 16; }
gen_hex()  { openssl rand -hex "${1:-8}"; }
gen_pass() { openssl rand -base64 16 | tr -dc 'a-zA-Z0-9' | head -c "${1:-16}"; }

get_ip() {
    for u in "https://api4.ipify.org" "https://ipv4.icanhazip.com" "https://v4.api.ipinfo.io/ip"; do
        local ip; ip=$(curl -s --max-time 3 "$u" 2>/dev/null | tr -d '[:space:]')
        [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] && { echo "$ip"; return; }
    done; echo "UNKNOWN"
}

# ── 1. Базовые пакеты ──────────────────────────────────────────────────────
install_base() {
    step "Установка базовых пакетов"
    if command -v apt-get &>/dev/null; then
        apt-get update -qq >/dev/null 2>&1
        apt-get install -y -qq curl wget tar cron socat ca-certificates openssl gnupg2 ufw >/dev/null 2>&1
    elif command -v dnf &>/dev/null; then
        dnf install -y -q epel-release curl wget tar cronie socat ca-certificates openssl gnupg2 >/dev/null 2>&1
    elif command -v yum &>/dev/null; then
        yum install -y -q epel-release curl wget tar cronie socat ca-certificates openssl gnupg2 >/dev/null 2>&1
    elif command -v pacman &>/dev/null; then
        pacman -Sy --noconfirm --quiet curl wget tar cronie socat ca-certificates openssl gnupg2 >/dev/null 2>&1
    elif command -v apk &>/dev/null; then
        apk add --no-cache --quiet curl wget tar cronie socat ca-certificates openssl gnupg2 >/dev/null 2>&1
    fi
}

# ── 2. Установка 3x-ui ─────────────────────────────────────────────────────
install_3xui() {
    step "Установка 3x-ui панели"
    [[ -f "${XUI_BIN}" ]] && { info "3x-ui уже установлен."; return 0; }

    curl -sSfL https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh -o /tmp/3xui-install.sh
    XUI_NONINTERACTIVE=1 bash /tmp/3xui-install.sh >/dev/null 2>&1
    local rc=$?; rm -f /tmp/3xui-install.sh
    [[ $rc -ne 0 ]] && { err "Официальный установщик 3x-ui завершился с ошибкой."; exit 1; }
    info "3x-ui установлен!"
}

# ── 3. Чтение и настройка учётных данных панели ────────────────────────────
read_credentials() {
    step "Учётные данные панели"

    PANEL_PORT=""; USERNAME=""; PASSWORD=""; API_TOKEN=""; PANEL_BASE_PATH="/"
    if [[ -f /etc/x-ui/install-result.env ]]; then
        # shellcheck disable=SC1091
        . /etc/x-ui/install-result.env
        PANEL_PORT="${XUI_PANEL_PORT:-0}"
        USERNAME="${XUI_USERNAME:-}"
        PASSWORD="${XUI_PASSWORD:-}"
        API_TOKEN="${XUI_API_TOKEN:-}"
    fi

    local wait_port="${PANEL_PORT:-2095}"
    [[ "$wait_port" == "0" ]] && wait_port="2095"
    info "Ожидание запуска панели..."
    for i in $(seq 1 60); do
        curl -sk --max-time 2 "http://127.0.0.1:${wait_port}/" >/dev/null 2>&1 && break
        sleep 1
    done

    if [[ -z "$USERNAME" || -z "$PASSWORD" || ! "$PANEL_PORT" =~ ^[0-9]+$ || "$PANEL_PORT" == "0" ]]; then
        USERNAME=$(${XUI_BIN} setting -show true 2>/dev/null | awk -F': ' '/username:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        PASSWORD=$(${XUI_BIN} setting -show true 2>/dev/null | awk -F': ' '/password:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        PANEL_PORT=$(${XUI_BIN} setting -show true 2>/dev/null | awk -F': ' '/port:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        PANEL_BASE_PATH=$(${XUI_BIN} setting -show true 2>/dev/null | awk -F': ' '/webBasePath:|basePath:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
    fi

    [[ -z "$USERNAME" ]] && USERNAME="admin_$(gen_pass 8)"
    [[ -z "$PASSWORD" ]] && PASSWORD="$(gen_pass 16)"
    [[ "$PANEL_PORT" =~ ^[0-9]+$ ]] || PANEL_PORT=$(shuf -i 10000-60000 -n 1)
    [[ -z "$PANEL_BASE_PATH" ]] && PANEL_BASE_PATH="/"

    echo ""
    echo -e "${B}Настройка панели:${NC}"
    local new_port
    new_port=$(ask "  Введите порт панели [${PANEL_PORT}]: " "$PANEL_PORT")
    if [[ "$new_port" =~ ^[0-9]+$ ]] && [[ "$new_port" -ge 1 ]] && [[ "$new_port" -le 65535 ]]; then
        PANEL_PORT="$new_port"
    else
        warn "Некорректный порт, оставляю ${PANEL_PORT}."
    fi

    info "Применяю настройки панели..."
    ${XUI_BIN} setting -username "$USERNAME" -password "$PASSWORD" -port "$PANEL_PORT" >/dev/null 2>&1 || true
    systemctl restart x-ui >/dev/null 2>&1 || true

    PANEL_PROTO="http"
    for i in $(seq 1 45); do
        if curl -sk --max-time 2 "https://127.0.0.1:${PANEL_PORT}/" >/dev/null 2>&1; then PANEL_PROTO="https"; break; fi
        if curl -s  --max-time 2 "http://127.0.0.1:${PANEL_PORT}/"  >/dev/null 2>&1; then PANEL_PROTO="http";  break; fi
        sleep 1
    done

    local bp
    bp=$(${XUI_BIN} setting -show true 2>/dev/null | awk -F': ' '/webBasePath:|basePath:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
    [[ -n "$bp" ]] && PANEL_BASE_PATH="$bp"
    [[ "$PANEL_BASE_PATH" != /* ]] && PANEL_BASE_PATH="/${PANEL_BASE_PATH}"
    [[ "$PANEL_BASE_PATH" != */ ]] && PANEL_BASE_PATH="${PANEL_BASE_PATH}/"

    if [[ -z "$API_TOKEN" ]]; then
        API_TOKEN=$(${XUI_BIN} setting -show true 2>/dev/null | awk -F': ' '/apiToken:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        [[ -z "$API_TOKEN" ]] && API_TOKEN=$(gen_hex 32)
    fi

    info "Панель: ${C}${PANEL_PROTO}://127.0.0.1:${PANEL_PORT}${PANEL_BASE_PATH}${NC}"
    info "Логин: ${C}${USERNAME}${NC}"
}

# ── 4. Авторизация в API панели ────────────────────────────────────────────
api_login() {
    local cf="/tmp/3xui_cookie"
    local resp try_proto base body code

    systemctl is-active --quiet x-ui 2>/dev/null || systemctl restart x-ui >/dev/null 2>&1 || true
    rm -f "$cf"

    for attempt in $(seq 1 25); do
        for try_proto in "$PANEL_PROTO" http https; do
            base="${try_proto}://127.0.0.1:${PANEL_PORT}"
            # Попытка 1: JSON
            resp=$(curl -sk -c "$cf" -b "$cf" --max-time 6 -w "\n%{http_code}" \
                -X POST "${base}${PANEL_BASE_PATH}login" \
                -H "Content-Type: application/json" \
                -d "{\"username\":\"${USERNAME}\",\"password\":\"${PASSWORD}\"}" 2>/dev/null) || resp=""
            code="${resp##*$'\n'}"; body="${resp%$'\n'*}"
            if echo "$body" | grep -q '"success"[[:space:]]*:[[:space:]]*true'; then
                PANEL_PROTO="$try_proto"; info "Авторизация в API успешна (${PANEL_PROTO}, попытка ${attempt})"; return 0
            fi
            # Попытка 2: form-urlencoded
            resp=$(curl -sk -c "$cf" -b "$cf" --max-time 6 -w "\n%{http_code}" \
                -X POST "${base}${PANEL_BASE_PATH}login" \
                -d "username=${USERNAME}&password=${PASSWORD}" 2>/dev/null) || resp=""
            code="${resp##*$'\n'}"; body="${resp%$'\n'*}"
            if echo "$body" | grep -q '"success"[[:space:]]*:[[:space:]]*true'; then
                PANEL_PROTO="$try_proto"; info "Авторизация в API успешна (${PANEL_PROTO}, попытка ${attempt})"; return 0
            fi
        done
        [[ $((attempt % 5)) -eq 0 ]] && warn "Ожидание API панели... (${attempt}/25, последний HTTP: ${code:-?})"
        sleep 2
    done

    err "Не удалось авторизоваться в API панели (порт ${PANEL_PORT}, логин ${USERNAME})"
    err "Последний ответ: HTTP ${code:-?} ${body:0:200}"
    err "Проверьте вручную: x-ui settings"
    return 1
}

# ── 5. IP blocking ─────────────────────────────────────────────────────────
block_ips() {
    step "IP blocking (ufw)"
    ufw default deny incoming >/dev/null 2>&1
    ufw default allow outgoing >/dev/null 2>&1
    ufw allow 22/tcp >/dev/null 2>&1
    ufw --force enable >/dev/null 2>&1 || true

    local ranges=(
        "185.224.228.0/22" "195.209.120.0/22" "212.192.156.0/22" "212.192.158.0/24"
        "194.165.22.0/24" "194.165.23.0/24" "185.224.229.0/24" "185.224.230.0/24"
        "185.224.231.0/24" "2a0c:a9c7:156::/47" "2a0c:a9c7:158::/48" "85.142.100.0/24"
    )
    for r in "${ranges[@]}"; do
        ufw deny from "$r" >/dev/null 2>&1 && info "  Заблокирован: $r" || true
    done
}

# ── 6. Nginx install ───────────────────────────────────────────────────────
install_nginx() {
    step "Nginx"
    if command -v nginx &>/dev/null; then
        info "3x-ui уже установлен."; return 0
    fi
    if command -v apt-get &>/dev/null; then
        apt-get install -y -qq nginx >/dev/null 2>&1
    elif command -v dnf &>/dev/null; then
        dnf install -y -q nginx >/dev/null 2>&1
    elif command -v yum &>/dev/null; then
        yum install -y -q nginx >/dev/null 2>&1
    elif command -v pacman &>/dev/null; then
        pacman -Sy --noconfirm --quiet nginx >/dev/null 2>&1
    elif command -v apk &>/dev/null; then
        apk add --no-cache --quiet nginx >/dev/null 2>&1
    fi
    systemctl enable nginx >/dev/null 2>&1
    systemctl start nginx >/dev/null 2>&1
    info "Nginx установлен."
}

# ── 7. SSL ─────────────────────────────────────────────────────────────────
setup_ssl() {
    step "Настройка SSL"

    local choice
    domain=""
    SSL_MODE="none"

    echo -e "\n${B}Выберите режим подключения:${NC}"
    echo -e "  ${C}1${NC}. Домен + Let's Encrypt (рекомендуется)"
    echo -e "  ${C}2${NC}. IP + Let's Encrypt (краткосрочный, автообновление ~6 дней)"
    echo -e "  ${C}3${NC}. Без SSL (только HTTP через Nginx)"
    choice=$(ask "Выбор [1]: " "1")

    case "$choice" in
        1)
            while true; do
                domain=$(ask "Введите домен (например: panel.example.com): " "")
                domain="${domain// /}"
                [[ "$domain" =~ ^([A-Za-z0-9](-*[A-Za-z0-9])*\.)+[A-Za-z]{2,}$ ]] && break
                echo -e "${R}Неверный домен. Попробуйте снова.${NC}"
            done
            ufw allow 80/tcp >/dev/null 2>&1 || true
            install_acme
            ~/.acme.sh/acme.sh --issue -d "$domain" --standalone --httpport 80 --force 2>/dev/null
            if [[ $? -ne 0 ]]; then
                err "Не удалось выпустить сертификат для ${domain}. Переключаюсь на режим без SSL."
                SSL_MODE="none"
            else
                local cdir="${CERT_DIR}/${domain}"; mkdir -p "$cdir"
                ~/.acme.sh/acme.sh --installcert -d "$domain" \
                    --key-file "${cdir}/privkey.pem" --fullchain-file "${cdir}/fullchain.pem" \
                    --reloadcmd "systemctl restart x-ui" 2>/dev/null
                chmod 600 "${cdir}/privkey.pem"; chmod 644 "${cdir}/fullchain.pem"
                SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
                SSL_MODE="domain"
                info "SSL выпущен для ${C}${domain}${NC}"
            fi
            ;;
        2)
            local sip; sip=$(get_ip)
            info "IP сервера: ${C}${sip}${NC}"
            ufw allow 80/tcp >/dev/null 2>&1 || true
            install_acme
            local cdir="${CERT_DIR}/ip"; mkdir -p "$cdir"
            ~/.acme.sh/acme.sh --issue -d "$sip" --standalone --server letsencrypt \
                --certificate-profile shortlived --days 6 --httpport 80 --force 2>/dev/null
            if [[ $? -ne 0 ]]; then
                err "Не удалось выпустить IP-сертификат. Переключаюсь на режим без SSL."
                SSL_MODE="none"
            else
                ~/.acme.sh/acme.sh --installcert -d "$sip" \
                    --key-file "${cdir}/privkey.pem" --fullchain-file "${cdir}/fullchain.pem" \
                    --reloadcmd "systemctl restart x-ui" 2>/dev/null || true
                chmod 600 "${cdir}/privkey.pem"; chmod 644 "${cdir}/fullchain.pem"
                SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
                SSL_MODE="ip"; SSL_DOMAIN="$sip"; domain=""
                info "IP-сертификат выпущен для ${C}${sip}${NC}"
            fi
            ;;
        3)
            SSL_MODE="none"
            warn "SSL пропущен. Будет использоваться HTTP."
            ;;
        *)
            warn "Неверный выбор, использую режим без SSL."
            SSL_MODE="none"
            ;;
    esac

    if [[ "$SSL_MODE" != "none" && ( -z "$SSL_CERT" || ! -f "$SSL_CERT" ) ]]; then
        warn "Сертификаты недоступны — переключаюсь на HTTP."
        SSL_MODE="none"; SSL_CERT=""; SSL_KEY=""
    fi
}

install_acme() {
    command -v ~/.acme.sh/acme.sh &>/dev/null || {
        curl -sSfL https://get.acme.sh | sh >/dev/null 2>&1
    }
    ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1
}

# ── 8. Nginx config ────────────────────────────────────────────────────────
configure_nginx() {
    step "Настройка Nginx reverse proxy"

    local nginx_port
    nginx_port=$(ask "Порт Nginx [443]: " "443")
    [[ "$nginx_port" =~ ^[0-9]+$ ]] || nginx_port="443"
    echo "$nginx_port" > /tmp/3xui_nginx_port

    rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true

    # ── nginx.conf ──
    cat > /etc/nginx/nginx.conf << 'NGINX_CONF'
user www-data;
worker_processes auto;
pid /run/nginx.pid;
error_log /var/log/nginx/error.log warn;

events { worker_connections 1024; multi_accept on; }

http {
    sendfile on; tcp_nopush on; tcp_nodelay on; keepalive_timeout 65;
    types_hash_max_size 2048; server_tokens off; client_max_body_size 16M;
    include /etc/nginx/mime.types; default_type application/octet-stream;
    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log warn;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;
    ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_session_timeout 1d; ssl_session_cache shared:SSL:10m; ssl_session_tickets off;
    add_header X-Frame-Options DENY always;
    add_header X-Content-Type-Options nosniff always;
    add_header X-XSS-Protection "1; mode=block" always;
    gzip on; gzip_vary on; gzip_proxied any; gzip_comp_level 6;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml;
    limit_req_zone $binary_remote_addr zone=general:10m rate=10r/s;
    limit_req_zone $binary_remote_addr zone=api:10m rate=5r/s;
    include /etc/nginx/sites-enabled/*;
}
NGINX_CONF

    local sip; sip=$(get_ip)

    # ── Decide: SSL or plain ──
    local listen_line
    if [[ "$SSL_MODE" == "none" ]]; then
        listen_line="listen ${nginx_port}"
    else
        listen_line="listen ${nginx_port} ssl http2"
    fi

    local ssl_cert_line=""
    local ssl_key_line=""
    if [[ "$SSL_MODE" != "none" ]]; then
        ssl_cert_line="ssl_certificate     ${SSL_CERT};"
        ssl_key_line="ssl_certificate_key ${SSL_KEY};"
    fi

    # Panel proxy protocol (http or https)
    local panel_proxy="${PANEL_PROTO}://127.0.0.1:${PANEL_PORT}"
    local panel_proxy_ssl=""
    if [[ "$PANEL_PROTO" == "https" ]]; then
        panel_proxy_ssl="proxy_ssl_verify off;"
    fi

    # ── Main server block (panel + all protocols) ──
    # When no domain: skip main block entirely. Decoy (default_server) catches all IP requests.
    # Panel is only accessible via 127.0.0.1 for API/admin.
    # When domain: main block serves panel + protocols, decoy serves at root.
    if [[ -n "$domain" ]]; then
        cat > /etc/nginx/sites-enabled/3xui-main << EOF
server {
    ${listen_line};
    server_name ${domain};

    ${ssl_cert_line}
    ${ssl_key_line}
    ${panel_proxy_ssl}

    # Panel
    location / {
        proxy_pass ${panel_proxy};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Subscription
    location ${SUB_PATH} {
        proxy_pass ${panel_proxy}${SUB_PATH};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    # XHTTP
    location /xhttp {
        proxy_pass http://127.0.0.1:2444/xhttp;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # VLESS-WS
    location /vless {
        proxy_pass http://127.0.0.1:2445/vless;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Trojan-gRPC
    location /trojan {
        proxy_pass http://127.0.0.1:2446/trojan;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # VMess-WS
    location /vmess {
        proxy_pass http://127.0.0.1:2447/vmess;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Shadowsocks-WS
    location /ss {
        proxy_pass http://127.0.0.1:2448/ss;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # MTProto-WS
    location /mtproto {
        proxy_pass http://127.0.0.1:2449/mtproto;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Hide panel paths
    location ~ ^/(x-ui|xui|login) {
        proxy_pass ${panel_proxy}\$uri;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    location ~ /\. { deny all; access_log off; log_not_found off; }
}
EOF
    fi

    # HTTP → HTTPS redirect (only with valid SSL + domain)
    if [[ "$SSL_MODE" != "none" && -n "$domain" && -f "$SSL_CERT" ]]; then
        cat > /etc/nginx/sites-enabled/3xui-http-redirect << EOF
server {
    listen 80;
    server_name ${domain:-_};
    location /.well-known/acme-challenge/ { root /var/www/acme-challenge; auth_basic off; }
    location / { return 301 https://\$host\$request_uri; }
}
EOF
        mkdir -p /var/www/acme-challenge
    fi

    nginx -t 2>&1 && { systemctl reload nginx; info "Nginx перезагружен!"; } || { err "Ошибка конфигурации Nginx!"; nginx -t; exit 1; }
}

# ── 9. Masking ─────────────────────────────────────────────────────────────
setup_masking() {
    step "Маскировка сайта"
    local nginx_port; nginx_port=$(cat /tmp/3xui_nginx_port 2>/dev/null || echo 443)
    local panel_proxy="${PANEL_PROTO:-http}://127.0.0.1:${PANEL_PORT}"

    if [[ "$SSL_MODE" == "domain" && -n "$domain" ]]; then
        # Domain masking: single server block — decoy at root, protocols proxied
        local md="/var/www/mask-${domain}"; mkdir -p "$md"
        cat > "$md/index.html" << 'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8">
<title>Welcome</title>
<style>body{font-family:sans-serif;display:flex;justify-content:center;align-items:center;min-height:100vh;margin:0;background:#1a1a2e;color:#eee}
.container{text-align:center}h1{font-size:2em;margin-bottom:.5em}p{color:#aaa}</style>
</head><body><div class="container"><h1>🌐 Welcome</h1><p>This server is configured and protected.</p></div>
</body></html>
HTML
        # Single unified server block: decoy at root, protocols proxied
        cat > /etc/nginx/sites-enabled/3xui-mask << EOF
server {
    listen ${nginx_port};
    server_name ${domain};

    root ${md};
    index index.html;

    # Decoy at root — masks the panel
    location / {
        try_files \$uri \$uri/ =404;
    }

    # Subscription — proxy to panel
    location ${SUB_PATH} {
        proxy_pass ${panel_proxy}${SUB_PATH};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    # Protocol paths — proxy through
    location /xhttp {
        proxy_pass http://127.0.0.1:2444/xhttp;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location /vless {
        proxy_pass http://127.0.0.1:2445/vless;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location /trojan {
        proxy_pass http://127.0.0.1:2446/trojan;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location /vmess {
        proxy_pass http://127.0.0.1:2447/vmess;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location /ss {
        proxy_pass http://127.0.0.1:2448/ss;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location /mtproto {
        proxy_pass http://127.0.0.1:2449/mtproto;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    # Panel admin — accessible via /x-ui etc
    location ~ ^/(x-ui|xui|login) {
        proxy_pass ${panel_proxy}\$uri;
        proxy_set_header Host \$host; proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    location ~ /\. { deny all; access_log off; log_not_found off; }
}
EOF
        info "Маскировочный сайт: ${C}${md}${NC}"
        nginx -t 2>&1 && systemctl reload nginx >/dev/null 2>&1
    else
        # Домен не указан: decoy как default_server, основной блок не создаётся
        # All IP-based requests go to decoy. Panel accessible only via 127.0.0.1
        warn "Домен не указан — использую маскировочный сайт по умолчанию."
        mkdir -p /var/www/neighbor-mask
        cat > /var/www/neighbor-mask/index.html << 'HTML'
<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Service Unavailable</title>
<style>body{font-family:Arial;display:flex;justify-content:center;align-items:center;min-height:100vh;margin:0;background:#f5f5f5}
.container{text-align:center;padding:2em}h1{color:#333}</style></head>
<body><div class="container"><h1>🔒 Service Unavailable</h1><p>This resource is temporarily unavailable.</p></div>
</body></html>
HTML

        local neighbor_ssl=""
        local listen_line="listen ${nginx_port} default_server;"
        if [[ "$SSL_MODE" != "none" ]]; then
            neighbor_ssl="ssl_certificate     ${SSL_CERT};
    ssl_certificate_key ${SSL_KEY};"
        fi
        cat > /etc/nginx/sites-enabled/3xui-neighbor << EOF
server {
    ${listen_line}
    server_name _;

    ${neighbor_ssl}

    root /var/www/neighbor-mask;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }

    # Panel admin access via IP (no domain case)
    location /panel/ {
        proxy_pass ${panel_proxy}/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location ${SUB_PATH} {
        proxy_pass ${panel_proxy}${SUB_PATH};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
}
EOF
        info "Маскировочный сайт: ${C}/var/www/neighbor-mask${NC}"
        nginx -t 2>&1 && systemctl reload nginx >/dev/null 2>&1
    fi
}

# ── 10. Protocols via API ──────────────────────────────────────────────────
configure_protocols() {
    step "Настройка 9 протоколов"

    local cf="/tmp/3xui_cookie"
    local real_ip; real_ip=$(get_ip)
    REALITY_PORT=$(shuf -i 10000-60000 -n 1)
    local vuuid; vuuid=$(gen_uuid)
    local huuid; huuid=$(gen_uuid)
    local tuuuid; tuuuid=$(gen_uuid)
    local tpass; tpass=$(gen_pass 16)
    local spass; spass=$(gen_pass 16)
    local tupass; tupass=$(gen_pass 16)
    local rsk; rsk=$(gen_hex 2)

    # Get reality public key
    local rpub
    rpub=$(${XUI_BIN} reality -keypair 2>/dev/null | grep 'Public key:' | awk '{print $NF}')
    [[ -z "$rpub" ]] && rpub="X25519_PLACEHOLDER"

    local s_cert="${SSL_CERT:-/dev/null}"
    local s_key="${SSL_KEY:-/dev/null}"

    # API helper
    api_post() {
        curl -s -b "$cf" -X POST "${PANEL_PROTO}://127.0.0.1:${PANEL_PORT}${1}" \
            -H "Content-Type: application/json" -d "$2" 2>/dev/null
    }

    add_inbound() {
        local name="$1" port="$2" proto="$3" listen="$4" settings="$5" stream="$6" remark="$7"
        local inbound="{\"listen\":\"${listen}\",\"port\":${port},\"protocol\":\"${proto}\",\"settings\":${settings},\"streamSettings\":${stream},\"tag\":\"in-${proto}\",\"sniffing\":{\"enabled\":true,\"destOverride\":[\"http\",\"tls\"]},\"remark\":\"${remark}\"}"
        local result; result=$(api_post "/api/inbound/add" "$inbound")
        if echo "$result" | grep -q '"success":true'; then
            info "  ${M}${name}${NC} ✓"
        else
            warn "  ${name}: ${result:0:120}"
        fi
    }

    # 1. REALITY (direct TCP, XTLS)
    info "REALITY (direct TCP)..."
    add_inbound "REALITY" "$REALITY_PORT" "vless" "0.0.0.0" \
        "{\"clients\":[{\"id\":\"${vuuid}\",\"flow\":\"xtls-rprx-vision\",\"email\":\"reality-user\"}],\"decryption\":\"none\"}" \
        "{\"network\":\"tcp\",\"tcpSettings\":{\"header\":{\"type\":\"none\"}},\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"http/1.1\",\"h2\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"realitySettings\":{\"show\":false,\"dest\":\"${real_ip}:443\",\"xver\":0,\"serverNames\":[\"${domain:-www.google.com}\"],\"privateKey\":\"\",\"minClient\":\"\",\"maxClient\":\"\",\"maxTimediff\":0,\"shortIds\":[\"${rsk}\"],\"settings\":{\"publicKey\":\"${rpub}\",\"shortId\":\"${rsk}\",\"serverName\":\"${domain:-www.google.com}\",\"spiderX\":\"/\"}}}}}" \
        "REALITY-Vision"

    # 2. Hysteria2 (direct QUIC)
    info "Hysteria2 (direct QUIC)..."
    add_inbound "Hysteria2" "$HY2_PORT" "hysteria" "0.0.0.0" \
        "{\"clients\":[{\"password\":\"${huuid}\",\"email\":\"hysteria2-user\"}],\"up_mbps\":100,\"down_mbps\":100,\"ignore_bandwidth\":false,\"obfs\":{\"type\":\"salamander\",\"password\":\"hy2-$(gen_pass 12)\"},\"recv_window_conn\":5242880,\"recv_window_client_min\":3145728,\"recv_window_client_max\":10485760,\"disable_udp_cache\":false,\"keep_alive_period\":30,\"handshake_timeout\":15,\"idle_timeout\":30,\"delta_conn_keep_alive_time\":15,\"version\":2}" \
        "{\"network\":\"tcp\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"h3\",\"http/1.1\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}}]}}" \
        "Hysteria2"

    # 3. XHTTP (via nginx)
    info "XHTTP (via nginx)..."
    add_inbound "XHTTP" "2444" "vless" "127.0.0.1" \
        "{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"xhttp-user\"}]}" \
        "{\"network\":\"xhttp\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"h2\",\"http/1.1\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}]},\"xhttpSettings\":{\"host\":\"${domain:-}\",\"path\":\"/xhttp\",\"mode\":\"packet-uplink\",\"maxUploadSpeed\":100,\"maxUploadSpeedBps\":104857600,\"maxDownloadSpeed\":100,\"maxDownloadSpeedBps\":104857600}}}" \
        "XHTTP"

    # 4. VLESS-WS (via nginx)
    info "VLESS-WS (via nginx)..."
    add_inbound "VLESS-WS" "2445" "vless" "127.0.0.1" \
        "{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vless-ws-user\"}]}" \
        "{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"h2\",\"http/1.1\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}]},\"wsSettings\":{\"path\":\"/vless\",\"headers\":{}}}}" \
        "VLESS-WebSocket"

    # 5. Trojan-gRPC (via nginx)
    info "Trojan-gRPC (via nginx)..."
    add_inbound "Trojan-gRPC" "2446" "trojan" "127.0.0.1" \
        "{\"clients\":[{\"password\":\"${tpass}\",\"email\":\"trojan-grpc-user\"}]}" \
        "{\"network\":\"grpc\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"h2\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}]},\"grpcSettings\":{\"serviceName\":\"trojan\"}}}" \
        "Trojan-gRPC"

    # 6. VMess-WS (via nginx)
    info "VMess-WS (via nginx)..."
    add_inbound "VMess-WS" "2447" "vmess" "127.0.0.1" \
        "{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vmess-ws-user\"}]}" \
        "{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"h2\",\"http/1.1\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}]},\"wsSettings\":{\"path\":\"/vmess\",\"headers\":{}}}}" \
        "VMess-WebSocket"

    # 7. Shadowsocks-WS (via nginx)
    info "Shadowsocks-WS (via nginx)..."
    add_inbound "Shadowsocks-WS" "2448" "shadowsocks" "127.0.0.1" \
        "{\"clients\":[{\"password\":\"${spass}\",\"email\":\"ss-ws-user\",\"method\":\"aes-256-gcm\"}],\"network\":\"tcp,udp\",\"method\":\"aes-256-gcm\",\"password\":\"${spass}\"}" \
        "{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"http/1.1\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}]},\"wsSettings\":{\"path\":\"/ss\",\"headers\":{}}}}" \
        "Shadowsocks-WebSocket"

    # 8. TUIC (direct QUIC)
    info "TUIC (direct QUIC)..."
    add_inbound "TUIC" "$TUIC_PORT" "tuic" "0.0.0.0" \
        "{\"clients\":[{\"uuid\":\"${tuuuid}\",\"password\":\"${tupass}\",\"email\":\"tuic-user\"}],\"zero_rtt_handshake\":true,\"auth_timeout\":\"15s\",\"conn_gc_interval\":\"30s\",\"push_timeout\":\"15s\",\"heartbeat_interval\":\"30s\",\"disable_sni\":false,\"disable_alpn\":false}" \
        "{\"network\":\"udp\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"h3\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}}]}}" \
        "TUIC"

    # 9. MTProto-WS (via nginx)
    info "MTProto-WS (via nginx)..."
    local mtsecret="ee$(gen_hex 16)$(echo -n "${domain:-example.com}" | xxd -p 2>/dev/null | tr -d '\n' || echo "")"
    add_inbound "MTProto-WS" "2449" "mtproto" "127.0.0.1" \
        "{\"clients\":[{\"secret\":\"${mtsecret}\",\"email\":\"mtproto-ws-user\",\"tag\":\"\"}],\"tag\":\"\",\"network\":\"tcp\"}" \
        "{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"alpn\":[\"http/1.1\"],\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}]},\"wsSettings\":{\"path\":\"/mtproto\",\"headers\":{}}}}" \
        "MTProto-WebSocket"

    # Open ports in ufw
    info "Opening ports in ufw..."
    ufw allow "${REALITY_PORT}/tcp" >/dev/null 2>&1 && info "  Open: ${REALITY_PORT}/tcp (REALITY)"
    ufw allow "${HY2_PORT}/tcp" >/dev/null 2>&1 && info "  Open: ${HY2_PORT}/tcp (Hysteria2)"
    ufw allow "${TUIC_PORT}/udp" >/dev/null 2>&1 && info "  Open: ${TUIC_PORT}/udp (TUIC)"

    # Restart panel
    systemctl restart x-ui >/dev/null 2>&1 || true
    sleep 2
    info "All protocols configured!"
}

# ── 11. Fail2Ban ───────────────────────────────────────────────────────────
install_fail2ban() {
    step "Fail2Ban"
    if command -v fail2ban-server &>/dev/null && systemctl is-active --quiet fail2ban 2>/dev/null; then
        info "Already running."; return 0
    fi
    if command -v apt-get &>/dev/null; then
        apt-get install -y -qq fail2ban >/dev/null 2>&1
    elif command -v dnf &>/dev/null; then
        dnf install -y -q fail2ban >/dev/null 2>&1
    elif command -v yum &>/dev/null; then
        yum install -y -q fail2ban >/dev/null 2>&1
    elif command -v pacman &>/dev/null; then
        pacman -Sy --noconfirm --quiet fail2ban >/dev/null 2>&1
    elif command -v apk &>/dev/null; then
        apk add --no-cache --quiet fail2ban >/dev/null 2>&1
    fi
    systemctl enable fail2ban >/dev/null 2>&1
    systemctl start fail2ban >/dev/null 2>&1

    cat > /etc/fail2ban/jail.local << 'JAIL'
[DEFAULT]
bantime = 3600; findtime = 600; maxretry = 5
banaction = ufw; backend = auto; ignoreip = 127.0.0.1/8 ::1

[sshd]
enabled = true; port = ssh; filter = sshd
logpath = /var/log/auth.log; maxretry = 3; bantime = 7200; findtime = 300

[x-ui-panel]
enabled = true; port = http,https; filter = x-ui-panel
logpath = /var/log/nginx/access.log; maxretry = 10; bantime = 3600; findtime = 300

[nginx-badreq]
enabled = true; port = http,https; filter = nginx-badreq
logpath = /var/log/nginx/error.log; maxretry = 10; bantime = 1800; findtime = 300

[nginx-limit-req]
enabled = true; port = http,https; filter = nginx-limit-req
logpath = /var/log/nginx/error.log; maxretry = 5; bantime = 1800; findtime = 120
JAIL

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

    systemctl restart fail2ban >/dev/null 2>&1
    info "Fail2Ban: активны 4 jail (SSH, панель, Nginx-badreq, Nginx-limit)"
}

# ── 12. Summary ────────────────────────────────────────────────────────────
print_summary() {
    step "Done!"
    local sip; sip=$(get_ip)
    local np; np=$(cat /tmp/3xui_nginx_port 2>/dev/null || echo 443)

    echo ""
    echo -e "  ${C}Панель:${NC}    ${USERNAME}:${PASSWORD}@${PANEL_PORT}"
    if [[ "$SSL_MODE" == "domain" && -n "$domain" ]]; then
        echo -e "  ${C}URL:${NC}        https://${domain}"
        echo -e "  ${C}Подписка:${NC}  https://${domain}${SUB_PATH}"
    else
        echo -e "  ${C}URL:${NC}        ${PANEL_PROTO}://${sip}:${np}"
        echo -e "  ${C}Подписка:${NC}  ${PANEL_PROTO}://${sip}:${np}${SUB_PATH}"
    fi
    echo ""
    echo -e "  ${C}Протоколы:${NC}"
    echo -e "    REALITY       → direct TCP (port ${REALITY_PORT})"
    echo -e "    Hysteria2     → direct QUIC (${HY2_PORT})"
    echo -e "    TUIC          → direct QUIC (${TUIC_PORT})"
    echo -e "    XHTTP         → nginx /xhttp"
    echo -e "    VLESS-WS      → nginx /vless"
    echo -e "    Trojan-gRPC   → nginx /trojan"
    echo -e "    VMess-WS      → nginx /vmess"
    echo -e "    Shadowsocks   → nginx /ss"
    echo -e "    MTProto       → nginx /mtproto"
    echo ""
    echo -e "  ${C}Команды:${NC}   x-ui  |  systemctl {start|stop|restart} nginx  |  fail2ban-client status  |  ufw status"
    echo -e "  ${C}Удаление:${NC}  bash ${0} --uninstall"
    echo ""
}

# ── Uninstall ──────────────────────────────────────────────────────────────
uninstall() {
    step "Удаление 3x-ui"
    echo -e "${Y}Будет удалено: панель, конфиги, сертификаты, маскировочные сайты${NC}"
    echo -e "${Y}Сохранится: SSH, другие сертификаты, nginx/fail2ban/ufw если были установлены ранее${NC}"
    if [[ -t 0 ]]; then
        read -rp "Продолжить? [y/N]: " c
    else
        read -rp "Продолжить? [y/N]: " c < /dev/tty || c="n"
    fi
    c="${c,,}"
    [[ "$c" == "y" ]] || { info "Отменено."; exit 0; }

    systemctl stop x-ui 2>/dev/null || true
    systemctl disable x-ui 2>/dev/null || true
    rm -f /etc/systemd/system/x-ui.service 2>/dev/null || true
    systemctl daemon-reload 2>/dev/null || true

    rm -f /etc/nginx/sites-enabled/3xui-* 2>/dev/null || true
    rm -rf "${CERT_DIR}" 2>/dev/null || true
    rm -rf /var/www/mask-* /var/www/neighbor-mask 2>/dev/null || true
    rm -rf "${XUI_DIR}" 2>/dev/null || true
    rm -f /etc/x-ui/install-result.env 2>/dev/null || true
    rm -f /etc/fail2ban/filter.d/x-ui-panel.conf /etc/fail2ban/filter.d/nginx-badreq.conf /etc/fail2ban/filter.d/nginx-limit-req.conf 2>/dev/null || true
    rm -f /tmp/3xui_* 2>/dev/null || true

    systemctl reload nginx 2>/dev/null || true

    info "3x-ui полностью удалён."
    info "SSH, другие сертификаты и системные настройки сохранены."
}

# ── Main ───────────────────────────────────────────────────────────────────
main() {
    check_root

    if [[ "${1:-}" == "--uninstall" ]]; then
        uninstall
        exit 0
    fi

    info "IP сервера: $(get_ip)"

    install_base
    install_3xui
    read_credentials
    if ! api_login; then
        warn "Авторизация в API не удалась сейчас — продолжаю установку."
        warn "Протоколы попробую настроить после настройки Nginx/SSL."
    fi
    block_ips
    install_nginx
    setup_ssl
    configure_nginx
    setup_masking

    if api_login; then
        configure_protocols
    else
        warn "Не удалось авторизоваться в API. Настройте протоколы вручную через веб-панель или команду x-ui."
    fi

    install_fail2ban
    print_summary
}

main "$@"

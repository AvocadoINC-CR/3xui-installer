#!/usr/bin/env bash
set -uo pipefail

# ── Цвета ───────────────────────────────────────────────────────────────────
R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; B='\033[0;34m'
C='\033[0;36m'; M='\033[0;35m'; D='\033[2m'; NC='\033[0m'

# ── Глобальные переменные ──────────────────────────────────────────────────
INSTALLER_PATH="/usr/local/bin/3xui-installer"
XUI_DIR="/usr/local/x-ui"
XUI_BIN="${XUI_DIR}/x-ui"
XUI_DB="/etc/x-ui/x-ui.db"
CERT_DIR="/root/cert"
LOG="/var/log/3xui-installer.log"
SUB_PATH="/sub"

# Порты протоколов
REALITY_PORT=""
HY2_PORT="2443"
TUIC_PORT="4430"

# Переменные выполнения
domain=""
SSL_MODE="none"
SSL_CERT=""
SSL_KEY=""
PANEL_PROTO="http"
PANEL_PORT=""
USERNAME=""
PASSWORD=""
PANEL_BASE_PATH="/"
NGINX_PORT="443"

# ── pub_host for externalProxy ─────────────────────────────────────────────
# Этот переменная используется в stream_settings протоколов, проксируемых через nginx,
# чтобы в ссылках были реальные хосты/порты, а не localhost.
pub_host=""

# ── Вспомогательные функции ─────────────────────────────────────────────────
log()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"; }
info() { echo -e "${G}[OK]${NC} $1"; log "INFO: $1"; }
warn() { echo -e "${Y}[!]${NC}  $1"; log "WARN: $1"; }
err()  { echo -e "${R}[✗]${NC}  $1"; log "ERR: $1"; }
step() { echo -e "\n${C}══════════════════════════════════════════${NC}\n${C} $1${NC}\n${C}═════════════════════════════════════════${NC}"; log "=== $1 ==="; }

check_root() { [[ $EUID -eq 0 ]] || { err "Нужен root! Запустите через sudo."; exit 1; }; }

# ask с поддержкой AUTO_ANSWERS для non-interactive режима
ask() {
    local prompt="$1" default="${2:-}" var=""
    if [[ -n "${AUTO_ANSWERS+x}" ]]; then
        var="${AUTO_ANSWERS%%$'\n'*}"
        if [[ "$AUTO_ANSWERS" == *$'\n'* ]]; then
            AUTO_ANSWERS="${AUTO_ANSWERS#*$'\n'}"
        else
            AUTO_ANSWERS=""
        fi
        printf "%s%s\n" "$prompt" "${var:-$default}" >&2
        echo "${var:-$default}"
        return
    fi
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

gen_uuid() { cat /proc/sys/kernel/random/uuid 2>/dev/null || python3 -c "import uuid;print(uuid.uuid4())" 2>/dev/null || openssl rand -hex 16 | sed 's/\(.\{8\}\)\(.\{4\}\)\(.\{4\}\)\(.\{4\}\)/\1-\2-\3-\4-/'; }
gen_hex()  { openssl rand -hex "${1:-8}"; }
gen_pass() { openssl rand -base64 32 | tr -dc 'a-zA-Z0-9' | head -c "${1:-16}"; }

get_ip() {
    local ip
    ip=$(hostname -I 2>/dev/null | awk '{print $1}' || curl -sSfL https://ifconfig.me || curl -sSfL https://api.ipify.org)
    echo "$ip"
}

# ── 1. Установка зависимостей ───────────────────────────────────────────────
install_base() {
    step "Установка базовых пакетов"
    apt-get update -qq >/dev/null 2>&1 || true
    apt-get install -y -qq curl wget openssl sqlite3 nginx ufw fail2ban >/dev/null 2>&1 || true
}

# ── 2. Установка 3x-ui панель ──────────────────────────────────────────────
install_3xui() {
    step "Установка 3x-ui панели"
    if [ ! -f /usr/local/x-ui/x-ui ]; then
      bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh) <<'ANSWERS'
y
ANSWERS
    fi
    systemctl stop x-ui || true
}

# ── 3. Настройка панели ────────────────────────────────────────────────────
setup_panel() {
    step "Настройка панели"
    mkdir -p /etc/x-ui
    DB=/etc/x-ui/x-ui.db
    
    # Инициализируем таблицу settings если нет
    sqlite3 "$DB" "CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT);" >/dev/null 2>&1 || true
    
    upsert_setting() {
        local k="$1" v="$2"
        sqlite3 "$DB" "INSERT INTO settings (key,value) SELECT '$k','$v' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='$k'); UPDATE settings SET value='$v' WHERE key='$k';"
    }
    
    # Чистый случай: устанавливаем порты и пути по умолчанию
    PANEL_PORT=$(ask "Порт панели [2096]: " "2096")
    [[ "$PANEL_PORT" =~ ^[0-9]+$ ]] || PANEL_PORT="2096"
    
    WBP=$(ask "WebBasePath панели [random]: " "")
    if [[ -z "$WBP" ]]; then
        WBP=$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 18)
    fi
    
    upsert_setting webPort "$PANEL_PORT"
    upsert_setting webBasePath "/${WBP}/"
    upsert_setting webListen "127.0.0.1"
    upsert_setting webCertFile ""
    upsert_setting webKeyFile ""
    upsert_setting subEnable "true"
    upsert_setting subPort "2096"
    upsert_setting subPath "/sub/"
    upsert_setting subListen "0.0.0.0"
    upsert_setting subDomain ""
    upsert_setting subCertFile ""
    upsert_setting subKeyFile ""
    upsert_setting subURI ""
    upsert_setting subJsonPath "/json/"
    upsert_setting subJsonEnable "true"
    upsert_setting subClashPath "/owaq9r7z24srfudw/"
    upsert_setting subEncrypt "true"
    upsert_setting subShowInfo "true"
    
    ADMIN_USER="admin_$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 6)"
    ADMIN_PASS="$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 14)"
    /usr/local/x-ui/x-ui setting -username "$ADMIN_USER" -password "$ADMIN_PASS" >/dev/null 2>&1 || true
}

# ── 4. SSL сертификат (LE для IP с переиспользованием) ──────────────────
setup_ssl() {
    step "Настройка SSL"

    local cdir="${CERT_DIR}/ip"
    mkdir -p "$cdir"

    # 1) Пытаемся переиспользовать уже существующий LE-сертификат для IP
    if [[ -s "/root/.acme.sh/${domain}_ecc/fullchain.cer" && -s "/root/.acme.sh/${domain}_ecc/${domain}.key" ]]; then
        info "Найден существующий Let's Encrypt сертификат для IP, переиспользуем..."
        cp -f /root/.acme.sh/${domain}_ecc/fullchain.cer "$cdir/fullchain.pem"
        cp -f /root/.acme.sh/${domain}_ecc/${domain}.key "$cdir/privkey.pem"
        SSL_CERT="$cdir/fullchain.pem"
        SSL_KEY="$cdir/privkey.pem"
        SSL_MODE="ip"
        info "Переиспользован существующий LE сертификат для ${C}${domain}${NC}"
    elif [[ -s "/root/.acme.sh/${domain}_ecc/fullchain.cer" ]]; then
        # Попытка установить существующий сертификат
        cp -f /root/.acme.sh/${domain}_ecc/fullchain.cer "$cdir/fullchain.pem"
        cp -f /root/.acme.sh/${domain}_ecc/${domain}.key "$cdir/privkey.pem"
        SSL_CERT="$cdir/fullchain.pem"
        SSL_KEY="$cdir/privkey.pem"
        SSL_MODE="ip"
        info "Использован существующий LE сертификат для ${C}${domain}${NC}"
    else
        # 2) Выпускаем новый короткрочный сертификат (shortlived, 6 дней)
        # Останавливаем nginx - acme.sh standalone нужен порт 80
        systemctl stop nginx >/dev/null 2>&1 || true
        sleep 1
        ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1 || true
        ~/.acme.sh/acme.sh --issue -d "$domain" --standalone --server letsencrypt \
            --certificate-profile shortlived --days 6 --httpport 80 --force >/dev/null 2>&1
        if [[ $? -ne 0 ]]; then
            warn "Let's Encrypt не выдал сертификат для IP (порт 80 закрыт или лимит). Генерирую self-signed..."
            openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
                -days 3650 -keyout "$cdir/privkey.pem" -out "$cdir/fullchain.pem" \
                -subj "/CN=${domain}" -addext "subjectAltName=IP:${domain}" 2>/dev/null
            chmod 600 "$cdir/privkey.pem" 2>/dev/null; chmod 644 "$cdir/fullchain.pem" 2>/dev/null
            SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
            SSL_MODE="selfsigned"
            info "Self-signed SSL создан для ${C}${domain}${NC}"
            warn "Self-signed сертификат: подписка может не открыться в Clash/Hiddify — нужно вручную доверить сертификат."
        else
            ~/.acme.sh/acme.sh --installcert -d "$domain" --ecc \
                --key-file "$cdir/privkey.pem" --fullchain-file "$cdir/fullchain.pem" \
                --reloadcmd "systemctl restart x-ui" >/dev/null 2>&1 || true
            chmod 600 "$cdir/privkey.pem" 2>/dev/null; chmod 644 "$cdir/fullchain.pem" 2>/dev/null
            SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
            SSL_MODE="ip"
            info "IP-сертификат выдан для ${C}${domain}${NC}"
        fi
    fi
    chmod 644 "$SSL_CERT" || true; chmod 600 "$SSL_KEY" || true

    # Если SSL_MODE=selfsigned и nginx уже запущен, перезапустим nginx
    if [[ "$SSL_MODE" == "selfsigned" && -n "$SSL_CERT" && -f "$SSL_CERT" ]]; then
        nginx -t && systemctl reload nginx >/dev/null 2>&1 || true
    fi
}

# ── 5. Nginx reverse proxy ──────────────────────────────────────────────────
configure_nginx() {
    step "Настройка Nginx reverse proxy"

    NGINX_PORT=$(ask "Порт Nginx [443]: " "443")
    [[ "$NGINX_PORT" =~ ^[0-9]+$ ]] || NGINX_PORT="443"

    # Открываем порт Nginx в ufw
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true

    rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true
    mkdir -p /etc/nginx/sites-enabled /var/www/3xui-mask

    # Маскировочный сайт
    echo -e '<!doctype html><html><head><meta charset="utf-8"><title>Welcome</title></head><body><h1>It works</h1></body></html>' > /var/www/3xui-mask/index.html

    cat > /etc/nginx/sites-enabled/3xui-main.conf <<NGINX
server {
    listen ${NGINX_PORT} ssl http2;
    server_name ${domain};
    ssl_certificate ${SSL_CERT};
    ssl_certificate_key ${SSL_KEY};
    ssl_protocols TLSv1.2 TLSv1.3;

    location = /sub { return 301 /sub/; }
    location /sub/ {
        proxy_pass http://127.0.0.1:${SUB_PORT}/sub/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /json/ {
        proxy_pass http://127.0.0.1:${SUB_PORT}/json/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /${WBP}/ {
        proxy_pass http://127.0.0.1:${PANEL_PORT}/${WBP}/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    location /xhttp { grpc_pass grpc://127.0.0.1:2444; grpc_set_header Host $host; grpc_read_timeout 300s; grpc_send_timeout 300s; client_body_timeout 300s; }
    location /vless { proxy_pass http://127.0.0.1:2445; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host $host; proxy_read_timeout 86400; }
    location /trojan { grpc_pass grpc://127.0.0.1:2446; grpc_set_header Host $host; }
    location /vmess { proxy_pass http://127.0.0.1:2447; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host $host; proxy_read_timeout 86400; }
    location /ss { proxy_pass http://127.0.0.1:2448; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host $host; proxy_read_timeout 86400; }
    location /mtproto { proxy_pass http://127.0.0.1:2449; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host $host; proxy_read_timeout 86400; }

    location / { root /var/www/3xui-mask; index index.html; }
}
server {
    listen 80;
    server_name ${domain};
    location / { return 301 https://$host:${NGINX_PORT}$request_uri; }
}
NGINX
    nginx -t
    systemctl restart nginx
}

# ── 6. Создание inbounds через SQLite ───────────────────────────────────────
configure_protocols() {
    step "Настройка 9 протоколов через SQLite"

    if ! command -v sqlite3 &>/dev/null; then
        err "sqlite3 не найден! Настройте протоколы вручную через веб-панель."
        return 1
    fi

    if [[ ! -f "$XUI_DB" ]]; then
        err "База данных ${XUI_DB} не найдена. Убедитесь, что 3x-ui установлен."
        return 1
    fi

    # Останавливаем панель для безопасной записи в БД
    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1

    local real_ip; real_ip=$(get_ip)
    REALITY_PORT=$(shuf -i 10000-60000 -n 1)
    local pub_host="${domain:-$real_ip}"  # Используем домен/IP для externalProxy
    local vuuid; vuuid=$(gen_uuid)
    local huuid; huuid=$(gen_uuid)
    local tuuid; tuuid=$(gen_uuid)
    local tpass; tpass=$(gen_pass 16)
    local spass; spass=$(gen_pass 16)
    local tupass; tupass=$(gen_pass 16)
    local rsk; rsk=$(gen_hex 2)

    # Reality keypair
    local rprivate="" rpub=""
    local xray_bin="${XUI_DIR}/bin/xray-linux-amd64"
    [[ ! -f "$xray_bin" ]] && xray_bin="${XUI_DIR}/bin/xray-linux-arm64-v8a"
    [[ ! -f "$xray_bin" ]] && xray_bin=$(find "${XUI_DIR}/bin/" -name 'xray-linux-*' -type f 2>/dev/null | head -1)
    if [[ -n "$xray_bin" && -f "$xray_bin" ]]; then
        local kp; kp="$("$xray_bin" x25519 2>/dev/null || true)"
        rprivate=$(echo "$kp" | grep -i 'private' | awk '{print $NF}')
        rpub=$(echo "$kp" | grep -i 'public' | awk '{print $NF}')
    fi
    if [[ -z "$rprivate" ]]; then
        local kp; kp="$("${XUI_BIN}" x25519 2>/dev/null || true)"
        rprivate=$(echo "$kp" | grep -i 'private' | awk '{print $NF}')
        rpub=$(echo "$kp" | grep -i 'public' | awk '{print $NF}')
    fi
    [[ -z "$rprivate" ]] && warn "Не удалось сгенерировать Reality keypair — REALITY будет работать некорректно"

    # Создаём таблицу inbounds если вдруг не существует
    sqlite3 "$XUI_DB" "CREATE TABLE IF NOT EXISTS inbounds (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER DEFAULT 1,
        up INTEGER DEFAULT 0,
        down INTEGER DEFAULT 0,
        total INTEGER DEFAULT 0,
        remark TEXT,
        enable INTEGER DEFAULT 1,
        expiry_time INTEGER DEFAULT 0,
        listen TEXT DEFAULT '',
        port INTEGER,
        protocol TEXT,
        settings TEXT,
        stream_settings TEXT,
        tag TEXT DEFAULT '',
        sniffing TEXT DEFAULT '{\"enabled\":true,\"destOverride\":[\"http\",\"tls\"]}',
        allocate TEXT DEFAULT '{\"strategy\":\"always\",\"refresh\":5,\"concurrency\":3}'
    );" 2>/dev/null

    # Удаляем все старые inbound-ы от нашего установщика
    sqlite3 "$XUI_DB" "DELETE FROM inbounds WHERE tag LIKE '3xui-installer-%';" 2>/dev/null || true

    add_inbound() {
        local remark="$1" port="$2" proto="$3" listen_addr="$4" settings="$5" stream="$6" tag="$7"
        sqlite3 "$XUI_DB" "INSERT INTO inbounds (user_id, remark, enable, listen, port, protocol, settings, stream_settings, tag, sniffing)
            VALUES (1, '${remark}', 1, '${listen_addr}', ${port}, '${proto}', '${settings}', '${stream}', '${tag}',
            '{\"enabled\":true,\"destOverride\":[\"http\",\"tls\"]}');" 2>/dev/null
        if [[ $? -eq 0 ]]; then
            info "  ${M}${remark}${NC} ? (порт ${port})"
        else
            err "  ${remark}: не удалось добавить"
        fi
    }

    local s_cert="${SSL_CERT:-}"
    local s_key="${SSL_KEY:-}"
    local sni="${domain:-www.google.com}"

    # 1. REALITY (direct TCP, XTLS)
    local reality_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"flow\":\"xtls-rprx-vision\",\"email\":\"reality@3xui\"}],\"decryption\":\"none\",\"fallbacks\":[]}"
    local reality_stream="{\"network\":\"tcp\",\"security\":\"reality\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"realitySettings\":{\"show\":false,\"xver\":0,\"dest\":\"www.google.com:443\",\"serverNames\":[\"www.google.com\",\"google.com\"],\"privateKey\":\"${rprivate}\",\"minClient\":\"\",\"maxClient\":\"\",\"maxTimediff\":0,\"shortIds\":[\"${rsk}\"]},\"tcpSettings\":{\"acceptProxyProtocol\":false,\"header\":{\"type\":\"none\"}}}"
    add_inbound "REALITY-Vision" "$REALITY_PORT" "vless" "" "$reality_settings" "$reality_stream" "3xui-installer-reality"

    # 2. Hysteria2 (direct QUIC) — совмещенный формат для этого форка xray
    local hy2_settings="{\"version\":2,\"clients\":[{\"email\":\"hy2@3xui\",\"auth\":\"${huuid}\",\"subId\":\"\"}]}"
    local hy2_stream="{\"network\":\"hysteria\",\"security\":\"tls\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"tlsSettings\":{\"serverName\":\"${pub_host}\",\"minVersion\":\"1.2\",\"maxVersion\":\"1.3\",\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"hysteriaSettings\":{\"version\":2}}"
    add_inbound "Hysteria2" "$HY2_PORT" "hysteria" "" "$hy2_settings" "$hy2_stream" "3xui-installer-hy2"

    # 3. XHTTP (via nginx)
    local xhttp_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"xhttp@3xui\"}],\"decryption\":\"none\"}"
    local xhttp_stream="{\"network\":\"xhttp\",\"security\":\"tls\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"xhttpSettings\":{\"path\":\"/xhttp\",\"host\":\"\",\"headers\":{}}}"
    add_inbound "XHTTP" "2444" "vless" "127.0.0.1" "$xhttp_settings" "$xhttp_stream" "3xui-installer-xhttp"

    # 4. VLESS-WS (via nginx)
    local vlessws_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vless-ws@3xui\"}],\"decryption\":\"none\"}"
    local vlessws_stream="{\"network\":\"ws\",\"security\":\"tls\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"wsSettings\":{\"path\":\"/vless\",\"headers\":{}}}"
    add_inbound "VLESS-WebSocket" "2445" "vless" "127.0.0.1" "$vlessws_settings" "$vlessws_stream" "3xui-installer-vless-ws"

    # 5. Trojan-gRPC (via nginx)
    local trojan_settings="{\"clients\":[{\"password\":\"${tpass}\",\"email\":\"trojan@3xui\"}],\"fallbacks\":[]}"
    local trojan_stream="{\"network\":\"grpc\",\"security\":\"tls\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"grpcSettings\":{\"serviceName\":\"trojan\"}}}"
    add_inbound "Trojan-gRPC" "2446" "trojan" "127.0.0.1" "$trojan_settings" "$trojan_stream" "3xui-installer-trojan"

    # 6. VMess-WS (via nginx)
    local vmess_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vmess@3xui\"}]}"
    local vmess_stream="{\"network\":\"ws\",\"security\":\"tls\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"wsSettings\":{\"path\":\"/vmess\",\"headers\":{}}}"
    add_inbound "VMess-WebSocket" "2447" "vmess" "127.0.0.1" "$vmess_settings" "$vmess_stream" "3xui-installer-vmess"

    # 7. Shadowsocks-WS (via nginx)
    local ss_pass=$(openssl rand -base64 16)
    local ss_settings="{\"method\":\"2022-blake3-aes-128-gcm\",\"password\":\"${ss_pass}\",\"network\":\"tcp,udp\",\"clients\":[{\"email\":\"ss@3xui\",\"password\":$(openssl rand -base64 16 | tr -d '=+' | head -c 24),\"subId\":\"\"}]}"
    local ss_stream="{\"network\":\"ws\",\"security\":\"tls\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"wsSettings\":{\"path\":\"/ss\",\"headers\":{}}}"
    add_inbound "Shadowsocks-WS" "2448" "shadowsocks" "127.0.0.1" "$ss_settings" "$ss_stream" "3xui-installer-ss"

    # 8. TUIC (direct QUIC) — совмещенный формат с сертификатом и SNI
    local tuic_settings="{\"server\":{\"certificate\":\"${s_cert}\",\"private_key\":\"${s_key}\",\"congestion_control\":\"bbr\",\"alpn\":[\"h3\"],\"udp_relay_mode\":\"native\",\"zero_rtt_handshake\":false,\"log_level\":\"warn\",\"sni\":\"${pub_host}\"},\"clients\":[{\"uuid\":\"${tuuid}\",\"id\":\"\",\"password\":\"${tupass}\",\"email\":\"tuic@3xui\"}]}"
    add_inbound "TUIC" "$TUIC_PORT" "tuic" "" "$tuic_settings" "{}" "3xui-installer-tuic"

    # 9. MTProto (telegram) via ws behind nginx
    local mtsecret="ee$(openssl rand -hex 16)"
    local mt_settings="{\"users\":[{\"secret\":\"${mtsecret}\",\"email\":\"mtproto@3xui\"}]}"
    local mt_stream="{\"network\":\"ws\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"same\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"wsSettings\":{\"path\":\"/mtproto\",\"headers\":{}}}"
    add_inbound "MTProto-WS" "2449" "mtproto" "127.0.0.1" "$mt_settings" "$mt_stream" "3xui-installer-mtproto"

    # Открываем порты в ufw
    ufw allow "${REALITY_PORT}/tcp" >/dev/null 2>&1 || true
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true
    if [[ -n "$s_cert" && -f "$s_cert" ]]; then
        ufw allow "${HY2_PORT}/udp" >/dev/null 2>&1 || true
        ufw allow "${TUIC_PORT}/udp" >/dev/null 2>&1 || true
    fi

    # Запускаем панель
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2

    local count; count=$(sqlite3 "$XUI_DB" "SELECT COUNT(*) FROM inbounds WHERE tag LIKE '3xui-installer-%';" 2>/dev/null || echo 0)
    info "Создано протоколов: ${C}${count}${NC}"
}

# ── 7. Fail2Ban ────────────────────────────────────────────────────────────
install_fail2ban() {
    step "Установка Fail2Ban"
    if ! command -v fail2ban-server &>/dev/null; then
        apt-get install -y -qq fail2ban >/dev/null 2>&1
    fi
    systemctl enable fail2ban >/dev/null 2>&1
    systemctl start fail2ban >/dev/null 2>&1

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

[nginx-badreq]
enabled = true
port = http,https
filter = nginx-badreq
logpath = /var/log/nginx/access.log
maxretry = 10
bantime = 1800

[nginx-limit-req]
enabled = true
port = http,https
filter = nginx-limit-req
logpath = /var/log/nginx/error.log
maxretry = 5
bantime = 1800

[nginx-limit-req]
JAIL

    mkdir -p /etc/fail2ban/filter.d
    cat > /etc/fail2ban/filter.d/nginx-badreq.conf << 'FILTER'
[Definition]
failregex = ^<HOST> -.*"(GET|POST|HEAD)" .*(\.(php|asp|aspx|jsp|exe)$|\.env|wp-login|wp-admin)
ignoreregex =
FILTER

    cat > /etc/fail2ban/filter.d/nginx-limit-req.conf << 'FILTER'
[Definition]
failregex = ^\s*\[error\] .* limiting requests, .* client: <HOST>,
ignoreregex =
FILTER

    systemctl restart fail2ban >/dev/null 2>&1
    info "Fail2Ban: активны jail-ы (SSH, Nginx)"
}

# ── 8. Настройка подписки ──────────────────────────────────────────────────
configure_subscription() {
    step "Настройка подписки"

    if ! command -v sqlite3 &>/dev/null; then
        err "sqlite3 не найден! Невозможна настройка подписки."
        warn "Установите sqlite3: apt install sqlite3"
        return 0
    fi

    # Останавливаем панель для безопасной записи в БД
    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1

    local sub_port="2096"
    local sub_path="/sub/"

    # Включаем подписку в настройках панели
    upsert_setting "subEnable" "true"
    upsert_setting "subPort" "$sub_port"
    upsert_setting "subPath" "$sub_path"
    upsert_setting "subListen" "0.0.0.0"
    upsert_setting "subJsonPath" "/json/"
    upsert_setting "subJsonEnable" "true"
    upsert_setting "subClashPath" "/owaq9r7z24srfudw/"
    upsert_setting "subEncrypt" "true"
    upsert_setting "subShowInfo" "true"

    # Перезапускаем панель
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2

    local count; count=$(sqlite3 "$XUI_DB" "SELECT COUNT(*) FROM inbounds WHERE tag LIKE '3xui-installer-%';" 2>/dev/null || echo 0)
    info "Подписка настроена: ${C}${count}${NC} инбаундов"
}

# ── 9. Итоговая информация ─────────────────────────────────────────────────
print_summary() {
    step "Установка завершена!"
    local proto_scheme="http"
    [[ "$SSL_MODE" != "none" ]] && proto_scheme="https"

    local panel_url sub_url port_part=""
    if [[ "$SSL_MODE" == "domain" && -n "$domain" ]]; then
        panel_url="https://${domain}${port_part}/panel/"
        sub_url="https://${domain}${port_part}${SUB_PATH}"
    else
        local wbp_display="${PANEL_BASE_PATH%/}"
        [[ -z "$wbp_display" || "$wbp_display" == "/" ]] && wbp_display=""
        panel_url="${proto_scheme}://${real_ip}${port_part}/panel/${wbp_display}/"
        sub_url="${proto_scheme}://${real_ip}${port_part}${SUB_PATH}"
    fi

    echo ""
    echo -e "  ${C}Логин:${NC}     ${USERNAME}"
    echo -e "  ${C}Пароль:${NC}    ${PASSWORD}"
    echo -e "  ${C}Порт:${NC}      ${PANEL_PORT}"
    echo -e "  ${C}URL:${NC}       ${panel_url}"
    echo -e "  ${C}Подписка:${NC}  ${sub_url}"
    if [[ "$SSL_MODE" == "selfsigned" ]]; then
        warn "Self-signed сертификат: в Clash/Incy нужно вручную доверять сертификату."
    fi
    echo
    echo "DONE"
}

# ── Main ───────────────────────────────────────────────────────────────────
main() {
    check_root

    if [[ "${1:-}" == "--uninstall" ]]; then
        # Удаление: панель, подписка, конфиги, сертификаты, маску, ufw правила, логи
        systemctl stop x-ui 2>/dev/null || true
        systemctl disable x-ui 2>/dev/null || true
        rm -f /etc/systemd/system/x-ui.service 2>/dev/null || true
        systemctl daemon-reload 2>/dev/null || true

        rm -f /usr/local/bin/x-ui /usr/bin/x-ui 2>/dev/null || true
        hash -r 2>/dev/null || true

        rm -f /etc/nginx/sites-enabled/3xui-* 2>/dev/null || true
        [[ -f /etc/nginx/nginx.conf.orig ]] && cp -f /etc/nginx/nginx.conf.orig /etc/nginx/nginx.conf 2>/dev/null || true
        rm -f /etc/nginx/nginx.conf.orig 2>/dev/null || true
        systemctl reload nginx 2>/dev/null || true

        rm -rf "${CERT_DIR}" 2>/dev/null || true
        rm -rf /var/www/3xui-mask /var/www/mask-* /var/www/neighbor-mask 2>/dev/null || true

        rm -rf "/usr/local/x-ui" 2>/dev/null || true
        rm -rf "/etc/x-ui" 2>/dev/null || true

        rm -f /etc/fail2ban/filter.d/nginx-badreq.conf /etc/fail2ban/filter.d/nginx-limit-req.conf 2>/dev/null || true
        rm -f /etc/fail2ban/jail.local 2>/dev/null || true
        systemctl restart fail2ban 2>/dev/null || true

        ufw delete allow "${NGINX_PORT}/tcp" 2>/dev/null || true
        ufw delete allow "${REALITY_PORT}/tcp" 2>/dev/null || true
        ufw delete allow "${HY2_PORT}/udp" 2>/dev/null || true
        ufw delete allow "${TUIC_PORT}/udp" 2>/dev/null || true

        rm -f /tmp/3xui_* /var/log/3xui-installer.log 2>/dev/null || true
        rm -f "$INSTALLER_PATH" 2>/dev/null || true

        info "3x-ui полностью удалён."
        info "SSH, Nginx, Fail2Ban, ufw и другие системные сервисы — не тронуты."
        exit 0
    fi

    info "IP сервера: $(get_ip)"

    install_base
    install_3xui
    setup_panel
    setup_ssl
    configure_nginx
    setup_masking
    configure_protocols
    configure_subscription    # <-- Добавляем вызов настройки подписки
    install_fail2ban

    # Сохраняем копию установщика на сервер
    save_installer

    print_summary
}

main "$@"
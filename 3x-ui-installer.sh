#!/usr/bin/env bash
###############################################################################
# 3X-UI Universal Installer — установка одной командой
# 9 протоколов, nginx reverse proxy, SSL, маскировка, блокировка IP, fail2ban
###############################################################################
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

# ── Вспомогательные функции ─────────────────────────────────────────────────
log()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"; }
info() { echo -e "${G}[OK]${NC} $1"; log "INFO: $1"; }
warn() { echo -e "${Y}[!]${NC}  $1"; log "WARN: $1"; }
err()  { echo -e "${R}[✗]${NC}  $1"; log "ERR: $1"; }
step() { echo -e "\n${C}══════════════════════════════════════════${NC}\n${C} $1${NC}\n${C}══════════════════════════════════════════${NC}"; log "=== $1 ==="; }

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

gen_uuid() { cat /proc/sys/kernel/random/uuid 2>/dev/null || python3 -c "import uuid;print(uuid.uuid4())" 2>/dev/null || openssl rand -hex 16 | sed 's/\(.\{8\}\)\(.\{4\}\)\(.\{4\}\)\(.\{4\}\)/\1-\2-\3-\4-/'; }
gen_hex()  { openssl rand -hex "${1:-8}"; }
gen_pass() { openssl rand -base64 32 | tr -dc 'a-zA-Z0-9' | head -c "${1:-16}"; }

get_ip() {
    local ip
    for u in "https://api4.ipify.org" "https://ipv4.icanhazip.com" "https://v4.api.ipinfo.io/ip"; do
        ip=$(curl -4 -s --max-time 4 "$u" 2>/dev/null | tr -d '[:space:]')
        [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] && { echo "$ip"; return; }
    done
    ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}'
}

save_installer() {
    local self="$0"
    if [[ -f "$self" ]]; then
        cp -f "$self" "$INSTALLER_PATH" 2>/dev/null || true
    else
        local url="https://raw.githubusercontent.com/AvocadoINC-CR/3xui-installer/main/3x-ui-installer.sh"
        curl -sSfL "$url" -o "$INSTALLER_PATH" 2>/dev/null || true
    fi
    chmod +x "$INSTALLER_PATH" 2>/dev/null || true
}

# ── 1. Базовые пакеты ──────────────────────────────────────────────────────
install_base() {
    step "Установка базовых пакетов"
    if command -v apt-get &>/dev/null; then
        apt-get update -qq >/dev/null 2>&1
        apt-get install -y -qq curl wget tar cron socat ca-certificates openssl gnupg2 ufw sqlite3 >/dev/null 2>&1
    elif command -v dnf &>/dev/null; then
        dnf install -y -q epel-release curl wget tar cronie socat ca-certificates openssl gnupg2 sqlite >/dev/null 2>&1
    elif command -v yum &>/dev/null; then
        yum install -y -q epel-release curl wget tar cronie socat ca-certificates openssl gnupg2 sqlite >/dev/null 2>&1
    elif command -v pacman &>/dev/null; then
        pacman -Sy --noconfirm --quiet curl wget tar cronie socat ca-certificates openssl gnupg2 sqlite >/dev/null 2>&1
    elif command -v apk &>/dev/null; then
        apk add --no-cache --quiet curl wget tar cronie socat ca-certificates openssl gnupg2 sqlite >/dev/null 2>&1
    fi
    if ! command -v sqlite3 &>/dev/null; then
        err "sqlite3 не установлен — протоколы не будут настроены автоматически."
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

    PANEL_PORT=""; USERNAME=""; PASSWORD=""; PANEL_BASE_PATH="/"
    if [[ -f /etc/x-ui/install-result.env ]]; then
        . /etc/x-ui/install-result.env 2>/dev/null || true
        PANEL_PORT="${XUI_PANEL_PORT:-0}"
        USERNAME="${XUI_USERNAME:-}"
        PASSWORD="${XUI_PASSWORD:-}"
        PANEL_BASE_PATH="${XUI_WEB_BASE_PATH:-/}"
    fi

    # Ждём запуска панели
    local wait_port="${PANEL_PORT:-2095}"
    [[ "$wait_port" == "0" || -z "$wait_port" ]] && wait_port="2095"
    info "Ожидание запуска панели..."
    for i in $(seq 1 30); do
        curl -sk --max-time 2 "http://127.0.0.1:${wait_port}/" >/dev/null 2>&1 && break
        sleep 1
    done

    # Пробуем прочитать из CLI
    if [[ -z "$USERNAME" || -z "$PASSWORD" || ! "$PANEL_PORT" =~ ^[0-9]+$ || "$PANEL_PORT" == "0" ]]; then
        local show; show=$(${XUI_BIN} setting -show true 2>/dev/null || true)
        [[ -z "$USERNAME" ]] && USERNAME=$(echo "$show" | awk -F': ' '/username:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        [[ -z "$PASSWORD" ]] && PASSWORD=$(echo "$show" | awk -F': ' '/password:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        [[ ! "$PANEL_PORT" =~ ^[0-9]+$ || "$PANEL_PORT" == "0" ]] && PANEL_PORT=$(echo "$show" | awk -F': ' '/^port:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
        PANEL_BASE_PATH=$(echo "$show" | awk -F': ' '/webBasePath:/{gsub(/[[:space:]]/,"",$2); print $2; exit}')
    fi

    [[ -z "$USERNAME" ]] && USERNAME="admin_$(gen_pass 8)"
    [[ -z "$PASSWORD" ]] && PASSWORD="$(gen_pass 16)"
    [[ "$PANEL_PORT" =~ ^[0-9]+$ ]] || PANEL_PORT=$(shuf -i 10000-60000 -n 1)
    [[ -z "$PANEL_BASE_PATH" || "$PANEL_BASE_PATH" == "/" ]] && PANEL_BASE_PATH="/"

    echo ""
    echo -e "${B}Настройка панели:${NC}"
    local new_port
    new_port=$(ask "  Порт панели [${PANEL_PORT}]: " "$PANEL_PORT")
    if [[ "$new_port" =~ ^[0-9]+$ ]] && (( new_port >= 1 && new_port <= 65535 )); then
        PANEL_PORT="$new_port"
    else
        warn "Некорректный порт, оставляю ${PANEL_PORT}."
    fi

    info "Применяю настройки панели..."
    ${XUI_BIN} setting -username "$USERNAME" -password "$PASSWORD" -port "$PANEL_PORT" >/dev/null 2>&1 || true
    systemctl restart x-ui >/dev/null 2>&1 || true

    # Ждём готовности панели
    PANEL_PROTO="http"
    for i in $(seq 1 30); do
        if curl -sk --max-time 2 "https://127.0.0.1:${PANEL_PORT}/" >/dev/null 2>&1; then PANEL_PROTO="https"; break; fi
        if curl -s  --max-time 2 "http://127.0.0.1:${PANEL_PORT}/"  >/dev/null 2>&1; then PANEL_PROTO="http";  break; fi
        sleep 1
    done

    info "Панель: ${C}${PANEL_PROTO}://127.0.0.1:${PANEL_PORT}${NC}"
    info "Логин: ${C}${USERNAME}${NC} / Пароль: ${C}${PASSWORD}${NC}"
}

# ── 4. Блокировка IP-диапазонов ────────────────────────────────────────────
block_ips() {
    step "Блокировка IP-диапазонов (ufw)"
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

# ── 5. Установка Nginx ─────────────────────────────────────────────────────
install_nginx() {
    step "Установка Nginx"
    if command -v nginx &>/dev/null; then
        info "Nginx уже установлен."; return 0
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

# ── 6. SSL ─────────────────────────────────────────────────────────────────
setup_ssl() {
    step "Настройка SSL"

    local choice
    domain=""
    SSL_MODE="none"

    echo -e "\n${B}══════════════════════════════════════════${NC}"
    echo -e "${B} Режим подключения:${NC}"
    echo -e "  ${C}1${NC} — Домен (например: panel.example.com) → SSL Let's Encrypt"
    echo -e "  ${C}2${NC} — IP-адрес сервера → Self-signed (подписка может не открыться в Clash)"
    echo -e "  ${C}3${NC} — Self-signed (аналогично пункту 2)"
    echo -e "${B}══════════════════════════════════════════${NC}"
    echo -e "${D}  Let's Encrypt не выпускает сертификаты на IP-адреса.${NC}"
    echo -e "${D}  Для рабочей подписки нужен домен с A-записью на IP сервера.${NC}"
    choice=$(ask "  Ваш выбор [1]: " "1")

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
            systemctl stop x-ui >/dev/null 2>&1 || true
            systemctl stop nginx >/dev/null 2>&1 || true
            sleep 1
            ~/.acme.sh/acme.sh --issue -d "$domain" --standalone --httpport 80 --force 2>/dev/null
            if [[ $? -ne 0 ]]; then
                err "Не удалось выпустить сертификат для ${domain}. Переключаюсь на HTTP."
                SSL_MODE="none"
            else
                local cdir="${CERT_DIR}/${domain}"; mkdir -p "$cdir"
                ~/.acme.sh/acme.sh --installcert -d "$domain" \
                    --key-file "${cdir}/privkey.pem" --fullchain-file "${cdir}/fullchain.pem" \
                    --reloadcmd "systemctl restart x-ui" 2>/dev/null || true
                chmod 600 "${cdir}/privkey.pem" 2>/dev/null; chmod 644 "${cdir}/fullchain.pem" 2>/dev/null
                SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
                SSL_MODE="domain"
                info "SSL выпущен для ${C}${domain}${NC}"
            fi
            # Устанавливаем сертификат в панель (если есть)
            if [[ -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]]; then
                ${XUI_BIN} cert -webCert "${SSL_CERT}" -webCertKey "${SSL_KEY}" >/dev/null 2>&1 || true
                systemctl restart x-ui >/dev/null 2>&1 || true
                sleep 2
            fi
            systemctl start nginx >/dev/null 2>&1 || true
            ;;
        2)
            local sip; sip=$(get_ip)
            info "IP сервера: ${C}${sip}${NC}"
            ufw allow 80/tcp >/dev/null 2>&1 || true
            install_acme
            local cdir="${CERT_DIR}/ip"; mkdir -p "$cdir"
            # Останавливаем nginx — acme.sh standalone нужен порт 80
            systemctl stop nginx >/dev/null 2>&1 || true
            sleep 1
            ~/.acme.sh/acme.sh --issue -d "$sip" --standalone --server letsencrypt \
                --certificate-profile shortlived --days 6 --httpport 80 --force >/dev/null 2>&1
            if [[ $? -ne 0 ]]; then
                warn "Let's Encrypt не выпущен для IP (порт 80 закрыт или лимит). Генерирую self-signed..."
                openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
                    -days 3650 -keyout "${cdir}/privkey.pem" -out "${cdir}/fullchain.pem" \
                    -subj "/CN=${sip}" -addext "subjectAltName=IP:${sip}" 2>/dev/null
                chmod 600 "${cdir}/privkey.pem" 2>/dev/null; chmod 644 "${cdir}/fullchain.pem" 2>/dev/null
                SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
                SSL_MODE="selfsigned"
                info "Self-signed SSL создан для ${C}${sip}${NC}"
                warn "Self-signed сертификат: подписка может не открыться в Clash/Hiddify — нужно вручную доверить сертификат."
            else
                ~/.acme.sh/acme.sh --installcert -d "$sip" \
                    --key-file "${cdir}/privkey.pem" --fullchain-file "${cdir}/fullchain.pem" \
                    --reloadcmd "systemctl restart x-ui" >/dev/null 2>&1 || true
                chmod 600 "${cdir}/privkey.pem" 2>/dev/null; chmod 644 "${cdir}/fullchain.pem" 2>/dev/null
                SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
                SSL_MODE="ip"
                info "IP-сертификат выпущен для ${C}${sip}${NC}"
            fi
            systemctl start nginx >/dev/null 2>&1 || true
            ;;
        3)
            # Генерируем self-signed сертификат (протоколы требуют TLS)
            warn "SSL не выбран — генерирую self-signed сертификат..."
            local cdir="${CERT_DIR}/selfsigned"; mkdir -p "$cdir"
            openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
                -days 3650 -keyout "${cdir}/privkey.pem" -out "${cdir}/fullchain.pem" \
                -subj "/CN=self-signed" 2>/dev/null
            SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
            SSL_MODE="selfsigned"
            info "Self-signed SSL создан"
            warn "Self-signed сертификат: подписка может не открыться в Clash/Hiddify — нужно вручную доверить сертификат."
            ;;
        *)
            # Генерируем self-signed сертификат (протоколы требуют TLS)
            warn "Неверный выбор — генерирую self-signed сертификат..."
            local cdir="${CERT_DIR}/selfsigned"; mkdir -p "$cdir"
            openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
                -days 3650 -keyout "${cdir}/privkey.pem" -out "${cdir}/fullchain.pem" \
                -subj "/CN=self-signed" 2>/dev/null
            SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
            SSL_MODE="selfsigned"
            info "Self-signed SSL создан"
            warn "Self-signed сертификат: подписка может не открыться в Clash/Hiddify — нужно вручную доверить сертификат."
            ;;
    esac

    # Если сертификаты так и не получились — генерируем self-signed
    if [[ -z "${SSL_CERT:-}" || ! -f "${SSL_CERT:-}" ]]; then
        warn "Сертификаты недоступны — генерирую self-signed..."
        local cdir="${CERT_DIR}/selfsigned"; mkdir -p "$cdir"
        openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
            -days 3650 -keyout "${cdir}/privkey.pem" -out "${cdir}/fullchain.pem" \
            -subj "/CN=self-signed" 2>/dev/null
        SSL_CERT="${cdir}/fullchain.pem"; SSL_KEY="${cdir}/privkey.pem"
        SSL_MODE="selfsigned"
    fi

    # Устанавливаем сертификат в панель (если есть)
    if [[ -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]]; then
        ${XUI_BIN} cert -webCert "${SSL_CERT}" -webCertKey "${SSL_KEY}" >/dev/null 2>&1 || true
        systemctl restart x-ui >/dev/null 2>&1 || true
        sleep 2
    fi
}

install_acme() {
    command -v ~/.acme.sh/acme.sh &>/dev/null || {
        curl -sSfL https://get.acme.sh | sh >/dev/null 2>&1
    }
    ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1 || true
}

# ── 7. Nginx config ────────────────────────────────────────────────────────
configure_nginx() {
    step "Настройка Nginx reverse proxy"

    NGINX_PORT=$(ask "Порт Nginx [443]: " "443")
    [[ "$NGINX_PORT" =~ ^[0-9]+$ ]] || NGINX_PORT="443"

    # Открываем порт Nginx в ufw
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true

    rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true
    mkdir -p /etc/nginx/sites-enabled

    # Сохраняем оригинальный nginx.conf для восстановления при удалении
    [[ ! -f /etc/nginx/nginx.conf.orig ]] && cp -f /etc/nginx/nginx.conf /etc/nginx/nginx.conf.orig 2>/dev/null || true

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
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;
    ssl_session_timeout 1d; ssl_session_cache shared:SSL:10m; ssl_session_tickets off;
    add_header X-Frame-Options DENY always;
    add_header X-Content-Type-Options nosniff always;
    gzip on; gzip_vary on; gzip_proxied any; gzip_comp_level 6;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml;
    limit_req_zone $binary_remote_addr zone=general:10m rate=10r/s;
    limit_req_zone $binary_remote_addr zone=api:10m rate=5r/s;
    include /etc/nginx/sites-enabled/*;
}
NGINX_CONF

    # Проксируем к панели: HTTPS если SSL установлен, иначе HTTP
    local panel_proto="http"
    if [[ "$SSL_MODE" != "none" && -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]]; then
        panel_proto="https"
    fi
    local panel_proxy="${panel_proto}://127.0.0.1:${PANEL_PORT}"
    local panel_wbp="${PANEL_BASE_PATH}"
    # Нормализуем webBasePath: убрать ведущий и trailing слэш
    panel_wbp="${panel_wbp#/}"
    panel_wbp="${panel_wbp%/}"
    [[ -z "$panel_wbp" ]] && panel_wbp=""
    # proxy_base — это то, что добавляется к proxy_pass: "" или "/abc"
    local proxy_base="/${panel_wbp}"
    [[ -z "$proxy_base" || "$proxy_base" == "/" ]] && proxy_base=""

    # Проверим что панель доступна перед настройкой nginx
    local panel_ready=0
    local check_proto="http"
    [[ "$SSL_MODE" != "none" && -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]] && check_proto="https"
    for i in $(seq 1 15); do
        curl -sk --max-time 2 "${check_proto}://127.0.0.1:${PANEL_PORT}/" >/dev/null 2>&1 && { panel_ready=1; break; }
        sleep 1
    done
    if [[ $panel_ready -eq 0 ]]; then
        err "Панель не доступна на 127.0.0.1:${PANEL_PORT}!"
        err "Проверьте: systemctl status x-ui"
        err "Будет настроен nginx без прокси панели."
        panel_proxy="${panel_proto}://0.0.0.0:${PANEL_PORT}"
    fi

    local listen_line ssl_lines=""

    if [[ "$SSL_MODE" != "none" && -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]]; then
        listen_line="listen ${NGINX_PORT} ssl http2"
        ssl_lines="ssl_certificate     ${SSL_CERT};\n    ssl_certificate_key ${SSL_KEY};"
    else
        listen_line="listen ${NGINX_PORT}"
    fi

    # Генерируем location-блоки для протоколов через nginx
    local proto_locations=""
    local -A proto_ports=([xhttp]=2444 [vless]=2445 [trojan]=2446 [vmess]=2447 [ss]=2448 [mtproto]=2449)
    for path in xhttp vless trojan vmess ss mtproto; do
        proto_locations+="
    location /${path} {
        proxy_pass http://127.0.0.1:${proto_ports[$path]}/${path};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection \"upgrade\";
    }"
    done

    # Основной серверный блок — панель + протоколы + маскировка
    # Работает и с доменом, и без (server_name _)
    local sn="${domain:-_}"
    local ds=""
    [[ "$sn" == "_" ]] && ds=" default_server"

    # Генерируем весь nginx-конфиг в один проход
    {
        echo "server {"
        echo "    ${listen_line}${ds};"
        echo "    server_name ${sn};"
        echo ""
        echo -e "${ssl_lines}"
        echo ""
        echo "    # Маскировка: статика по умолчанию"
        echo "    root /var/www/3xui-mask;"
        echo "    index index.html;"
        echo ""
        echo "    location / {"
        echo "        try_files \$uri \$uri/ =404;"
        echo "    }"
        echo ""
        echo "    # Панель через Nginx — strip /panel/ и передать дальше"
        echo "    location /panel/ {"
        echo "        rewrite ^/panel/(.*)\$ /\$1 break;"
        echo "        proxy_pass http://127.0.0.1:${PANEL_PORT}/;"
        echo "        proxy_set_header Host \$host;"
        echo "        proxy_set_header X-Real-IP \$remote_addr;"
        echo "        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;"
        echo "        proxy_set_header X-Forwarded-Proto \$scheme;"
        echo "        proxy_http_version 1.1;"
        echo "        proxy_set_header Upgrade \$http_upgrade;"
        echo "        proxy_set_header Connection \"upgrade\";"
        echo "    }"
        echo ""
        echo "    location ${SUB_PATH} {"
        echo "        proxy_pass ${panel_proxy}${proxy_base}${SUB_PATH}/;"
        echo "        proxy_set_header Host \$host;"
        echo "        proxy_set_header X-Real-IP \$remote_addr;"
        echo "        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;"
        echo "        proxy_set_header X-Forwarded-Proto \$scheme;"
        echo "    }"
        echo "${proto_locations}"
        echo ""

        # WBP location (внутри server-блока)
        if [[ -n "$panel_wbp" ]]; then
            echo "    # Прямой доступ к панели по webBasePath"
            echo "    location ~ ^/${panel_wbp}(/.*)\$ {"
            echo "        proxy_pass http://127.0.0.1:${PANEL_PORT}/${panel_wbp}\$1;"
            echo "        proxy_set_header Host \$host;"
            echo "        proxy_set_header X-Real-IP \$remote_addr;"
            echo "        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;"
            echo "        proxy_set_header X-Forwarded-Proto \$scheme;"
            echo "        proxy_http_version 1.1;"
            echo "        proxy_set_header Upgrade \$http_upgrade;"
            echo "        proxy_set_header Connection \"upgrade\";"
            echo "    }"
            echo ""
        fi

        echo "    location ~ /\. { deny all; access_log off; log_not_found off; }"
        echo "}"
    } > /etc/nginx/sites-enabled/3xui-main

    # HTTP→HTTPS redirect при наличии SSL + домена
    if [[ "$SSL_MODE" != "none" && -n "$domain" && -n "${SSL_CERT:-}" ]]; then
        cat > /etc/nginx/sites-enabled/3xui-http-redirect << EOF
server {
    listen 80;
    server_name ${domain};
    location /.well-known/acme-challenge/ { root /var/www/acme-challenge; }
    location / { return 301 https://\$host\$request_uri; }
}
EOF
        mkdir -p /var/www/acme-challenge
    fi

    nginx -t 2>&1 && { systemctl reload nginx; info "Nginx перезагружен."; } || { err "Ошибка конфигурации Nginx!"; nginx -t; }
}

# ── 8. Маскировка ──────────────────────────────────────────────────────────
setup_masking() {
    step "Маскировка сайта"
    mkdir -p /var/www/3xui-mask
    cat > /var/www/3xui-mask/index.html << 'HTML'
<!DOCTYPE html>
<html lang="ru"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Добро пожаловать</title>
<style>
*{margin:0;padding:0;box-sizing:border-box}
body{font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;background:linear-gradient(135deg,#0f0c29,#302b63,#24243e);color:#fff;min-height:100vh;display:flex;align-items:center;justify-content:center}
.c{text-align:center;padding:3em;max-width:600px}
.c h1{font-size:2.5em;margin-bottom:.3em;font-weight:300}
.c .line{width:60px;height:3px;background:#4ecdc4;margin:1em auto}
.c p{color:#aaa;font-size:1.1em;line-height:1.6}
.c .badge{display:inline-block;background:rgba(78,205,196,.15);color:#4ecdc4;padding:.4em 1.2em;border-radius:20px;margin-top:1.5em;font-size:.85em}
</style></head>
<body><div class="c"><h1>Добро пожаловать</h1><div class="line"></div>
<p>Этот сервер настроен и защищён.</p>
<span class="badge">&#9679; Сервис активен</span></div></body></html>
HTML
    info "Маскировочный сайт: ${C}/var/www/3xui-mask${NC}"
    nginx -t 2>&1 && systemctl reload nginx >/dev/null 2>&1 || true
}

# ── 9. Создание протоколов через SQLite ────────────────────────────────────
configure_protocols() {
    step "Настройка 9 протоколов"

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
        local kp; kp=$("$xray_bin" x25519 2>/dev/null || true)
        rprivate=$(echo "$kp" | grep -i 'private' | awk '{print $NF}')
        rpub=$(echo "$kp" | grep -i 'public' | awk '{print $NF}')
    fi
    if [[ -z "$rprivate" ]]; then
        local kp; kp=$(${XUI_BIN} x25519 2>/dev/null || true)
        rprivate=$(echo "$kp" | grep -i 'private' | awk '{print $NF}')
        rpub=$(echo "$kp" | grep -i 'public' | awk '{print $NF}')
    fi
    [[ -z "$rprivate" ]] && warn "Не удалось сгенерировать Reality keypair — REALITY будет работать некорректно"

    local s_cert="${SSL_CERT:-}"
    local s_key="${SSL_KEY:-}"
    local sni="${domain:-www.google.com}"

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
            info "  ${M}${remark}${NC} ✓ (порт ${port})"
        else
            err "  ${remark}: не удалось добавить"
        fi
    }

    # 1. REALITY (direct TCP, XTLS)
    local reality_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"flow\":\"xtls-rprx-vision\",\"email\":\"reality@3xui\"}],\"decryption\":\"none\",\"fallbacks\":[]}"
    local reality_stream="{\"network\":\"tcp\",\"security\":\"reality\",\"externalProxy\":[],\"realitySettings\":{\"show\":false,\"xver\":0,\"dest\":\"${sni}:443\",\"serverNames\":[\"${sni}\"],\"privateKey\":\"${rprivate}\",\"minClient\":\"\",\"maxClient\":\"\",\"maxTimediff\":0,\"shortIds\":[\"${rsk}\"]},\"tcpSettings\":{\"acceptProxyProtocol\":false,\"header\":{\"type\":\"none\"}}}"
    add_inbound "REALITY-Vision" "$REALITY_PORT" "vless" "" "$reality_settings" "$reality_stream" "3xui-installer-reality"

    # 2. Hysteria2 (direct QUIC)
    local hy2_settings="{\"clients\":[{\"password\":\"${huuid}\",\"email\":\"hy2@3xui\"}]}"
    local hy2_stream="{\"network\":\"kcp\",\"security\":\"tls\",\"tlsSettings\":{\"serverName\":\"\",\"minVersion\":\"1.2\",\"maxVersion\":\"1.3\",\"cipherSuites\":\"\",\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}],\"alpn\":[\"h3\"]}}"
    add_inbound "Hysteria2" "$HY2_PORT" "hysteria2" "" "$hy2_settings" "$hy2_stream" "3xui-installer-hy2"

    # 3. XHTTP (via nginx)
    local xhttp_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"xhttp@3xui\"}],\"decryption\":\"none\"}"
    local xhttp_stream="{\"network\":\"xhttp\",\"security\":\"tls\",\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}]},\"xhttpSettings\":{\"path\":\"/xhttp\"}}"
    add_inbound "XHTTP" "2444" "vless" "127.0.0.1" "$xhttp_settings" "$xhttp_stream" "3xui-installer-xhttp"

    # 4. VLESS-WS (via nginx)
    local vlessws_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vless-ws@3xui\"}],\"decryption\":\"none\"}"
    local vlessws_stream="{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}]},\"wsSettings\":{\"path\":\"/vless\",\"headers\":{}}}"
    add_inbound "VLESS-WebSocket" "2445" "vless" "127.0.0.1" "$vlessws_settings" "$vlessws_stream" "3xui-installer-vless-ws"

    # 5. Trojan-gRPC (via nginx)
    local trojan_settings="{\"clients\":[{\"password\":\"${tpass}\",\"email\":\"trojan@3xui\"}],\"fallbacks\":[]}"
    local trojan_stream="{\"network\":\"grpc\",\"security\":\"tls\",\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}]},\"grpcSettings\":{\"serviceName\":\"trojan\"}}"
    add_inbound "Trojan-gRPC" "2446" "trojan" "127.0.0.1" "$trojan_settings" "$trojan_stream" "3xui-installer-trojan"

    # 6. VMess-WS (via nginx)
    local vmess_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vmess@3xui\"}]}"
    local vmess_stream="{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}]},\"wsSettings\":{\"path\":\"/vmess\",\"headers\":{}}}"
    add_inbound "VMess-WebSocket" "2447" "vmess" "127.0.0.1" "$vmess_settings" "$vmess_stream" "3xui-installer-vmess"

    # 7. Shadowsocks (via nginx)
    local ss_settings="{\"clients\":[{\"password\":\"${spass}\",\"email\":\"ss@3xui\",\"method\":\"aes-256-gcm\"}],\"network\":\"tcp,udp\",\"method\":\"aes-256-gcm\",\"password\":\"${spass}\"}"
    local ss_stream="{\"network\":\"ws\",\"security\":\"tls\",\"tlsSettings\":{\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}]},\"wsSettings\":{\"path\":\"/ss\",\"headers\":{}}}"
    add_inbound "Shadowsocks-WS" "2448" "shadowsocks" "127.0.0.1" "$ss_settings" "$ss_stream" "3xui-installer-ss"

    # 8. TUIC (direct QUIC)
    local tuic_settings="{\"clients\":[{\"uuid\":\"${tuuid}\",\"password\":\"${tupass}\",\"email\":\"tuic@3xui\"}]}"
    local tuic_stream="{\"network\":\"kcp\",\"security\":\"tls\",\"tlsSettings\":{\"serverName\":\"\",\"certificates\":[{\"certificateFile\":\"${SSL_CERT}\",\"keyFile\":\"${SSL_KEY}\"}],\"alpn\":[\"h3\"]}}"
    add_inbound "TUIC" "$TUIC_PORT" "tuic" "" "$tuic_settings" "$tuic_stream" "3xui-installer-tuic"

    # 9. MTProto (via nginx)
    local mtsecret; mtsecret="ee$(gen_hex 16)"
    local mt_settings="{\"users\":[{\"secret\":\"${mtsecret}\",\"email\":\"mtproto@3xui\"}]}"
    local mt_stream="{\"network\":\"ws\",\"security\":\"none\",\"wsSettings\":{\"path\":\"/mtproto\",\"headers\":{}}}"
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

# ── 10. Fail2Ban ───────────────────────────────────────────────────────────
install_fail2ban() {
    step "Установка Fail2Ban"
    if ! command -v fail2ban-server &>/dev/null; then
        if command -v apt-get &>/dev/null; then
            apt-get install -y -qq fail2ban >/dev/null 2>&1
        elif command -v dnf &>/dev/null; then
            dnf install -y -q fail2ban >/dev/null 2>&1
        elif command -v yum &>/dev/null; then
            yum install -y -q fail2ban >/dev/null 2>&1
        fi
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

# ── 11. Итоговая информация ────────────────────────────────────────────────
print_summary() {
    step "Установка завершена!"
    local sip; sip=$(get_ip)

    local proto_scheme="http"
    [[ "$SSL_MODE" != "none" ]] && proto_scheme="https"

    local panel_url sub_url port_part=""
    # Показываем порт только если он не стандартный для протокола
    if [[ "$proto_scheme" == "https" && "$NGINX_PORT" != "443" ]]; then
        port_part=":${NGINX_PORT}"
    elif [[ "$proto_scheme" == "http" && "$NGINX_PORT" != "80" ]]; then
        port_part=":${NGINX_PORT}"
    fi

    if [[ "$SSL_MODE" == "domain" && -n "$domain" ]]; then
        panel_url="https://${domain}${port_part}/panel/"
        sub_url="https://${domain}${port_part}${SUB_PATH}"
    else
        # Показываем URL с webBasePath панели (если есть)
        local wbp_display="${PANEL_BASE_PATH%/}"
        [[ -z "$wbp_display" || "$wbp_display" == "/" ]] && wbp_display=""
        panel_url="${proto_scheme}://${sip}${port_part}/panel/${wbp_display}/"
        sub_url="${proto_scheme}://${sip}${port_part}${SUB_PATH}"
    fi

    echo ""
    echo -e "  ${C}Логин:${NC}     ${USERNAME}"
    echo -e "  ${C}Пароль:${NC}    ${PASSWORD}"
    echo -e "  ${C}Порт:${NC}      ${PANEL_PORT}"
    echo -e "  ${C}URL:${NC}       ${panel_url}"
    echo -e "  ${C}Подписка:${NC}  ${sub_url}"
    if [[ "$SSL_MODE" == "selfsigned" ]]; then
        echo -e "  ${Y}Внимание:${NC}  Self-signed сертификат. В Clash/Hiddify нужно вручную доверить сертификат."
    fi
    echo ""
    echo -e "  ${C}Протоколы:${NC}"
    echo -e "    REALITY       → прямой TCP   (порт ${REALITY_PORT})"
    [[ -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]] && echo -e "    Hysteria2     → прямой QUIC  (порт ${HY2_PORT})"
    echo -e "    XHTTP         → nginx /${C}xhttp${NC}"
    echo -e "    VLESS-WS      → nginx /${C}vless${NC}"
    echo -e "    Trojan-gRPC   → nginx /${C}trojan${NC}"
    echo -e "    VMess-WS      → nginx /${C}vmess${NC}"
    echo -e "    Shadowsocks   → nginx /${C}ss${NC}"
    [[ -n "${SSL_CERT:-}" && -f "${SSL_CERT:-}" ]] && echo -e "    TUIC          → прямой QUIC  (порт ${TUIC_PORT})"
    echo -e "    MTProto       → nginx /${C}mtproto${NC}"
    echo ""
    echo -e "  ${C}Команды:${NC}"
    echo -e "    x-ui                                    — меню панели"
    echo -e "    systemctl {start|stop|restart} nginx    — управление Nginx"
    echo -e "    fail2ban-client status                  — статус Fail2Ban"
    echo -e "    ufw status                              — статус файрвола"
    echo ""
    echo -e "  ${C}Удаление:${NC}  sudo 3xui-installer --uninstall"
    echo ""
}

# ── Удаление ───────────────────────────────────────────────────────────────
uninstall() {
    step "Удаление 3x-ui"
    echo -e "${Y}Будет удалено:${NC} панель, конфиги nginx (3xui-*), сертификаты, маскировочные сайты"
    echo -e "${G}Сохранится:${NC}  SSH, другие сертификаты, Nginx/Fail2Ban/ufw (если были установлены ранее)"
    local c
    c=$(ask "Продолжить? [y/N]: " "n")
    c="${c,,}"
    [[ "$c" == "y" ]] || { info "Отменено."; exit 0; }

    # Останавливаем и удаляем 3x-ui
    systemctl stop x-ui 2>/dev/null || true
    systemctl disable x-ui 2>/dev/null || true
    rm -f /etc/systemd/system/x-ui.service 2>/dev/null || true
    systemctl daemon-reload 2>/dev/null || true

    # Удаляем symlink x-ui (официальный установщик создаёт в /usr/local/bin и /usr/bin)
    rm -f /usr/local/bin/x-ui /usr/bin/x-ui 2>/dev/null || true
    hash -r 2>/dev/null || true

    # Nginx: только наши конфиги
    rm -f /etc/nginx/sites-enabled/3xui-* 2>/dev/null || true
    # Восстанавливаем оригинальный nginx.conf
    [[ -f /etc/nginx/nginx.conf.orig ]] && cp -f /etc/nginx/nginx.conf.orig /etc/nginx/nginx.conf 2>/dev/null || true
    rm -f /etc/nginx/nginx.conf.orig 2>/dev/null || true
    systemctl reload nginx 2>/dev/null || true

    # Сертификаты (только наш каталог)
    rm -rf "${CERT_DIR}" 2>/dev/null || true

    # Маскировочные сайты
    rm -rf /var/www/3xui-mask /var/www/mask-* /var/www/neighbor-mask 2>/dev/null || true

    # Панель: бинарник, symlink, база, конфиги
    rm -rf "${XUI_DIR}" 2>/dev/null || true
    rm -rf /etc/x-ui 2>/dev/null || true
    rm -f /etc/systemd/system/x-ui.service 2>/dev/null || true
    systemctl daemon-reload 2>/dev/null || true

    # Fail2ban фильтры и jail
    rm -f /etc/fail2ban/filter.d/nginx-badreq.conf /etc/fail2ban/filter.d/nginx-limit-req.conf 2>/dev/null || true
    rm -f /etc/fail2ban/jail.local 2>/dev/null || true
    systemctl restart fail2ban 2>/dev/null || true

    # UFW: открываем порты которые закрыли
    ufw delete allow "${NGINX_PORT}/tcp" 2>/dev/null || true
    ufw delete allow "${REALITY_PORT}/tcp" 2>/dev/null || true
    ufw delete allow "${HY2_PORT}/udp" 2>/dev/null || true
    ufw delete allow "${TUIC_PORT}/udp" 2>/dev/null || true

    # Лог и временные файлы
    rm -f /tmp/3xui_* /var/log/3xui-installer.log 2>/dev/null || true

    # Собственная копия
    rm -f "$INSTALLER_PATH" 2>/dev/null || true

    info "3x-ui полностью удалён."
    info "SSH, Nginx, Fail2Ban, ufw и другие системные сервисы — не тронуты."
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
    block_ips
    install_nginx
    setup_ssl
    configure_nginx
    setup_masking
    configure_protocols
    install_fail2ban

    # Сохраняем копию установщика на сервер
    save_installer

    print_summary
}

main "$@"

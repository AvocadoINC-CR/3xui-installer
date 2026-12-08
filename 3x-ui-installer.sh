#!/usr/bin/env bash
set -uo pipefail

# ── Цвета ───────────────────────────────────────────────────────────────────
R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; B='\033[0;34m'
C='\033[0;36m'; M='\033[0;35m'; D='\033[2m'; NC='\033[0m'

# ── ЛОГО СТАРТА ──────────────────────────────────────────────────────────────
show_start() {
    clear
    echo -e "${C}
  ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω
 ω                                                                 ω
 ω   Instalador 3x-ui universal v3.12.0          ω
 ω   Автоматическая установка с 9 протоколами   ω
 ω                                                                 ω
 ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω ω
  ${NC}"
    echo ""
    echo -e "${G}Начинаем установку...${NC}"
    echo ""
}


# ── Глобальные переменные ──────────────────────────────────────────────────
INSTALLER_PATH="/usr/local/bin/3xui-installer"
XUI_DIR="/usr/local/x-ui"
XUI_BIN="${XUI_DIR}/x-ui"
XUI_DB="/etc/x-ui/x-ui.db"
CERT_DIR="/root/cert"
LOG="/var/log/3xui-installer.log"
SUB_PATH="/sub/"
SUB_PORT="2097"

REALITY_PORT=""
HY2_PORT="2443"
TUIC_PORT="4430"

# Randomized per-install paths/service names (anti-signature), similar to 3X-UI_KIT style
XHTTP_PATH="/xhttp"
VLESS_WS_PATH="/vless"
TROJAN_GRPC_SERVICE="trojan"
VMESS_WS_PATH="/vmess"
MTPROTO_WS_PATH="/mtproto"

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
WBP=""

# Роль панели: master (основная) или node (узел для подключения к другой панели)
PANEL_ROLE="master"
NODE_API_TOKEN=""

pub_host=""

# ── Функция перезапуска x-ui ──────────────────────────────────────────────
restart_x_ui() {
    systemctl daemon-reload >/dev/null 2>&1 || true
    systemctl restart x-ui >/dev/null 2>&1 || true
    sleep 3
    if ! systemctl is-active --quiet x-ui 2>/dev/null; then
        systemctl start x-ui >/dev/null 2>&1 || true
        sleep 2
    fi
    if ss -tlnp | grep -q ":${PANEL_PORT} "; then
        info "Port ${PANEL_PORT} active"
    else
        warn "Panel port ${PANEL_PORT} not listening yet"
    fi
}

# ── Вспомогательные функции ─────────────────────────────────────────────────
log()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"; }
info() { echo -e "${G}[OK]${NC} $1"; log "INFO: $1"; }
warn() { echo -e "${Y}[!]${NC}  $1"; log "WARN: $1"; }
err()  { echo -e "${R}[✗]${NC}  $1"; log "ERR: $1"; }
step() { echo -e "\n${C}══════════════════════════════════${NC}\n${C} $1${NC}\n${C}════════════════════════════════${NC}"; log "=== $1 ==="; }

# Простая функция-обертка для скрытых этапов (полная заглушка)
stage() {
    :
}

check_root() { [[ $EUID -eq 0 ]] || { err "Нужен root! Запустите через sudo."; exit 1; }; }

# ask с поддержкой AUTO_ANSWERS для non-interactive режима
ask() {
    local prompt="$1" default="${2:-}" var=""
    if [[ -n "${AUTO_ANSWERS+x}" ]]; then
        var="${AUTO_ANSWERS%%$'\\n'*}"
        if [[ "$AUTO_ANSWERS" == *$'\\n'* ]]; then
            AUTO_ANSWERS="${AUTO_ANSWERS#*$'\\n'}"
        else
            AUTO_ANSWERS=""
        fi
        printf "%s%s\\n" "$prompt" "${var:-$default}" >&2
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

gen_uuid() { cat /proc/sys/kernel/random/uuid 2>/dev/null || python3 -c "import uuid;print(uuid.uuid4())" 2>/dev/null || openssl rand -hex 16 | sed 's/\\(.\\{8\\}\\)\\(.\\{4\\}\\)\\(.\\{4\\}\\)\\(.\\{4\\}\\)/\\1-\\2-\\3-\\4-/'; }
gen_hex()  { openssl rand -hex "${1:-8}"; }
gen_pass() { openssl rand -base64 32 | tr -dc 'a-zA-Z0-9' | head -c "${1:-16}"; }

get_ip() {
    local ip=""
    ip=$(hostname -I 2>/dev/null | awk '{print $1}')
    if [[ -z "$ip" ]]; then
        ip=$(curl -4 -sSfL --max-time 5 https://api.ipify.org 2>/dev/null || true)
    fi
    if [[ -z "$ip" ]]; then
        ip=$(curl -4 -sSfL --max-time 5 https://ifconfig.me 2>/dev/null || true)
    fi
    echo "$ip"
}

# Reality SNI candidates (TLS 1.3 + HTTP/2), similar to 3X-UI_KIT approach.
sni_ok() {
    local host="$1"
    echo | timeout 8 openssl s_client -connect "$host:443" -servername "$host" -tls1_3 -alpn h2 2>/dev/null | grep -q "ALPN protocol: h2"
}

pick_reality_sni() {
    local candidates=(dl.google.com www.amazon.com www.samsung.com www.yahoo.com)
    local d
    for d in "${candidates[@]}"; do
        if sni_ok "$d"; then
            echo "$d"
            return 0
        fi
    done
    echo "www.google.com"
}

port_is_busy() {
    local p="$1"
    if command -v ss >/dev/null 2>&1; then
        ss -ltnH 2>/dev/null | awk '{print $4}' | grep -Eq "(^|\\]|:)${p}$" && return 0
        ss -lunH 2>/dev/null | awk '{print $4}' | grep -Eq "(^|\\]|:)${p}$" && return 0
    elif command -v netstat >/dev/null 2>&1; then
        netstat -lntu 2>/dev/null | awk '{print $4}' | grep -Eq "(^|\\]|:)${p}$" && return 0
    fi
    return 1
}

pick_free_port() {
    local avoid_csv="${1:-}" p tries=0
    while [ "$tries" -lt 250 ]; do
        p=$(shuf -i 10000-60000 -n 1)
        tries=$((tries+1))
        case ",${avoid_csv}," in *,"${p}",*) continue ;; esac
        if ! port_is_busy "$p"; then
            echo "$p"
            return 0
        fi
    done
    for p in $(seq 20000 60000); do
        case ",${avoid_csv}," in *,"${p}",*) continue ;; esac
        if ! port_is_busy "$p"; then
            echo "$p"
            return 0
        fi
    done
    return 1
}

get_country_code() {
    local ip="${1:-}" code=""
    if [[ -n "$ip" ]]; then
        code=$(curl -4 -sSfL --max-time 5 "https://ipapi.co/${ip}/country/" 2>/dev/null | tr -d '\r\n' | grep -E '^[A-Z]{2}$' || true)
        if [[ -z "$code" ]]; then
            code=$(curl -4 -sSfL --max-time 5 "https://ipwho.is/${ip}?fields=country_code" 2>/dev/null | sed -n 's/.*"country_code":"\([A-Z][A-Z]\)".*/\1/p' || true)
        fi
        if [[ -z "$code" ]]; then
            code=$(curl -4 -sSfL --max-time 5 "https://ipinfo.io/${ip}/country" 2>/dev/null | tr -d '\r\n' | grep -E '^[A-Z]{2}$' || true)
        fi
        if [[ -z "$code" ]]; then
            code=$(curl -4 -sSfL --max-time 5 "http://ip-api.com/line/${ip}?fields=countryCode" 2>/dev/null | tr -d '\r\n' | grep -E '^[A-Z]{2}$' | head -n1 || true)
        fi
    fi
    # Fallback: let provider detect external IP
    if [[ -z "$code" ]]; then
        code=$(curl -4 -sSfL --max-time 5 "https://ipapi.co/country/" 2>/dev/null | tr -d '\r\n' | grep -E '^[A-Z]{2}$' || true)
    fi
    if [[ -z "$code" ]]; then
        code=$(curl -4 -sSfL --max-time 5 "https://ipwho.is/?fields=country_code" 2>/dev/null | sed -n 's/.*"country_code":"\([A-Z][A-Z]\)".*/\1/p' || true)
    fi
    if [[ -z "$code" ]]; then
        code=$(curl -4 -sSfL --max-time 5 "https://ipinfo.io/country" 2>/dev/null | tr -d '\r\n' | grep -E '^[A-Z]{2}$' || true)
    fi
    echo "${code^^}"
}

flag_from_country_code() {
    local cc="${1:-}"
    cc=$(echo "$cc" | tr '[:lower:]' '[:upper:]')
    [[ "$cc" =~ ^[A-Z]{2}$ ]] || { echo ""; return 0; }
    if command -v python3 >/dev/null 2>&1; then
        python3 -c "cc='$cc'; print(chr(0x1F1E6+ord(cc[0])-65)+chr(0x1F1E6+ord(cc[1])-65), end='')" 2>/dev/null && return 0
    fi
    if command -v python >/dev/null 2>&1; then
        python -c "cc='$cc'; print(chr(0x1F1E6+ord(cc[0])-65)+chr(0x1F1E6+ord(cc[1])-65), end='')" 2>/dev/null && return 0
    fi
    # bash printf \U fallback
    local c1 c2 o1 o2
    c1=$(printf '%d' "'${cc:0:1}")
    c2=$(printf '%d' "'${cc:1:1}")
    o1=$((0x1F1E6 + c1 - 65))
    o2=$((0x1F1E6 + c2 - 65))
    printf "\\U$(printf '%08X' "$o1")\\U$(printf '%08X' "$o2")" 2>/dev/null || true
}

# ── 1. Установка зависимостей ───────────────────────────────────────────────
install_base() {
    stage "Обновление пакетов"
    apt-get update -qq >/dev/null 2>&1 || true
    apt-get install -y -qq curl wget openssl sqlite3 nginx ufw fail2ban python3 >/dev/null 2>&1 || true
    stage "Готово"
}

# ── 2. Установка 3x-ui панели ──────────────────────────────────────────────
install_3xui() {
    stage "Установка 3x-ui"
    if [ ! -f /usr/local/x-ui/x-ui ]; then
        info "Запуск официального установщика 3x-ui (подробный вывод: $LOG)"
        # Upstream installer is interactive and prints its own panel/SSL summary.
        # We suppress it to avoid confusing output; our script applies final settings below.
        bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh) >>"$LOG" 2>&1 <<'ANSWERS'
y
ANSWERS
        if [ ! -f /usr/local/x-ui/x-ui ]; then
            err "3x-ui не установлен. Проверьте лог: $LOG"
            return 1
        fi
        info "3x-ui установлен, применяем собственные настройки..."
    else
        info "3x-ui уже установлен"
    fi
    systemctl stop x-ui >/dev/null 2>&1 || true
}

# ── 3. Настройка панели ────────────────────────────────────────────────────
setup_panel() {
    stage "Настройка панели"
    mkdir -p /etc/x-ui
    DB=/etc/x-ui/x-ui.db
    sqlite3 "$DB" "CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT);" >/dev/null 2>&1 || true
    upsert_setting() {
        local k="$1" v="$2"
        sqlite3 "$DB" "INSERT INTO settings (key,value) SELECT '$k','$v' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='$k'); UPDATE settings SET value='$v' WHERE key='$k';"
    }
    PANEL_PORT=$(ask "Порт панели [2096]: " "2096")
    [[ "$PANEL_PORT" =~ ^[0-9]+$ ]] || PANEL_PORT="2096"
    WBP=$(ask "WebBasePath панели [random]: " "")
    if [[ -z "$WBP" ]]; then
        WBP=$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 18)
    else
        WBP=$(echo "$WBP" | tr -cd 'a-zA-Z0-9_-')
        [[ -z "$WBP" ]] && WBP=$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 18)
    fi
    upsert_setting webPort "$PANEL_PORT"
    upsert_setting webBasePath "/${WBP}/"
    upsert_setting webListen "127.0.0.1"
    upsert_setting webCertFile ""
    upsert_setting webKeyFile ""
    upsert_setting subEnable "true"
    upsert_setting subPort "2097"
    upsert_setting subPath "/sub/"
    upsert_setting subListen "127.0.0.1"
    upsert_setting subDomain ""
    upsert_setting subCertFile ""
    upsert_setting subKeyFile ""
    upsert_setting subURI ""
    upsert_setting subJsonPath "/json/"
    upsert_setting subJsonEnable "true"
    upsert_setting subClashPath "/owaq9r7z24srfudw/"
    upsert_setting subEncrypt "true"
    upsert_setting subShowInfo "true"
    upsert_setting 3xuiInstallerRole "$PANEL_ROLE"
    ADMIN_USER="admin_$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 6)"
    ADMIN_PASS="$(tr -dc 'a-zA-Z0-9' </dev/urandom | head -c 14)"
    /usr/local/x-ui/x-ui setting -username "$ADMIN_USER" -password "$ADMIN_PASS" >/dev/null 2>&1 || true
    USERNAME="$ADMIN_USER"
    PASSWORD="$ADMIN_PASS"
    PANEL_BASE_PATH="${WBP}"
}

# ── 4. SSL сертификат ──────────────────────────────────────────────────────
setup_ssl() {
    stage "Настройка SSL"
    local cdir="${CERT_DIR}/ip"
    mkdir -p "$cdir"

    domain=$(ask "Домен (пусто = только IP): " "${domain:-}")
    domain="${domain#https://}"; domain="${domain#http://}"; domain="${domain%%/*}"
    domain="${domain#.}"; domain="${domain%.}"

    local host="${domain:-$real_ip}"

    if [[ -n "$domain" ]]; then
        if [[ -s "/root/.acme.sh/${domain}_ecc/fullchain.cer" && -s "/root/.acme.sh/${domain}_ecc/${domain}.key" ]]; then
            info "Найден существующий LE-сертификат, переиспользуем..."
            cp -f "/root/.acme.sh/${domain}_ecc/fullchain.cer" "$cdir/fullchain.pem"
            cp -f "/root/.acme.sh/${domain}_ecc/${domain}.key" "$cdir/privkey.pem"
            SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
            SSL_MODE="domain"
        else
            local acme_email="admin@${domain}"
            systemctl stop nginx >/dev/null 2>&1 || true
            sleep 1
            if [[ ! -x "$HOME/.acme.sh/acme.sh" ]]; then
                curl -sSfL https://get.acme.sh | sh -s email="$acme_email" >/dev/null 2>&1 || true
            fi
            ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1 || true
            # Reset stale LE account (e.g. forbidden example.com email) so registration uses a valid email
            rm -rf "$HOME/.acme.sh/ca/acme-v02.api.letsencrypt.org" 2>/dev/null || true
            ~/.acme.sh/acme.sh --register-account -m "$acme_email" --server letsencrypt >>"$LOG" 2>&1 || true
            ~/.acme.sh/acme.sh --issue -d "$domain" --standalone --server letsencrypt \
                --httpport 80 --force >>"$LOG" 2>&1
            if [[ $? -ne 0 ]]; then
                warn "Let's Encrypt не выдал сертификат. Генерирую self-signed..."
                openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
                    -days 3650 -keyout "$cdir/privkey.pem" -out "$cdir/fullchain.pem" \
                    -subj "/CN=${domain}" -addext "subjectAltName=DNS:${domain}" 2>/dev/null
                chmod 600 "$cdir/privkey.pem" 2>/dev/null; chmod 644 "$cdir/fullchain.pem" 2>/dev/null
                SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
                SSL_MODE="selfsigned"
                warn "Self-signed SSL: клиентам нужно доверить сертификат."
            else
                ~/.acme.sh/acme.sh --installcert -d "$domain" --ecc \
                    --key-file "$cdir/privkey.pem" --fullchain-file "$cdir/fullchain.pem" \
                    --reloadcmd "systemctl reload nginx" >>"$LOG" 2>&1 || true
                chmod 600 "$cdir/privkey.pem" 2>/dev/null; chmod 644 "$cdir/fullchain.pem" 2>/dev/null
                SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
                SSL_MODE="domain"
            fi
        fi
    else
        # No domain: try trusted cert for nip.io/sslip.io hostname first (works without owning a domain),
        # then LE IP cert (short-lived), then self-signed fallback.
        local le_ok=0
        if [[ -n "$real_ip" ]]; then
            # Reuse existing sslip/nip cert if present
            for d in "${real_ip}.sslip.io" "${real_ip}.nip.io"; do
                if [[ -s "/root/.acme.sh/${d}_ecc/fullchain.cer" && -s "/root/.acme.sh/${d}_ecc/${d}.key" ]]; then
                    cp -f "/root/.acme.sh/${d}_ecc/fullchain.cer" "$cdir/fullchain.pem"
                    cp -f "/root/.acme.sh/${d}_ecc/${d}.key" "$cdir/privkey.pem"
                    SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
                    SSL_MODE="domain"
                    domain="$d"
                    host="$d"
                    le_ok=1
                    info "Найден существующий LE-сертификат для ${d}, переиспользуем."
                    break
                fi
            done

            if [[ "$le_ok" -ne 1 ]]; then
                local acme_email="admin@${real_ip}.sslip.io"
                systemctl stop nginx >/dev/null 2>&1 || true
                sleep 1
                if [[ ! -x "$HOME/.acme.sh/acme.sh" ]]; then
                    curl -sSfL https://get.acme.sh | sh -s email="$acme_email" >/dev/null 2>&1 || true
                fi
                ~/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1 || true
                # Fix bad/forbidden account email from previous runs (e.g. example.com)
                rm -rf "$HOME/.acme.sh/ca/acme-v02.api.letsencrypt.org" 2>/dev/null || true
                ~/.acme.sh/acme.sh --register-account -m "$acme_email" --server letsencrypt >>"$LOG" 2>&1 || true

                # Try sslip.io / nip.io (normal domain cert, trusted by Android clients)
                for d in "${real_ip}.sslip.io" "${real_ip}.nip.io"; do
                    info "Пробуем получить Let's Encrypt сертификат для ${d}..."
                    ~/.acme.sh/acme.sh --issue -d "$d" --standalone --server letsencrypt \
                        --httpport 80 --force >>"$LOG" 2>&1
                    if [[ $? -eq 0 && -s "/root/.acme.sh/${d}_ecc/fullchain.cer" ]]; then
                        ~/.acme.sh/acme.sh --installcert -d "$d" --ecc \
                            --key-file "$cdir/privkey.pem" --fullchain-file "$cdir/fullchain.pem" \
                            --reloadcmd "systemctl reload nginx" >>"$LOG" 2>&1 || true
                        if [[ -s "$cdir/fullchain.pem" && -s "$cdir/privkey.pem" ]]; then
                            SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
                            SSL_MODE="domain"
                            domain="$d"
                            host="$d"
                            le_ok=1
                            info "LE сертификат установлен для ${d} (доверенный)."
                            break
                        fi
                    fi
                done

                # Try LE IP short-lived cert as next fallback
                if [[ "$le_ok" -ne 1 ]]; then
                    if [[ -s "/root/.acme.sh/${real_ip}_ecc/fullchain.cer" && -s "/root/.acme.sh/${real_ip}_ecc/${real_ip}.key" ]]; then
                        cp -f "/root/.acme.sh/${real_ip}_ecc/fullchain.cer" "$cdir/fullchain.pem"
                        cp -f "/root/.acme.sh/${real_ip}_ecc/${real_ip}.key" "$cdir/privkey.pem"
                        SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
                        SSL_MODE="ip"
                        le_ok=1
                        info "Найден существующий LE IP-сертификат, переиспользуем."
                    else
                        info "Пробуем получить Let's Encrypt сертификат для IP (${real_ip})..."
                        ~/.acme.sh/acme.sh --issue -d "$real_ip" --standalone --server letsencrypt \
                            --certificate-profile shortlived --days 6 --httpport 80 --force >>"$LOG" 2>&1
                        if [[ $? -eq 0 && -s "/root/.acme.sh/${real_ip}_ecc/fullchain.cer" ]]; then
                            ~/.acme.sh/acme.sh --installcert -d "$real_ip" --ecc \
                                --key-file "$cdir/privkey.pem" --fullchain-file "$cdir/fullchain.pem" \
                                --reloadcmd "systemctl reload nginx" >>"$LOG" 2>&1 || true
                            if [[ -s "$cdir/fullchain.pem" && -s "$cdir/privkey.pem" ]]; then
                                SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
                                SSL_MODE="ip"
                                le_ok=1
                                info "LE IP-сертификат установлен (short-lived)."
                            fi
                        fi
                    fi
                fi
            fi
        fi

        if [[ "$le_ok" -ne 1 ]]; then
            warn "Не удалось получить доверенный сертификат. Генерирую self-signed..."
            openssl req -x509 -nodes -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
                -days 3650 -keyout "$cdir/privkey.pem" -out "$cdir/fullchain.pem" \
                -subj "/CN=${host}" -addext "subjectAltName=IP:${host}" 2>/dev/null
            chmod 600 "$cdir/privkey.pem" 2>/dev/null; chmod 644 "$cdir/fullchain.pem" 2>/dev/null
            SSL_CERT="$cdir/fullchain.pem"; SSL_KEY="$cdir/privkey.pem"
            SSL_MODE="selfsigned"
            warn "Self-signed SSL: Incy/браузер могут отклонять HTTPS (нужен домен или доверенный cert)."
        fi
    fi

    chmod 644 "$SSL_CERT" 2>/dev/null || true; chmod 600 "$SSL_KEY" 2>/dev/null || true
}

# ── 5. Nginx reverse proxy ──────────────────────────────────────────────────
configure_nginx() {
    stage "Настройка Nginx"
    NGINX_PORT=$(ask "Порт Nginx [443]: " "443")
    [[ "$NGINX_PORT" =~ ^[0-9]+$ ]] || NGINX_PORT="443"
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true
    ufw allow 80/tcp >/dev/null 2>&1 || true
    rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true
    mkdir -p /etc/nginx/sites-enabled /var/www/3xui-mask
    generate_mask_site /var/www/3xui-mask/index.html
}

# ── 6. Создание inbounds через SQLite ───────────────────────────────────────
configure_protocols() {
    stage "Настройка 9 протоколов"
    if ! command -v sqlite3 &>/dev/null; then
        err "sqlite3 не найден!"
        return 1
    fi
    if [[ ! -f "$XUI_DB" ]]; then
        err "База данных не найдена!"
        return 1
    fi
    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1
    local real_ip; real_ip=$(get_ip)
    local country_code; country_code=$(get_country_code "$real_ip")
    local country_flag; country_flag=$(flag_from_country_code "$country_code")
    local remark_prefix=""
    if [[ -n "$country_flag" ]]; then
        remark_prefix="${country_flag} "
    elif [[ -n "$country_code" ]]; then
        remark_prefix="[${country_code}] "
    fi
    local pub_host="${domain:-$real_ip}"
    local reality_sni
    reality_sni=$(pick_reality_sni)
    info "REALITY SNI: ${reality_sni}"

    # Pick ports safely (avoid collisions with panel/nginx/sub and already-used ports)
    local reserved_ports="80,443,${PANEL_PORT:-2096},${SUB_PORT:-2097},${NGINX_PORT:-443},2444,2445,2446,2447,2448,2449"
    REALITY_PORT=$(pick_free_port "${reserved_ports},${HY2_PORT:-2443},${TUIC_PORT:-4430}") || REALITY_PORT=$(shuf -i 10000-60000 -n 1)
    reserved_ports="${reserved_ports},${REALITY_PORT}"

    # Keep HY2/TUIC defaults when free; otherwise pick alternatives
    if port_is_busy "${HY2_PORT:-2443}" || [[ ",${reserved_ports}," == *",${HY2_PORT:-2443},"* ]]; then
        HY2_PORT=$(pick_free_port "${reserved_ports},${TUIC_PORT:-4430}") || HY2_PORT="2443"
    fi
    reserved_ports="${reserved_ports},${HY2_PORT}"

    if port_is_busy "${TUIC_PORT:-4430}" || [[ ",${reserved_ports}," == *",${TUIC_PORT:-4430},"* ]]; then
        TUIC_PORT=$(pick_free_port "${reserved_ports}") || TUIC_PORT="4430"
    fi
    reserved_ports="${reserved_ports},${TUIC_PORT}"

    local ss_port
    ss_port=$(pick_free_port "${reserved_ports}") || ss_port=$(shuf -i 10000-60000 -n 1)

    # Randomized paths/service names (like 3X-UI_KIT style) to avoid fixed signatures
    XHTTP_PATH="/$(openssl rand -hex 5)"
    VLESS_WS_PATH="/$(openssl rand -hex 5)"
    TROJAN_GRPC_SERVICE="$(openssl rand -hex 4)"
    VMESS_WS_PATH="/$(openssl rand -hex 5)"
    MTPROTO_WS_PATH="/$(openssl rand -hex 5)"

    local vuuid; vuuid=$(gen_uuid)
    local huuid; huuid=$(gen_uuid)
    local tuuid; tuuid=$(gen_uuid)
    local tpass; tpass=$(gen_pass 16)
    local spass; spass=$(gen_pass 16)
    local tupass; tupass=$(gen_pass 16)
    local rsk; rsk=$(gen_hex 8)
    local rprivate="" rpub=""
    local xray_bin="${XUI_DIR}/bin/xray-linux-amd64"
    [[ ! -f "$xray_bin" ]] && xray_bin="${XUI_DIR}/bin/xray-linux-arm64-v8a"
    [[ ! -f "$xray_bin" ]] && xray_bin=$(find "${XUI_DIR}/bin/" -name 'xray-linux-*' -type f 2>/dev/null | head -1)
    if [[ -n "$xray_bin" && -f "$xray_bin" ]]; then
        local kp; kp="$("$xray_bin" x25519 2>/dev/null || true)"
        rprivate=$(echo "$kp" | grep -iE 'private' | awk -F: '{gsub(/^[ \t]+|[ \t]+$/, "", $NF); print $NF}' | awk '{print $NF}')
        rpub=$(echo "$kp" | grep -iE 'password|public' | awk -F: '{gsub(/^[ \t]+|[ \t]+$/, "", $NF); print $NF}' | awk '{print $NF}')
    fi
    [[ -z "$rprivate" ]] && warn "Не удалось сгенерировать Reality keypair"
    [[ -z "$rpub" ]] && warn "Не удалось получить Reality public key (pbk)"
    sqlite3 "$XUI_DB" "CREATE TABLE IF NOT EXISTS inbounds (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER DEFAULT 1, up INTEGER DEFAULT 0, down INTEGER DEFAULT 0, total INTEGER DEFAULT 0, remark TEXT, enable INTEGER DEFAULT 1, expiry_time INTEGER DEFAULT 0, listen TEXT DEFAULT '', port INTEGER, protocol TEXT, settings TEXT, stream_settings TEXT, tag TEXT DEFAULT '', sniffing TEXT DEFAULT '{\"enabled\":true,\"destOverride\":[\"http\",\"tls\"]}', allocate TEXT DEFAULT '{\"strategy\":\"always\",\"refresh\":5,\"concurrency\":3}');" 2>/dev/null || true
    sqlite3 "$XUI_DB" "DELETE FROM inbounds WHERE tag LIKE '3xui-installer-%';" 2>/dev/null || true
    add_inbound() {
        local remark="${1:-}" port="${2:-}" proto="${3:-}" listen_addr="${4:-}" settings="${5:-}" stream="${6:-}" tag="${7:-}"
        local sql_remark sql_listen sql_proto sql_settings sql_stream sql_tag
        sql_remark=${remark//\'/\'\'}
        sql_listen=${listen_addr//\'/\'\'}
        sql_proto=${proto//\'/\'\'}
        sql_settings=${settings//\'/\'\'}
        sql_stream=${stream//\'/\'\'}
        sql_tag=${tag//\'/\'\'}
        sqlite3 "$XUI_DB" "INSERT INTO inbounds (user_id, remark, enable, listen, port, protocol, settings, stream_settings, tag, sniffing) VALUES (1, '${sql_remark}', 1, '${sql_listen}', ${port}, '${sql_proto}', '${sql_settings}', '${sql_stream}', '${sql_tag}', '{\"enabled\":true,\"destOverride\":[\"http\",\"tls\",\"quic\"],\"metadataOnly\":false,\"routeOnly\":false}');" 2>/dev/null
        if [[ $? -eq 0 ]]; then
            info "  ${M}${remark}${NC} ✓ (порт ${port})"
        else
            err "  ${remark}: не удалось добавить"
        fi
    }
    local s_cert="${SSL_CERT:-}" s_key="${SSL_KEY:-}"
    local reality_settings reality_stream hy2_settings hy2_stream xhttp_settings xhttp_stream vlessws_settings vlessws_stream trojan_settings trojan_stream vmess_settings vmess_stream ss_settings ss_stream tuic_settings mt_settings mt_stream
    reality_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"flow\":\"xtls-rprx-vision\",\"email\":\"reality@3xui\"}],\"decryption\":\"none\",\"fallbacks\":[]}"
    reality_stream="{\"network\":\"tcp\",\"security\":\"reality\",\"realitySettings\":{\"show\":false,\"xver\":0,\"dest\":\"${reality_sni}:443\",\"target\":\"${reality_sni}:443\",\"serverNames\":[\"${reality_sni}\"],\"privateKey\":\"${rprivate}\",\"publicKey\":\"${rpub}\",\"settings\":{\"publicKey\":\"${rpub}\",\"fingerprint\":\"chrome\",\"serverName\":\"\",\"spiderX\":\"/\"},\"minClient\":\"\",\"maxClient\":\"\",\"maxTimediff\":0,\"shortIds\":[\"${rsk}\"]},\"tcpSettings\":{\"acceptProxyProtocol\":false,\"header\":{\"type\":\"none\"}}}"
    add_inbound "${remark_prefix}REALITY-Vision" "$REALITY_PORT" "vless" "" "$reality_settings" "$reality_stream" "3xui-installer-reality"
    hy2_settings="{\"version\":2,\"clients\":[{\"email\":\"hy2@3xui\",\"auth\":\"${huuid}\",\"subId\":\"\"}]}"
    hy2_stream="{\"network\":\"hysteria\",\"security\":\"tls\",\"tlsSettings\":{\"serverName\":\"${pub_host}\",\"minVersion\":\"1.2\",\"maxVersion\":\"1.3\",\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"hysteriaSettings\":{\"version\":2}}"
    add_inbound "${remark_prefix}Hysteria2" "$HY2_PORT" "hysteria" "" "$hy2_settings" "$hy2_stream" "3xui-installer-hy2"
    # Nginx-proxied inbounds: TLS is terminated by nginx, backend must be plain (no TLS).
    xhttp_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"xhttp@3xui\"}],\"decryption\":\"none\"}"
    xhttp_stream="{\"network\":\"xhttp\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"xhttpSettings\":{\"path\":\"${XHTTP_PATH}\",\"host\":\"\",\"headers\":{}}}"
    add_inbound "${remark_prefix}XHTTP" "2444" "vless" "127.0.0.1" "$xhttp_settings" "$xhttp_stream" "3xui-installer-xhttp"
    vlessws_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vless-ws@3xui\"}],\"decryption\":\"none\"}"
    vlessws_stream="{\"network\":\"ws\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"wsSettings\":{\"path\":\"${VLESS_WS_PATH}\",\"headers\":{}}}"
    add_inbound "${remark_prefix}VLESS-WebSocket" "2445" "vless" "127.0.0.1" "$vlessws_settings" "$vlessws_stream" "3xui-installer-vless-ws"
    trojan_settings="{\"clients\":[{\"password\":\"${tpass}\",\"email\":\"trojan@3xui\"}],\"fallbacks\":[]}"
    trojan_stream="{\"network\":\"grpc\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"grpcSettings\":{\"serviceName\":\"${TROJAN_GRPC_SERVICE}\",\"multiMode\":false}}"
    add_inbound "${remark_prefix}Trojan-gRPC" "2446" "trojan" "127.0.0.1" "$trojan_settings" "$trojan_stream" "3xui-installer-trojan"
    vmess_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"vmess@3xui\"}]}"
    vmess_stream="{\"network\":\"ws\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"wsSettings\":{\"path\":\"${VMESS_WS_PATH}\",\"headers\":{}}}"
    add_inbound "${remark_prefix}VMess-WebSocket" "2447" "vmess" "127.0.0.1" "$vmess_settings" "$vmess_stream" "3xui-installer-vmess"
    ss_settings="{\"method\":\"chacha20-ietf-poly1305\",\"password\":\"${spass}\",\"network\":\"tcp,udp\",\"clients\":[{\"email\":\"ss@3xui\",\"password\":\"${spass}\",\"method\":\"chacha20-ietf-poly1305\"}]}"
    ss_stream="{\"network\":\"tcp\",\"security\":\"none\"}"
    add_inbound "${remark_prefix}Shadowsocks" "$ss_port" "shadowsocks" "" "$ss_settings" "$ss_stream" "3xui-installer-ss"
    ufw allow "${ss_port}/tcp" >/dev/null 2>&1 || true
    ufw allow "${ss_port}/udp" >/dev/null 2>&1 || true
    tuic_settings="{\"server\":{\"certificate\":\"${s_cert}\",\"private_key\":\"${s_key}\",\"congestion_control\":\"bbr\",\"alpn\":[\"h3\"],\"udp_relay_mode\":\"native\",\"zero_rtt_handshake\":false,\"log_level\":\"warn\",\"sni\":\"${pub_host}\"},\"clients\":[{\"uuid\":\"${tuuid}\",\"id\":\"\",\"password\":\"${tupass}\",\"email\":\"tuic@3xui\"}]}"
    add_inbound "${remark_prefix}TUIC" "$TUIC_PORT" "tuic" "" "$tuic_settings" "{}" "3xui-installer-tuic"
    mtsecret="ee$(openssl rand -hex 16)"
    mt_settings="{\"users\":[{\"secret\":\"${mtsecret}\",\"email\":\"mtproto@3xui\"}]}"
    mt_stream="{\"network\":\"ws\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"same\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"wsSettings\":{\"path\":\"${MTPROTO_WS_PATH}\",\"headers\":{}}}"
    add_inbound "${remark_prefix}MTProto-WS" "2449" "mtproto" "127.0.0.1" "$mt_settings" "$mt_stream" "3xui-installer-mtproto"
    ufw allow "${REALITY_PORT}/tcp" >/dev/null 2>&1 || true
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true
    [[ -n "$s_cert" && -f "$s_cert" ]] && ufw allow "${HY2_PORT}/udp" >/dev/null 2>&1 || true && ufw allow "${TUIC_PORT}/udp" >/dev/null 2>&1 || true
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2
    local count; count=$(sqlite3 "$XUI_DB" "SELECT COUNT(*) FROM inbounds WHERE tag LIKE '3xui-installer-%';" 2>/dev/null || echo 0)
    info "Создано протоколов: ${C}${count}${NC}"
}

# ── 7. Fail2Ban ────────────────────────────────────────────────────────────
install_fail2ban() {
    stage "Установка Fail2Ban"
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
JAIL
mkdir -p /etc/fail2ban/filter.d

cat > /etc/fail2ban/filter.d/nginx-limit-req.conf << 'FILTER'
[Definition]
failregex = ^\s*\[error\] .* limiting requests, .* client: <HOST>,
ignoreregex=
FILTER
systemctl restart fail2ban >/dev/null 2>&1 || true
info "Fail2Ban: активны jail-ы (SSH, Nginx)"
}

# ── 8. Правило маршрутизации: блокировка рекламы ───────────────────────────
configure_routing_block_ads() {
    stage "Настройка блокировки рекламы"
    if ! command -v python3 >/dev/null 2>&1; then
        warn "python3 не найден, пропускаю правило блокировки рекламы"
        return 0
    fi
    if [[ ! -f "$XUI_DB" ]]; then
        warn "База 3x-ui не найдена, пропускаю правило блокировки рекламы"
        return 0
    fi
    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1
    python3 - "$XUI_DB" >>"$LOG" 2>&1 <<'PY'
import json, sqlite3, sys

db = sys.argv[1]
con = sqlite3.connect(db)
cur = con.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT)")
cur.execute("SELECT value FROM settings WHERE key='xrayTemplateConfig' LIMIT 1")
row = cur.fetchone()
if not row or not row[0]:
    print("NO_XRAY_TEMPLATE")
    raise SystemExit(0)

cfg = json.loads(row[0])

# Ensure outbounds exist and include blocked/direct tags.
outbounds = cfg.setdefault("outbounds", [])
if not isinstance(outbounds, list):
    outbounds = []
    cfg["outbounds"] = outbounds

def has_tag(tag):
    return any(isinstance(o, dict) and o.get("tag") == tag for o in outbounds)

if not has_tag("direct"):
    outbounds.insert(0, {"protocol": "freedom", "settings": {}, "tag": "direct"})
if not has_tag("blocked"):
    outbounds.append({"protocol": "blackhole", "settings": {}, "tag": "blocked"})

routing = cfg.setdefault("routing", {})
if not isinstance(routing, dict):
    routing = {}
    cfg["routing"] = routing
rules = routing.setdefault("rules", [])
if not isinstance(rules, list):
    rules = []
    routing["rules"] = rules

new_rule = {
    "type": "field",
    "domain": ["geosite:category-ads-all"],
    "outboundTag": "blocked"
}

def is_ads_block_rule(r):
    return isinstance(r, dict) and r.get("outboundTag") == "blocked" and "geosite:category-ads-all" in (r.get("domain") or [])

# Remove duplicates of the same rule.
rules = [r for r in rules if not is_ads_block_rule(r)]

# Insert above geoip:private / bittorrent rules, but keep API rule at top if present.
insert_at = len(rules)
for i, r in enumerate(rules):
    if not isinstance(r, dict):
        continue
    inbound_tags = r.get("inboundTag") or []
    ips = r.get("ip") or []
    protocols = r.get("protocol") or []
    if "api" in inbound_tags:
        continue
    if "geoip:private" in ips or "bittorrent" in protocols:
        insert_at = i
        break

rules.insert(insert_at, new_rule)
routing["rules"] = rules
cfg["routing"] = routing

val = json.dumps(cfg, ensure_ascii=False, separators=(",", ":"))
cur.execute("UPDATE settings SET value=? WHERE key='xrayTemplateConfig'", (val,))
if cur.rowcount == 0:
    cur.execute("INSERT INTO settings (key,value) VALUES ('xrayTemplateConfig', ?)", (val,))
con.commit()
print("OK")
PY
    local rc=$?
    if [[ $rc -eq 0 ]]; then
        info "Правило маршрутизации добавлено: Block Ads (geosite:category-ads-all -> blocked)"
    else
        warn "Не удалось добавить правило блокировки рекламы (см. $LOG)"
    fi
}

# ── 9. Настройка подписки ──────────────────────────────────────────────────
configure_subscription() {
    stage "Настройка подписки"
    if ! command -v sqlite3 &>/dev/null; then
        err "sqlite3 не найден!"
        return 0
    fi
    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1
    local sub_port="${SUB_PORT:-2097}"
    local sub_path="${SUB_PATH:-/sub/}"
    [[ "$sub_path" == */ ]] || sub_path="${sub_path}/"
    [[ "$sub_path" == /* ]] || sub_path="/${sub_path}"
    local public_host="${domain:-$real_ip}"
    local sub_scheme="https"
    local sub_port_suffix=""
    if [[ "${NGINX_PORT:-443}" != "443" ]]; then
        sub_port_suffix=":${NGINX_PORT}"
    fi
    # 3x-ui uses subURI as the public base; include /sub/ so generated links are correct
    # even on versions that append client token directly to subURI.
    # Use HTTPS (not HTTP): Android clients like Incy block cleartext HTTP by default.
    local sub_uri="${sub_scheme}://${public_host}${sub_port_suffix}${sub_path}"
    upsert_setting() {
        local k="$1" v="$2"
        sqlite3 "$XUI_DB" "INSERT INTO settings (key,value) SELECT '$k','$v' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='$k'); UPDATE settings SET value='$v' WHERE key='$k';"
    }
    upsert_setting "subEnable" "true"
    upsert_setting "subPort" "$sub_port"
    upsert_setting "subPath" "$sub_path"
    upsert_setting "subListen" "127.0.0.1"
    upsert_setting "subDomain" "${public_host}"
    upsert_setting "subURI" "$sub_uri"
    upsert_setting "subJsonPath" "/json/"
    upsert_setting "subJsonURI" "${sub_scheme}://${public_host}${sub_port_suffix}/json/"
    upsert_setting "subJsonEnable" "true"
    upsert_setting "subClashPath" "/owaq9r7z24srfudw/"
    upsert_setting "subEncrypt" "false"
    upsert_setting "subShowInfo" "true"
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2
    local count; count=$(sqlite3 "$XUI_DB" "SELECT COUNT(*) FROM inbounds WHERE tag LIKE '3xui-installer-%';" 2>/dev/null || echo 0)
    info "Подписка настроена: ${C}${count}${NC} инбаундов (база: ${sub_uri})"
}

# ── 8b. Роль панели: API-токен для подключения узла к основной панели ──────
configure_panel_role() {
    if [[ "${PANEL_ROLE}" != "node" ]]; then
        info "Роль панели: master (основная). Узлы добавляются через Nodes → Add node."
        return 0
    fi
    stage "Создание API-токена узла (scope: admin)"
    systemctl start x-ui >/dev/null 2>&1 || true
    local i=0
    while [[ $i -lt 15 ]]; do
        if ss -tlnp 2>/dev/null | grep -q ":${PANEL_PORT} "; then
            break
        fi
        sleep 1
        i=$((i + 1))
    done

    NODE_API_TOKEN=""
    local xui_bin="/usr/local/x-ui/x-ui"
    [[ -x "$xui_bin" ]] || xui_bin=$(command -v x-ui 2>/dev/null || true)

    # Основной путь: официальная CLI-команда 3x-ui (plaintext возвращается только при создании)
    if [[ -n "$xui_bin" && -x "$xui_bin" ]]; then
        NODE_API_TOKEN=$("$xui_bin" setting -getApiToken -tokenName=3xui-installer-node -tokenScope=admin 2>>"$LOG" \
            | sed -n 's/^apiToken:[[:space:]]*//p' | tail -n 1 | tr -d '[:space:]')
    fi

    # Fallback: вставляем SHA-256 хеш токена напрямую в базу панели
    if [[ -z "$NODE_API_TOKEN" ]]; then
        local pt h now
        pt=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 48)
        h=$(printf '%s' "$pt" | sha256sum | awk '{print $1}')
        now=$(date +%s)
        if [[ -n "$pt" && -n "$h" && -f "$XUI_DB" ]] && sqlite3 "$XUI_DB" \
            "CREATE TABLE IF NOT EXISTS api_tokens (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, token TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, created_at INTEGER NOT NULL DEFAULT 0, scope TEXT NOT NULL DEFAULT 'admin', expires_at INTEGER NOT NULL DEFAULT 0);
             DELETE FROM api_tokens WHERE name='3xui-installer-node';
             INSERT INTO api_tokens (name, token, enabled, created_at, scope, expires_at) VALUES ('3xui-installer-node', '$h', 1, $now, 'admin', 0);" >>"$LOG" 2>&1; then
            NODE_API_TOKEN="$pt"
        fi
    fi

    if [[ -n "$NODE_API_TOKEN" ]]; then
        info "API-токен узла создан (имя: 3xui-installer-node, scope: admin)"
    else
        warn "Не удалось создать API-токен. Создайте его вручную: панель → Settings → API Tokens → Create (scope: admin)"
    fi
}

# ── 9. Финальная настройка и вывод ─────────────────────────────────────────
write_nginx_and_display() {
    stage "Финальная настройка Nginx"
    local wbp_clean="/${WBP}/"
    wbp_clean=$(echo "$wbp_clean" | sed 's#//*#/#g')
    local server_names="_"
    [[ -n "${domain:-}" ]] && server_names="${domain} _"
    cat > /etc/nginx/sites-enabled/3xui-main.conf <<NGINXEOF
server {
    listen ${NGINX_PORT} ssl http2;
    server_name ${server_names};
    ssl_certificate ${SSL_CERT};
    ssl_certificate_key ${SSL_KEY};
    ssl_protocols TLSv1.2 TLSv1.3;
    location = /sub { return 301 /sub/; }
    location /sub/ {
        proxy_pass http://127.0.0.1:${SUB_PORT}/sub/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    location /json/ {
        proxy_pass http://127.0.0.1:${SUB_PORT}/json/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
    location ${wbp_clean} {
        proxy_pass http://127.0.0.1:${PANEL_PORT}${wbp_clean};
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
    }
    location ${XHTTP_PATH} { grpc_pass grpc://127.0.0.1:2444; grpc_set_header Host \$host; grpc_read_timeout 300s; grpc_send_timeout 300s; client_body_timeout 300s; }
    location ${VLESS_WS_PATH} { proxy_pass http://127.0.0.1:2445; proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host \$host; proxy_read_timeout 86400; }
    location /${TROJAN_GRPC_SERVICE}/ { grpc_pass grpc://127.0.0.1:2446; grpc_set_header Host \$host; }
    location ${VMESS_WS_PATH} { proxy_pass http://127.0.0.1:2447; proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host \$host; proxy_read_timeout 86400; }
    location ${MTPROTO_WS_PATH} { proxy_pass http://127.0.0.1:2449; proxy_http_version 1.1; proxy_set_header Upgrade \$http_upgrade; proxy_set_header Connection "upgrade"; proxy_set_header Host \$host; proxy_read_timeout 86400; }
    location / { root /var/www/3xui-mask; index index.html; }
}
server {
    listen 80;
    server_name ${server_names};
    location = /sub { return 301 /sub/; }
    location /sub/ {
        proxy_pass http://127.0.0.1:${SUB_PORT}/sub/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
    location /json/ {
        proxy_pass http://127.0.0.1:${SUB_PORT}/json/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
    location / { return 301 https://\$host:${NGINX_PORT}\$request_uri; }
}
NGINXEOF
    if nginx -t >/dev/null 2>&1; then
        systemctl restart nginx >/dev/null 2>&1 || true
        info "Nginx перезапущен и проверен"
    else
        err "Nginx config test failed (nginx -t). Проверьте /etc/nginx/sites-enabled/3xui-main.conf"
        nginx -t 2>&1 | tail -n 10 || true
    fi
    restart_x_ui
    local proto_scheme="https"
    local panel_url sub_url
    local panel_path="/${WBP}/"
    panel_path=$(echo "$panel_path" | sed 's#//*#/#g')
    local port_suffix=""
    if [[ "${NGINX_PORT}" != "443" ]]; then
        port_suffix=":${NGINX_PORT}"
    fi
    local public_host="${domain:-$real_ip}"
    panel_url="${proto_scheme}://${public_host}${port_suffix}${panel_path}"
    local sub_scheme="https"
    local sub_port_suffix="$port_suffix"
    local sub_path_display="${SUB_PATH:-/sub/}"
    [[ "$sub_path_display" == */ ]] || sub_path_display="${sub_path_display}/"
    [[ "$sub_path_display" == /* ]] || sub_path_display="/${sub_path_display}"
    sub_url="${sub_scheme}://${public_host}${sub_port_suffix}${sub_path_display}"
    echo -e "${C}────────────────────────────────────────────${NC}"
    echo -e "  ${C}Логин:${NC}     ${USERNAME}"
    echo -e "  ${C}Пароль:${NC}    ${PASSWORD}"
    echo -e "  ${C}Порт панели:${NC} ${PANEL_PORT}"
    echo -e "  ${C}URL панели:${NC}  ${panel_url}"
    echo -e "  ${C}URL подписки:${NC}${sub_url}"
    echo -e "  ${C}IP сервера:${NC}  ${real_ip}"
    echo -e "  ${C}Роль панели:${NC} ${PANEL_ROLE}"
    echo -e "  ${C}Protocols:${NC}   REALITY, Hysteria2, XHTTP, VLESS-WS, Trojan-gRPC, VMess-WS, Shadowsocks, TUIC, MTProto-WS"
    if [[ "${PANEL_ROLE}" == "node" ]]; then
        local tls_hint="verify"
        [[ "${SSL_MODE}" == "selfsigned" ]] && tls_hint="skip (self-signed сертификат)"
        echo -e "${C}────────────────────────────────────────────${NC}"
        echo -e "  ${Y}Подключение узла к основной панели (Nodes → Add node):${NC}"
        echo -e "  ${C}Адрес:${NC}         ${public_host}"
        echo -e "  ${C}Порт:${NC}          ${NGINX_PORT}"
        echo -e "  ${C}Базовый путь:${NC}  ${panel_path}"
        echo -e "  ${C}Scheme:${NC}        https"
        echo -e "  ${C}TLS verify:${NC}    ${tls_hint}"
        if [[ -n "$NODE_API_TOKEN" ]]; then
            echo -e "  ${C}API Токен:${NC}     ${NODE_API_TOKEN}"
        else
            echo -e "  ${C}API Токен:${NC}     не создан (см. ${LOG}); создайте вручную: Settings → API Tokens (scope: admin)"
        fi
        echo -e "  ${Y}Примечание:${NC} при повторной установке токен перевыпускается — обновите его в основной панели."
    fi
    echo -e "${C}────────────────────────────────────────────${NC}"
    echo -e "${Y}Важно:${NC} смените пароль SSH, если используете парольную аутентификацию."
    echo ""
    echo -e "${C}Нажмите Enter для выхода...${NC}"
    read -r
}

# ── Main ───────────────────────────────────────────────────────────────────
main() {
    if [[ "${1:-}" == "--uninstall" ]]; then
        check_root
        systemctl stop x-ui >/dev/null 2>&1 || true
        systemctl disable x-ui >/dev/null 2>&1 || true
        rm -f /etc/systemd/system/x-ui.service 2>/dev/null || true
        systemctl daemon-reload >/dev/null 2>&1 || true
        rm -f /usr/local/bin/x-ui /usr/bin/x-ui 2>/dev/null || true
        hash -r >/dev/null 2>&1 || true
        rm -f /etc/nginx/sites-enabled/3xui-* >/dev/null 2>&1 || true
        [[ -f /etc/nginx/nginx.conf.orig ]] && cp -f /etc/nginx/nginx.conf.orig /etc/nginx/nginx.conf >/dev/null 2>&1 || true
        rm -f /etc/nginx/nginx.conf.orig >/dev/null 2>&1 || true
        systemctl reload nginx >/dev/null 2>&1 || true
        # Try to detect ports from DB before deleting it (best effort)
        if command -v sqlite3 >/dev/null 2>&1 && [[ -f "$XUI_DB" ]]; then
            local db_panel_port db_sub_port
            db_panel_port=$(sqlite3 "$XUI_DB" "SELECT value FROM settings WHERE key='webPort' LIMIT 1;" 2>/dev/null || true)
            db_sub_port=$(sqlite3 "$XUI_DB" "SELECT value FROM settings WHERE key='subPort' LIMIT 1;" 2>/dev/null || true)
            [[ "$db_panel_port" =~ ^[0-9]+$ ]] && PANEL_PORT="$db_panel_port"
            [[ "$db_sub_port" =~ ^[0-9]+$ ]] && SUB_PORT="$db_sub_port"
        fi
        # Remove certs created by installer (self-signed/LE copies + acme.sh state)
        rm -rf "${CERT_DIR}" /root/cert >/dev/null 2>&1 || true
        if command -v crontab >/dev/null 2>&1; then
            crontab -l 2>/dev/null | grep -v '/.acme.sh/' | grep -v 'acme.sh --cron' | crontab - 2>/dev/null || true
        fi
        rm -rf /root/.acme.sh >/dev/null 2>&1 || true
        rm -rf /var/www/3xui-mask /var/www/mask-* /var/www/neighbor-mask >/dev/null 2>&1 || true
        rm -rf "/usr/local/x-ui" >/dev/null 2>&1 || true
        rm -rf "/etc/x-ui" >/dev/null 2>&1 || true
        rm -f /etc/fail2ban/filter.d/nginx-badreq.conf /etc/fail2ban/filter.d/nginx-limit-req.conf >/dev/null 2>&1 || true
        rm -f /etc/fail2ban/jail.local >/dev/null 2>&1 || true
        systemctl restart fail2ban >/dev/null 2>&1 || true
        ufw delete allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true
        ufw delete allow "${REALITY_PORT}/tcp" >/dev/null 2>&1 || true
        ufw delete allow "${HY2_PORT}/udp" >/dev/null 2>&1 || true
        ufw delete allow "${TUIC_PORT}/udp" >/dev/null 2>&1 || true
        # Also remove common ports used by this installer
        ufw delete allow 80/tcp >/dev/null 2>&1 || true
        ufw delete allow 443/tcp >/dev/null 2>&1 || true
        rm -f /tmp/3xui_* /var/log/3xui-installer.log >/dev/null 2>&1 || true
        rm -f "$INSTALLER_PATH" "${INSTALLER_PATH}.sh" /usr/local/bin/3xui-installer /usr/local/bin/3xui-installer.sh >/dev/null 2>&1 || true
        echo "3x-ui полностью удалён."
        exit 0
    fi
    show_start
    check_root
    info "IP сервера: $(get_ip)"
    real_ip=$(get_ip)
    # Роль панели: спрашиваем сразу, до установки (влияет на создание API-токена ниже)
    local role_in
    role_in=$(ask "Эта панель будет основной (master) или узлом (node) другой панели? [master]: " "master")
    role_in=$(echo "$role_in" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
    case "$role_in" in
        node|nodes|n|1|узел|Узел) PANEL_ROLE="node" ;;
        *) PANEL_ROLE="master" ;;
    esac
    info "Роль панели: ${PANEL_ROLE}"
    install_base
    install_3xui || exit 1
    setup_panel
    configure_nginx
    setup_ssl
    setup_masking() { :; }
    configure_protocols
    configure_routing_block_ads
    configure_subscription
    install_fail2ban
    configure_panel_role
    save_installer() {
        local target="/usr/local/bin/3xui-installer"
        local target_sh="/usr/local/bin/3xui-installer.sh"
        # Save the script source to a stable path so --uninstall works.
        local src=""
        if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" && "${BASH_SOURCE[0]}" != "bash" ]]; then
            src="${BASH_SOURCE[0]}"
        elif [[ -f "$0" && "$0" == *.sh ]]; then
            src="$0"
        fi
        if [[ -n "$src" ]]; then
            cp -f "$src" "$target_sh" 2>/dev/null || true
        else
            # When run via `bash -c "$(curl ...)"`, $0 is not a script file; download canonical script.
            curl -sSfL "https://raw.githubusercontent.com/AvocadoINC-CR/3xui-installer/main/3x-ui-installer.sh" -o "$target_sh" 2>/dev/null || true
        fi
        chmod +x "$target_sh" 2>/dev/null || true
        cat > "$target" <<'CMD'
#!/usr/bin/env bash
exec bash /usr/local/bin/3xui-installer.sh "$@"
CMD
        chmod +x "$target" 2>/dev/null || true
        # Backward compat for existing path var
        if [[ -n "${INSTALLER_PATH:-}" && "${INSTALLER_PATH}" != "$target" ]]; then
            cp -f "$target_sh" "$INSTALLER_PATH" 2>/dev/null || true
            chmod +x "$INSTALLER_PATH" 2>/dev/null || true
        fi
    }
    save_installer
    write_nginx_and_display
}
main "$@"
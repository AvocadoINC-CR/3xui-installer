#!/usr/bin/env bash
set -uo pipefail

# ── Цвета ───────────────────────────────────────────────────────────────────
R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; B='\033[0;34m'
C='\033[0;36m'; M='\033[0;35m'; D='\033[2m'; NC='\033[0m'

# ── ЛОГО СТАРТА ──────────────────────────────────────────────────────────────
show_start() {
    clear
    echo -e "${C}
 ⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣴⣿⣷⢦⢄⣴⡗⢢⢄⠀⠀⠀⠀⣀⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣼⢧⠁⠗⠯⠀⣉⠲⢈⠂⢑⣤⣶⡿⢻⠛⡗⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣷⡦⣰⡟⠟⡄⠆⣤⣾⣾⣿⣾⡼⠟⢹⢸⣾⡜⡀⠁⠈⡄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⢠⣤⣄⢀⣀⡀⢸⡼⡟⢻⣗⢀⣣⣾⣿⣿⣿⣿⣿⣆⠉⡝⠠⢐⢁⣥⠶⠪⡝⠉⠙⣷⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠸⣿⣓⣌⡂⠀⢹⡇⢻⣿⡟⢳⣿⣿⣿⣿⣿⣿⣿⣿⣶⣿⣆⢼⠟⠁⠀⢰⢿⡀⣸⣽⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠹⣿⣚⠷⢺⢾⣇⡯⣿⡇⣼⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡞⣏⠀⠀⢀⠄⢀⣧⣾⡿⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠻⣿⢆⠢⠑⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣿⠀⠀⠈⠠⣿⣿⣿⣃⣀⡀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⢀⣀⣙⣦⣀⣠⠀⢻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠀⠀⢀⣾⣷⣿⠏⠀⠀⡀⠉⠓⠠⢄⡀⠀
⣤⣤⡶⠶⠋⡝⣵⣿⣿⣷⣮⡙⠢⢽⣿⣿⣿⠿⡿⠿⡿⢿⣿⣿⣿⣿⣿⣟⣀⢀⣿⣿⡿⠋⠀⠀⠀⠀⠈⡀⢄⣾⣾⠆
⠙⠿⣿⣶⡵⡀⠚⢿⣿⣿⣿⣿⣶⣀⠉⢻⣿⣾⡞⡜⡱⣳⢻⣼⡛⣿⣿⣿⢼⣿⠟⠋⠀⠉⠢⢄⠀⠊⠁⠢⠄⣺⠏⠀
⠀⠀⠈⠛⠷⣦⡤⣤⣝⣺⣮⡭⣿⣿⣿⣿⣿⣿⣿⣧⣿⡇⣼⣸⣿⣿⣿⣿⣏⠀⠁⠀⠀⠀⠀⠈⢆⠈⠠⣠⠞⠁⠀⠀
⠀⠀⠀⠀⠀⠀⠉⠓⠂⠨⠭⠿⡿⠿⠿⠿⠿⠛⠛⠋⠛⠛⠻⠿⢷⡟⠋⠁⠀⠀⠀⠀⠀⠀⢀⡤⠈⣦⠚⠁⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⣇⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢸⡷⠀⠀⠀⠀⠀⠀⠐⠚⠛⠁⠈⣺⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠙⣦⡀⠀⠀⠀⠀⠀⠀⠀⣀⣤⠞⠑⠬⣄⡀⠀⠀⠀⠀⠀⠀⣴⡿⠟⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠈⠳⣦⣤⣠⣤⣴⠶⠟⠋⠁⠀⠀⠀⠀⠈⠉⠉⠉⠉⠉⠉⠀⠀⠀⠀⠀⠀⠀⠀⠀
                                               
            🪷 Lotus Universal Door Installer 🪷             
                         LUDI v4.0.0-test
               3x-ui + olcRTC + MTProto (MEKO)            
                    Автоматическая установка   
                                              
   ${NC}"
    echo ""
    echo -e "${G}Начинаем установку...${NC}"
    echo ""
}

# Выбор состава установки: все возможные комбинации из 3x-ui, olcRTC и MTProto (MEKO).
# Поддерживаются переменные окружения INSTALL_3XUI / INSTALL_OLCRTC / INSTALL_MTPROTO,
# legacy INSTALL_MODE и AUTO_ANSWERS (первый ответ очереди).
apply_install_flags() {
    INSTALL_3XUI="$1"; INSTALL_OLCRTC="$2"; INSTALL_MTPROTO="$3"
    INSTALL_CASCADE="${4:-0}"
    local label=""
    if [[ "$INSTALL_CASCADE" -eq 1 ]]; then
        label="LUDI каскад-мастер (RU-вход → EU-выходы)"
    else
        [[ "$INSTALL_3XUI" -eq 1 ]] && label+="3x-ui"
        [[ "$INSTALL_OLCRTC" -eq 1 ]] && label+="${label:+ + }olcRTC"
        [[ "$INSTALL_MTPROTO" -eq 1 ]] && label+="${label:+ + }MTProto (MEKO)"
        [[ -z "$label" ]] && label="ничего"
    fi
    INSTALL_MODE="$label"
    info "Выбран состав установки: ${label}"
}

parse_install_choice() {
    local c
    c=$(echo "$1" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
    case "$c" in
        1|3xui|xui|ui)                          apply_install_flags 1 0 0 ;;
        2|3xui+meko|3xui+mtproto)               apply_install_flags 1 0 1 ;;
        3|both|3xui+olcrtc)                     apply_install_flags 1 1 0 ;;
        4|all|both+meko|3xui+olcrtc+meko|3xui+olcrtc+mtproto)
                                                apply_install_flags 1 1 1 ;;
        5|olcrtc|olc|olconnect)                 apply_install_flags 0 1 0 ;;
        6|olcrtc+meko|olcrtc+mtproto)           apply_install_flags 0 1 1 ;;
        7|meko|mtproto)                         apply_install_flags 0 0 1 ;;
        8|cascade|cascade-master|master|ru)     apply_install_flags 1 0 0 1 ;;
        0|none|exit|quit)                       info "Установка отменена"; exit 0 ;;
        *) return 1 ;;
    esac
}

choose_install_mode() {
    local ans norm def="4" ccode=""
    # Явный флаг каскада имеет приоритет.
    if [[ "$(echo "${INSTALL_CASCADE:-0}" | tr '[:upper:]' '[:lower:]')" =~ ^(1|y|yes|true|on)$ ]]; then
        apply_install_flags 1 0 0 1
        return 0
    fi
    # Явные флаги компонентов имеют приоритет (non-empty = задано пользователем/окружением).
    if [[ -n "${INSTALL_3XUI:-}${INSTALL_OLCRTC:-}${INSTALL_MTPROTO:-}" ]]; then
        INSTALL_3XUI="${INSTALL_3XUI:-0}"
        INSTALL_OLCRTC="${INSTALL_OLCRTC:-0}"
        INSTALL_MTPROTO="${INSTALL_MTPROTO:-0}"
        case "$(echo "$INSTALL_3XUI" | tr '[:upper:]' '[:lower:]')" in 1|y|yes|true|on) INSTALL_3XUI=1 ;; *) INSTALL_3XUI=0 ;; esac
        case "$(echo "$INSTALL_OLCRTC" | tr '[:upper:]' '[:lower:]')" in 1|y|yes|true|on) INSTALL_OLCRTC=1 ;; *) INSTALL_OLCRTC=0 ;; esac
        case "$(echo "$INSTALL_MTPROTO" | tr '[:upper:]' '[:lower:]')" in 1|y|yes|true|on) INSTALL_MTPROTO=1 ;; *) INSTALL_MTPROTO=0 ;; esac
        apply_install_flags "$INSTALL_3XUI" "$INSTALL_OLCRTC" "$INSTALL_MTPROTO"
        return 0
    fi
    norm=$(echo "${INSTALL_MODE:-}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
    if [[ -n "$norm" ]] && parse_install_choice "$norm"; then
        return 0
    fi

    ccode=$(get_geo_country)
    [[ "$ccode" == "RU" ]] && def="8"
    echo -e "${C}Что установить? (доступны все комбинации компонентов)${NC}"
    echo "  1) 3x-ui"
    echo "  2) 3x-ui + MTProto (MEKO)"
    echo "  3) 3x-ui + OlConnect_manager (olcRTC)"
    echo "  4) 3x-ui + OlConnect_manager (olcRTC) + MTProto (MEKO)${def:+ $([[ "$def" == 4 ]] && echo '[по умолчанию]')}"
    echo "  5) только OlConnect_manager (olcRTC)"
    echo "  6) OlConnect_manager (olcRTC) + MTProto (MEKO)"
    echo "  7) только MTProto (MEKO)"
    echo "  8) LUDI каскад-мастер (RU-вход → EU-выходы)$([[ "$def" == 8 ]] && echo ' [по умолчанию]')"
    echo "  0) отмена"
    ans=$(ask "Выбор [1-8, по умолчанию ${def}]: " "$def")
    until parse_install_choice "$ans"; do
        warn "Неизвестный выбор: ${ans}"
        ans=$(ask "Выбор [1-8, по умолчанию ${def}]: " "$def")
    done
}

# Единый план зарезервированных портов: компоненты не смогут занять порт друг друга.
RESERVED_PORTS="80,443,2096,2097,2098,2099,3096,3097,3099,4096,4097,18080,18081,9091,2443,4430,2444,2445,2446,2447,2448,8080,3000,4443,8443,9443"
reserve_port_plan() {
    local extra="${1:-}"
    [[ -n "$extra" ]] && RESERVED_PORTS="${RESERVED_PORTS},${extra}"
    echo -e "${C}Зарезервированные порты:${NC} ${RESERVED_PORTS}"
    echo -e "${D}  3x-ui Nginx: 80/443 | панель: 2096/2098 | подписка: 2097 | olcRTC Admin: 8443 | MTProto MEKO: 9443${NC}"
    echo -e "${D}  telemt WEB: 18080 | Telemt Panel: 18081 | telemt API: 9091${NC}"
}


# ── Глобальные переменные ──────────────────────────────────────────────────
# Lotus Universal Door Installer (LUDI) — с алиасами для старых имён.
LUDI_VERSION="4.0.0-test"
LUDI_REPO_URL="https://raw.githubusercontent.com/AvocadoINC-CR/LUDI/test/ludi.sh"
LUDI_BIN="/usr/local/bin/ludi"
LUDI_SH="/usr/local/bin/ludi.sh"
LUDI_STATE_DIR="/etc/ludi"
LUDI_SUMMARY_FILE="${LUDI_STATE_DIR}/final-summary.txt"
LUDI_STATE_ENV="${LUDI_STATE_DIR}/state.env"
LOG="/var/log/ludi.log"
INSTALLER_PATH="$LUDI_BIN"
XUI_DIR="/usr/local/x-ui"
XUI_BIN="${XUI_DIR}/x-ui"
XUI_DB="/etc/x-ui/x-ui.db"
CERT_DIR="/root/cert"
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

# Что устанавливать (можно задать переменными окружения до запуска):
# INSTALL_MODE=3xui|both|olcrtc|3xui+meko|olcrtc+meko|all  или флаги INSTALL_3XUI/INSTALL_OLCRTC/INSTALL_MTPROTO=1|0
INSTALL_MODE="${INSTALL_MODE:-}"
INSTALL_3XUI="${INSTALL_3XUI:-}"
INSTALL_OLCRTC="${INSTALL_OLCRTC:-}"
INSTALL_MTPROTO="${INSTALL_MTPROTO:-}"
INSTALL_CASCADE="${INSTALL_CASCADE:-0}"
# Каскад: RU = мастер-вход, EU = выходы; состояние и ключи хранятся под /etc/ludi/cascade.
CASCADE_DIR="/etc/ludi/cascade"
CASCADE_EXITS_CONF="${CASCADE_DIR}/exits.conf"
CASCADE_ENTRIES_CONF="${CASCADE_DIR}/entries.conf"
CASCADE_STANDALONE_CONF="${CASCADE_DIR}/standalone.conf"
CASCADE_KEY="${CASCADE_DIR}/id_ed25519"
LUDI_ENTRY_ID=""
OLCRTC_SETUP_URL="https://raw.githubusercontent.com/Oleglog/OlConnect_manager/master/server-install/olcrtc-setup.sh"
OLCRTC_ADMIN_PORT_DETECTED=""
OLCRTC_SUB_PORT_DETECTED=""

# Опциональный отдельный MTProto через установщик MEKO (telemt + WEB + фикс v3).
MTPROTO_SETUP_URL="https://raw.githubusercontent.com/Mekotofeuka/MTPROTO_FIX_By_MEKO/main/install.sh"
MTPROTO_PORT=""
MTPROTO_SNI="ozon.ru"
MTPROTO_WEB_HOST=""
MTPROTO_WEB_USER="hello"
MTPROTO_WEB_SECRET=""
MTPROTO_WEB_NGINX=0
MTPROTO_VERSION="3.5.6"
MTPROTO_FIX_TYPE="v3"
MTPROTO_FIX_PORT=""
MTPROTO_LINKS=""
MTPROTO_FAILED=0

# Веб-панель управления Telemt (amirotin/telemt_panel) по пути /panel/ на WEB-домене.
TELEMT_PANEL_VERSION="v1.0.0-rc.4"
TELEMT_PANEL_SETUP_URL="https://raw.githubusercontent.com/amirotin/telemt_panel/v1.0.0-rc.4/install.sh"
TELEMT_PANEL_BASE_PATH="/panel"
TELEMT_PANEL_PORT=""
TELEMT_PANEL_ADMIN_USER="admin"
TELEMT_PANEL_ADMIN_PASS=""
TELEMT_PANEL_FAILED=0
TELEMT_PANEL_LOC_CONF="/etc/nginx/telemt-panel-location.inc"

pub_host=""

# Файловая очередь AUTO_ANSWERS (создаётся один раз на верхнем уровне,
# чтобы работала при вызовах ask в command substitution).
AUTO_ANSWERS_FILE=""
if [[ -n "${AUTO_ANSWERS+x}" ]]; then
    AUTO_ANSWERS_FILE=$(mktemp /tmp/ludi-answers.XXXXXX)
    printf '%s\n' "$AUTO_ANSWERS" > "$AUTO_ANSWERS_FILE"
    chmod 600 "$AUTO_ANSWERS_FILE" 2>/dev/null || true
fi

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
log()  { echo -e "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG"; }
info() { echo -e "${G}[OK]${NC} $1" >&2; log "INFO: $1"; }
warn() { echo -e "${Y}[!]${NC}  $1" >&2; log "WARN: $1"; }
err()  { echo -e "${R}[✗]${NC}  $1" >&2; log "ERR: $1"; }
step() { echo -e "\n${C}══════════════════════════════════${NC}\n${C} $1${NC}\n${C}════════════════════════════════${NC}"; log "=== $1 ==="; }

# Простая функция-обертка для скрытых этапов (полная заглушка)
stage() {
    :
}

check_root() { [[ $EUID -eq 0 ]] || { err "Нужен root! Запустите через sudo."; exit 1; }; }

# ask с поддержкой AUTO_ANSWERS для non-interactive режима
ask() {
    local prompt="$1" default="${2:-}" var=""
    if [[ -n "${AUTO_ANSWERS_FILE:-}" && -f "$AUTO_ANSWERS_FILE" ]]; then
        # Очередь ответов хранится в файле: вызов вида `ans=$(ask ...)` выполняется
        # в подшелле, поэтому изменение переменной AUTO_ANSWERS не сохранялось бы.
        var=$(head -n1 "$AUTO_ANSWERS_FILE" 2>/dev/null || true)
        sed -i '1d' "$AUTO_ANSWERS_FILE" 2>/dev/null || true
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

# Определение страны сервера по публичному IP (несколько независимых источников).
# Переопределяется переменной LUDI_COUNTRY.
get_geo_country() {
    local ip="${1:-}" c=""
    [[ -n "${LUDI_COUNTRY:-}" ]] && { echo "$LUDI_COUNTRY"; return 0; }
    [[ -z "$ip" ]] && ip=$(get_ip)
    [[ -z "$ip" ]] && return 0
    c=$(curl -fsS --max-time 6 "https://ipwho.is/${ip}" 2>/dev/null \
        | python3 -c 'import sys,json; print(json.load(sys.stdin).get("country_code",""))' 2>/dev/null || true)
    [[ "$c" =~ ^[A-Z]{2}$ ]] || c=$(curl -fsS --max-time 6 "https://ipapi.co/${ip}/country/" 2>/dev/null | tr -d '[:space:]' || true)
    [[ "$c" =~ ^[A-Z]{2}$ ]] || c=$(curl -fsS --max-time 6 "https://ipinfo.io/${ip}/country" 2>/dev/null | tr -d '[:space:]' || true)
    [[ "$c" =~ ^[A-Z]{2}$ ]] || c=""
    LUDI_COUNTRY="$c"
    echo "$c"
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
    # Убираем битый snippet из предыдущей версии (conf.d/*.conf подключается на уровне http).
    rm -f /etc/nginx/conf.d/telemt-panel-location.conf >/dev/null 2>&1 || true
    stage "Обновление пакетов"
    apt-get update -qq >/dev/null 2>&1 || true
    apt-get install -y -qq curl wget openssl sqlite3 nginx ufw fail2ban python3 qrencode >/dev/null 2>&1 || true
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

# Установка OlConnect_manager (olcRTC) рядом с 3x-ui. Официальный установщик
# проекта получает ответы неинтерактивно; olcRTC слушает собственный admin UI
# порт (8443/9443/...) и подписку на 127.0.0.1, поэтому не конфликтует с
# nginx/панелью 3x-ui и их портами.
install_olcrtc() {
    stage "Установка OlConnect_manager (olcRTC)"
    local setup_file
    setup_file=$(mktemp /tmp/olcrtc-setup.XXXXXX.sh) || { err "Не удалось создать temp-файл"; return 1; }
    if ! curl -fsSL "$OLCRTC_SETUP_URL" -o "$setup_file" >>"$LOG" 2>&1; then
        err "Не удалось скачать установщик olcRTC: $OLCRTC_SETUP_URL"
        rm -f "$setup_file" >/dev/null 2>&1 || true
        return 1
    fi
    chmod +x "$setup_file"
    # Upstream installer reads from /dev/tty when stdin is not a TTY. Patch its
    # helper so piped/heredoc answers work in non-interactive runs as well.
    sed -i 's|if \[ -t 0 \]; then read "\$@"; else read "\$@" < /dev/tty; fi|if [ -n "${OLCRTC_NONINTERACTIVE:-}" ]; then read "\$@"; elif [ -t 0 ]; then read "\$@"; else read "\$@" < /dev/tty; fi|' "$setup_file"
    # Если выбран MTProto MEKO, не отдаём ему порт 9443 по умолчанию.
    if [[ "$INSTALL_MTPROTO" -eq 1 ]]; then
        sed -i 's/for p in 9443 8080 3000 4443;/for p in 19443 8080 3000 4443;/' "$setup_file"
    fi

    local carrier transport name room_id
    carrier=$(ask "Carrier olcRTC [jitsi/telemost/wbstream] (jitsi): " "jitsi")
    case "$carrier" in
        telemost|wbstream|jitsi) ;;
        *) carrier="jitsi" ;;
    esac
    transport=$(ask "Transport olcRTC [vp8channel/datachannel/seichannel] (vp8channel): " "vp8channel")
    case "$transport" in
        vp8channel|datachannel|seichannel) ;;
        *) transport="vp8channel" ;;
    esac
    name=$(ask "Имя соединения olcRTC [olcrtc]: " "olcrtc")
    [[ -z "$name" ]] && name="olcrtc"
    room_id=$(ask "Room ID olcRTC (пусто = авто): " "")
    if [[ "$carrier" == "wbstream" && -z "$room_id" ]]; then
        local tries=0
        while [[ -z "$room_id" && "$tries" -lt 3 ]]; do
            room_id=$(ask "WB Stream Room ID обязателен: " "")
            tries=$((tries+1))
        done
        if [[ -z "$room_id" ]]; then
            err "Для carrier=wbstream нужен Room ID. Установка olcRTC прервана."
            rm -f "$setup_file" >/dev/null 2>&1 || true
            return 1
        fi
    fi

    if [[ -n "$room_id" ]]; then
        OLCRTC_NONINTERACTIVE=1 bash "$setup_file" --carrier "$carrier" --transport "$transport" \
            --name "$name" --id "$room_id" <<'ANSWERS' >>"$LOG" 2>&1
y
ANSWERS
    else
        OLCRTC_NONINTERACTIVE=1 bash "$setup_file" --carrier "$carrier" --transport "$transport" \
            --name "$name" <<'ANSWERS' >>"$LOG" 2>&1
y
ANSWERS
    fi
    local rc=$?
    rm -f "$setup_file" >/dev/null 2>&1 || true
    if [[ $rc -ne 0 ]]; then
        warn "Установщик olcRTC завершился с ошибкой (rc=$rc). Лог: $LOG"
        return 1
    fi
    if [[ -f /etc/olcrtc/admin.env ]]; then
        OLCRTC_ADMIN_PORT_DETECTED=$(grep -E '^OLCRTC_ADMIN_PORT=' /etc/olcrtc/admin.env 2>/dev/null | cut -d= -f2- | tr -dc '0-9')
        OLCRTC_SUB_PORT_DETECTED=$(grep -E '^OLCRTC_SUB_PORT=' /etc/olcrtc/admin.env 2>/dev/null | cut -d= -f2- | tr -dc '0-9')
    fi
    if [[ -z "$OLCRTC_SUB_PORT_DETECTED" && -f /etc/olcrtc/env ]]; then
        OLCRTC_SUB_PORT_DETECTED=$(grep -E '^OLCRTC_SUB_PORT=' /etc/olcrtc/env 2>/dev/null | cut -d= -f2- | tr -dc '0-9')
    fi
    if ufw status 2>/dev/null | grep -q '^Status: active'; then
        ufw allow "${OLCRTC_ADMIN_PORT_DETECTED:-8443}/tcp" >/dev/null 2>&1 || true
        ufw allow "${OLCRTC_SUB_PORT_DETECTED:-2096}/tcp" >/dev/null 2>&1 || true
    fi
    if [[ -f /usr/local/bin/olcrtc ]]; then
        info "OlConnect_manager (olcRTC) установлен"
    else
        err "olcRTC не установлен. Лог: $LOG"
        return 1
    fi
}

uninstall_olcrtc() {
    local setup_file adm_port sub_port
    adm_port=""; sub_port=""
    if [[ -f /etc/olcrtc/admin.env ]]; then
        adm_port=$(grep -E '^OLCRTC_ADMIN_PORT=' /etc/olcrtc/admin.env 2>/dev/null | cut -d= -f2- | tr -dc '0-9')
        sub_port=$(grep -E '^OLCRTC_SUB_PORT=' /etc/olcrtc/admin.env 2>/dev/null | cut -d= -f2- | tr -dc '0-9')
    fi
    setup_file=$(mktemp /tmp/olcrtc-uninstall.XXXXXX.sh) || return 0
    if curl -fsSL "$OLCRTC_SETUP_URL" -o "$setup_file" >>"$LOG" 2>&1; then
        bash "$setup_file" --uninstall >>"$LOG" 2>&1 || true
    fi
    rm -f "$setup_file" >/dev/null 2>&1 || true
    rm -rf /etc/olcrtc /var/lib/olcrtc >/dev/null 2>&1 || true
    rm -f /usr/local/bin/olcrtc /usr/local/bin/olcrtc-admin /usr/local/bin/olcrtc-launcher /usr/local/bin/openflux >/dev/null 2>&1 || true
    rm -f /etc/systemd/system/olcrtc-*.service >/dev/null 2>&1 || true
    [[ -n "$adm_port" ]] && ufw delete allow "${adm_port}/tcp" >/dev/null 2>&1 || true
    [[ -n "$sub_port" ]] && ufw delete allow "${sub_port}/tcp" >/dev/null 2>&1 || true
    ufw delete allow 8443/tcp >/dev/null 2>&1 || true
    ufw delete allow 2096/tcp >/dev/null 2>&1 || true
    systemctl daemon-reload >/dev/null 2>&1 || true
    echo "OlConnect_manager (olcRTC) удалён."
}

# Подбор свободного порта для MTProto (MEKO/telemt) с учётом зарезервированных
# портов 3x-ui, olcRTC и внутреннего WEB-бэкенда telemt (127.0.0.1:18080).
pick_mtproto_port() {
    local desired="$1" avoid_csv="$2" p
    if [[ "$desired" =~ ^[0-9]+$ ]]; then
        if ! port_is_busy "$desired" && [[ ",${avoid_csv}," != *",${desired},"* ]]; then
            echo "$desired"
            return 0
        fi
        warn "Порт ${desired} занят или зарезервирован — подбираем свободный..."
    fi
    for p in 9443 9444 9445 9446 19443 29443 39443 49443; do
        if ! port_is_busy "$p" && [[ ",${avoid_csv}," != *",${p},"* ]]; then
            echo "$p"
            return 0
        fi
    done
    pick_free_port "$avoid_csv"
}

# WEB MTProto (telemt) на 443 вместе с 3x-ui: отдельный server_name + отдельный
# сертификат, без вызова установщика MEKO -nginx (он перезаписывает
# sites-available/default и может перехватить сертификат 3x-ui через certbot).
setup_meko_web_nginx() {
    local host="$1"
    local cert="/etc/letsencrypt/live/${host}/fullchain.pem"
    local key="/etc/letsencrypt/live/${host}/privkey.pem"
    # Убираем возможный старый конфиг MEKO из default, чтобы не было дублей map/upstream.
    if [[ -f /etc/nginx/sites-available/default ]] && grep -q 'telemt_web' /etc/nginx/sites-available/default 2>/dev/null; then
        rm -f /etc/nginx/sites-available/default /etc/nginx/sites-enabled/default >/dev/null 2>&1 || true
    fi
    if ! command -v certbot >/dev/null 2>&1; then
        apt-get install -y -qq certbot >/dev/null 2>&1 || true
    fi
    if ! { [[ -s "$cert" && -s "$key" ]] && openssl x509 -checkend 604800 -noout -in "$cert" >/dev/null 2>&1; }; then
        info "Получение SSL-сертификата для WEB MTProto: ${host}"
        local nginx_was_active=0
        systemctl is-active --quiet nginx && nginx_was_active=1
        systemctl stop nginx >/dev/null 2>&1 || true
        certbot certonly --standalone -d "$host" --non-interactive --agree-tos --email "admin@${host}" >>"$LOG" 2>&1 || true
        [[ "$nginx_was_active" -eq 1 ]] && systemctl start nginx >/dev/null 2>&1 || true
        if ! { [[ -s "$cert" && -s "$key" ]] && openssl x509 -checkend 604800 -noout -in "$cert" >/dev/null 2>&1; }; then
            warn "Let's Encrypt для ${host} не получен (проверьте A-запись). Используем самоподписанный сертификат."
            mkdir -p /root/cert
            cert="/root/cert/meko-${host}.pem"; key="/root/cert/meko-${host}.key"
            openssl req -x509 -newkey rsa:2048 -nodes -keyout "$key" -out "$cert" -days 365 \
                -subj "/CN=${host}" -addext "subjectAltName=DNS:${host}" >>"$LOG" 2>&1 || true
        fi
    fi
    cat > /etc/nginx/conf.d/telemt-web.conf <<EOF
map \$http_upgrade \$telemt_connection_upgrade {
    default upgrade;
    ''      '';
}
upstream telemt_web {
    server 127.0.0.1:18080;
    keepalive 64;
}
server {
    listen 443 ssl http2;
    server_name ${host};
    ssl_certificate     ${cert};
    ssl_certificate_key ${key};
    ssl_protocols TLSv1.2 TLSv1.3;
    client_max_body_size 2m;
    access_log off;
    location / {
        proxy_pass http://telemt_web;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection \$telemt_connection_upgrade;
        proxy_connect_timeout 5s;
        proxy_send_timeout 65s;
        proxy_read_timeout 65s;
        proxy_request_buffering off;
        proxy_buffering off;
        proxy_next_upstream off;
    }
}
server {
    listen 80;
    server_name ${host};
    location / { return 301 https://\$host\$request_uri; }
}
EOF
    if nginx -t >>"$LOG" 2>&1; then
        systemctl reload nginx >/dev/null 2>&1 || systemctl restart nginx >/dev/null 2>&1 || true
        info "Nginx: WEB MTProto доступен на https://${host} (443, отдельный server_name)"
    else
        err "Ошибка конфигурации Nginx для WEB MTProto (см. ${LOG})"
        MTPROTO_FAILED=1
    fi
}

# Установка отдельного MTProto через официальный установщик MEKO:
# telemt (FakeTLS SNI) + WEB UI + фикс v3. Вывод скрывается в лог; ссылки
# сохраняются и печатаются в финале.
install_mtproto_meko() {
    stage "Установка MTProto (MEKO / telemt)"
    local setup_file tmp_out rc args=() avoid_port desired_port="9443"
    local valid_domain='^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$'
    local public_ip; public_ip=$(get_ip)

    setup_file=$(mktemp /tmp/3xui-meko-setup.XXXXXX.sh) || { err "Не удалось создать temp-файл"; return 1; }
    if ! curl -fsSL "$MTPROTO_SETUP_URL" -o "$setup_file" >>"$LOG" 2>&1; then
        err "Не удалось скачать установщик MEKO: $MTPROTO_SETUP_URL"
        rm -f "$setup_file" >/dev/null 2>&1 || true
        return 1
    fi
    chmod +x "$setup_file"

    local sni_in port_in web_in user_in secret_in tries=0
    sni_in=$(ask "SNI-домен MTProto [${MTPROTO_SNI}]: " "$MTPROTO_SNI")
    [[ "$sni_in" =~ $valid_domain ]] && MTPROTO_SNI="$sni_in"

    port_in=$(ask "Порт MTProto [9443, при конфликте подберётся свободный]: " "9443")
    [[ "$port_in" =~ ^[0-9]+$ ]] && [[ "$port_in" -ge 1 && "$port_in" -le 65535 ]] && desired_port="$port_in" || desired_port="9443"

    # WEB-домен telemt обязателен и должен отличаться от домена 3x-ui (server_name на 443).
    local web_default=""
    if [[ -n "${domain:-}" ]]; then
        web_default="mt.${domain}"
    else
        web_default="mt.${public_ip}.nip.io"
    fi
    web_in=$(ask "WEB-домен telemt (A-запись на этот сервер) [${web_default}]: " "$web_default")
    while { [[ -z "$web_in" ]] || [[ ! "$web_in" =~ $valid_domain ]] || { [[ "$INSTALL_3XUI" -eq 1 && -n "${domain:-}" && "$web_in" == "$domain" ]]; }; } && [[ "$tries" -lt 3 ]]; do
        warn "WEB-домен должен быть корректным и отличаться от домена 3x-ui (${domain:-нет})"
        web_in=$(ask "WEB-домен telemt: " "$web_default")
        tries=$((tries+1))
    done
    if [[ -z "$web_in" || ! "$web_in" =~ $valid_domain ]] || [[ "$INSTALL_3XUI" -eq 1 && -n "${domain:-}" && "$web_in" == "$domain" ]]; then
        err "Не удалось получить корректный WEB-домен для MTProto"
        rm -f "$setup_file" >/dev/null 2>&1 || true
        MTPROTO_FAILED=1
        return 1
    fi
    MTPROTO_WEB_HOST="$web_in"

    user_in=$(ask "WEB-пользователь telemt [${MTPROTO_WEB_USER}]: " "$MTPROTO_WEB_USER")
    [[ -n "$user_in" ]] && MTPROTO_WEB_USER="$user_in"
    secret_in=$(ask "WEB-секрет telemt (32 hex, пусто = сгенерировать): " "")
    if [[ -n "$secret_in" && "$secret_in" =~ ^[0-9a-fA-F]{32}$ ]]; then
        MTPROTO_WEB_SECRET="$secret_in"
    else
        [[ -n "$secret_in" ]] && warn "Некорректный WEB-секрет (нужно 32 hex) — сгенерирован случайный"
        MTPROTO_WEB_SECRET=$(openssl rand -hex 16 2>/dev/null || gen_hex 16)
    fi

    # Проверка конфликтов портов с учётом уже выбранных/занятых портов всех компонентов.
    # 9443 зарезервирован именно под MEKO — исключаем его из списка чужих портов,
    # иначе собственный порт по умолчанию всегда считался бы конфликтом.
    avoid_port=$(echo "${RESERVED_PORTS}" | tr ',' '\n' | grep -v '^9443$' | paste -sd, -)
    avoid_port="${avoid_port},${NGINX_PORT:-443},${PANEL_PORT:-2096},${SUB_PORT:-2097}"
    [[ -n "${OLCRTC_ADMIN_PORT_DETECTED:-}" ]] && avoid_port="${avoid_port},${OLCRTC_ADMIN_PORT_DETECTED}"
    [[ -n "${OLCRTC_SUB_PORT_DETECTED:-}" ]] && avoid_port="${avoid_port},${OLCRTC_SUB_PORT_DETECTED}"
    MTPROTO_PORT=$(pick_mtproto_port "$desired_port" "$avoid_port") || {
        err "Не удалось найти свободный порт для MTProto"
        rm -f "$setup_file" >/dev/null 2>&1 || true
        MTPROTO_FAILED=1
        return 1
    }
    if [[ ! "$MTPROTO_PORT" =~ ^[0-9]+$ ]]; then
        err "Не удалось корректно определить порт MTProto: ${MTPROTO_PORT}"
        MTPROTO_FAILED=1
        return 1
    fi
    if [[ "$MTPROTO_PORT" != "$desired_port" ]]; then
        warn "Для MTProto выбран порт ${MTPROTO_PORT} вместо ${desired_port}"
    fi

    # FIкс v3: порт MTProto, а WEB на 443 добавляется всегда при включённом WEB.
    MTPROTO_FIX_PORT="${MTPROTO_PORT},443"
    args=(-telemt -domain "$MTPROTO_SNI" -port "$MTPROTO_PORT" \
          -version "$MTPROTO_VERSION" -fix -fix-type "$MTPROTO_FIX_TYPE" \
          -fix-port "$MTPROTO_FIX_PORT" \
          -web -web-host "$MTPROTO_WEB_HOST" -web-user "$MTPROTO_WEB_USER" \
          -web-secret "$MTPROTO_WEB_SECRET")
    # При совместной установке с 3x-ui Nginx настраиваем сами (без -nginx),
    # чтобы не затереть конфиг и сертификат 3x-ui на порту 443.
    if [[ "$INSTALL_3XUI" -eq 0 ]]; then
        args+=(-nginx)
    fi
    MTPROTO_WEB_NGINX=1

    if ufw status 2>/dev/null | grep -q '^Status: active'; then
        ufw allow "${MTPROTO_PORT}/tcp" >/dev/null 2>&1 || true
        ufw allow 80/tcp >/dev/null 2>&1 || true
        ufw allow 443/tcp >/dev/null 2>&1 || true
    fi

    info "Запуск установщика MEKO (лог: ${LOG})"
    tmp_out=$(mktemp /tmp/3xui-meko-out.XXXXXX.log) || tmp_out="$LOG"
    bash "$setup_file" "${args[@]}" >"$tmp_out" 2>&1
    rc=$?
    if [[ "$tmp_out" != "$LOG" ]]; then
        cat "$tmp_out" >>"$LOG" 2>/dev/null || true
        MTPROTO_LINKS=$(grep -E '^[[:space:]]*tg://' "$tmp_out" 2>/dev/null | sed 's/^[[:space:]]*//' || true)
        rm -f "$tmp_out" >/dev/null 2>&1 || true
    fi
    rm -f "$setup_file" >/dev/null 2>&1 || true

    if [[ $rc -ne 0 ]]; then
        warn "Установщик MEKO завершился с ошибкой (rc=${rc}). Лог: ${LOG}"
        MTPROTO_FAILED=1
        return 1
    fi
    if [[ "$INSTALL_3XUI" -eq 1 ]]; then
        setup_meko_web_nginx "$MTPROTO_WEB_HOST"
    fi
    mkdir -p /opt/mtpr-simple
    printf '%s\n' "$MTPROTO_PORT" > /opt/mtpr-simple/installer_port 2>/dev/null || true
    info "MTProto (MEKO / telemt) установлен на порту ${MTPROTO_PORT}"
}

# Веб-панель Telemt Panel: пользователи, квоты, ссылки/QR, конфиг и журналы Telemt.
# Работает поверх HTTP API telemt (127.0.0.1:9091), сама слушает только loopback
# и проксируется через Nginx по пути /panel/ на WEB-домене MEKO.
install_telemt_panel() {
    [[ "$INSTALL_MTPROTO" -eq 1 ]] || return 0
    if [[ "$MTPROTO_FAILED" -eq 1 || -z "$MTPROTO_WEB_HOST" ]]; then
        warn "Telemt Panel не установлена: MTProto (MEKO / telemt) не готов"
        TELEMT_PANEL_FAILED=1
        return 0
    fi
    stage "Установка веб-панели Telemt Panel"
    local panel_setup avoid_panel p rc web_conf candidate
    panel_setup=$(mktemp /tmp/3xui-telemt-panel.XXXXXX.sh) || { err "Не удалось создать temp-файл"; return 1; }
    if ! curl -fsSL "$TELEMT_PANEL_SETUP_URL" -o "$panel_setup" >>"$LOG" 2>&1; then
        err "Не удалось скачать установщик Telemt Panel"
        rm -f "$panel_setup" >/dev/null 2>&1 || true
        TELEMT_PANEL_FAILED=1
        return 1
    fi
    chmod +x "$panel_setup"

    # 18081 зарезервирован именно под панель — не считаем его чужим портом.
    avoid_panel=$(echo "${RESERVED_PORTS}" | tr ',' '\n' | grep -v '^18081$' | paste -sd, -)
    avoid_panel="${avoid_panel},${MTPROTO_PORT:-9443},${NGINX_PORT:-443},${PANEL_PORT:-2096},${SUB_PORT:-2097}"
    TELEMT_PANEL_PORT=""
    for p in 18081 18082 18083; do
        if ! port_is_busy "$p" && [[ ",${avoid_panel}," != *",${p},"* ]]; then
            TELEMT_PANEL_PORT="$p"
            break
        fi
    done
    if [[ -z "$TELEMT_PANEL_PORT" ]]; then
        TELEMT_PANEL_PORT=$(pick_free_port "$avoid_panel") || {
            err "Не удалось подобрать порт для Telemt Panel"
            rm -f "$panel_setup" >/dev/null 2>&1 || true
            TELEMT_PANEL_FAILED=1
            return 1
        }
    fi
    TELEMT_PANEL_ADMIN_PASS=$(openssl rand -hex 10 2>/dev/null || gen_hex 10)

    info "Запуск установщика Telemt Panel (лог: ${LOG})"
    TP_LANG=ru \
    TP_TELEMT_URL="http://127.0.0.1:9091" \
    TP_TELEMT_AUTH_HEADER="" \
    TP_ADMIN_USER="$TELEMT_PANEL_ADMIN_USER" \
    TP_ADMIN_PASSWORD="$TELEMT_PANEL_ADMIN_PASS" \
    TP_LISTEN="127.0.0.1:${TELEMT_PANEL_PORT}" \
    TP_TLS_MODE=proxy \
    TP_BASE_PATH="$TELEMT_PANEL_BASE_PATH" \
    TP_SUBPAGE=no \
    TP_RUN_AS=root \
    TP_STORE_DRIVER=sqlite \
    TP_OPEN_FIREWALL=no \
        bash "$panel_setup" --yes --lang ru --version "$TELEMT_PANEL_VERSION" >>"$LOG" 2>&1
    rc=$?
    rm -f "$panel_setup" >/dev/null 2>&1 || true
    if [[ $rc -ne 0 ]]; then
        warn "Установщик Telemt Panel завершился с ошибкой (rc=${rc}). Лог: ${LOG}"
        TELEMT_PANEL_FAILED=1
        return 1
    fi

    # Доверяем заголовкам X-Forwarded-* от нашего Nginx на loopback.
    if [[ -f /etc/telemt-panel/config.toml ]] && ! grep -q '^trusted_proxies' /etc/telemt-panel/config.toml 2>/dev/null; then
        sed -i '1i trusted_proxies = ["127.0.0.1/32"]' /etc/telemt-panel/config.toml
        systemctl restart telemt-panel >/dev/null 2>&1 || true
    fi

    # conf.d/*.conf подключается nginx на уровне http, где location недопустим,
    # поэтому snippet лежит вне conf.d и включается только внутрь server {}.
    # Удаляем возможный старый битый файл из предыдущей версии установщика.
    rm -f /etc/nginx/conf.d/telemt-panel-location.conf >/dev/null 2>&1 || true
    cat > "$TELEMT_PANEL_LOC_CONF" <<PNGEOF
location = ${TELEMT_PANEL_BASE_PATH} { return 308 ${TELEMT_PANEL_BASE_PATH}/; }
location ^~ ${TELEMT_PANEL_BASE_PATH}/ {
    proxy_pass http://127.0.0.1:${TELEMT_PANEL_PORT};
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_buffering off;
    proxy_set_header Host \$http_host;
    proxy_set_header X-Forwarded-For \$remote_addr;
    proxy_set_header X-Forwarded-Proto \$scheme;
    proxy_set_header X-Forwarded-Host \$http_host;
}
PNGEOF
    web_conf=""
    for candidate in /etc/nginx/conf.d/telemt-web.conf /etc/nginx/sites-available/default; do
        if [[ -f "$candidate" ]] && grep -q 'telemt_web' "$candidate" 2>/dev/null; then
            web_conf="$candidate"
            break
        fi
    done
    if [[ -n "$web_conf" ]]; then
        if ! grep -q 'telemt-panel-location' "$web_conf" 2>/dev/null; then
            sed -i "0,/^server {/s#^server {#server {\n    include ${TELEMT_PANEL_LOC_CONF};#" "$web_conf"
        fi
        if nginx -t >>"$LOG" 2>&1; then
            systemctl reload nginx >/dev/null 2>&1 || systemctl restart nginx >/dev/null 2>&1 || true
            info "Telemt Panel доступна: https://${MTPROTO_WEB_HOST}${TELEMT_PANEL_BASE_PATH}/"
        else
            err "Ошибка Nginx при подключении Telemt Panel (см. ${LOG})"
            TELEMT_PANEL_FAILED=1
        fi
    else
        warn "Не найден Nginx-конфиг telemt_web — панель доступна только локально на 127.0.0.1:${TELEMT_PANEL_PORT}"
        TELEMT_PANEL_FAILED=1
    fi
}

uninstall_mtproto_meko() {
    local saved_port="" found=0
    [[ -d /etc/telemt || -d /opt/mtpr-simple || -f /etc/nginx/conf.d/telemt-web.conf ]] && found=1
    [[ -f /opt/mtpr-simple/installer_port ]] && saved_port=$(cat /opt/mtpr-simple/installer_port 2>/dev/null | tr -dc '0-9')
    systemctl stop telemt >/dev/null 2>&1 || true
    systemctl disable telemt >/dev/null 2>&1 || true
    rm -f /etc/systemd/system/telemt*.service >/dev/null 2>&1 || true
    systemctl daemon-reload >/dev/null 2>&1 || true
    if [[ -f /etc/nginx/sites-enabled/default ]] && grep -q 'telemt_web' /etc/nginx/sites-enabled/default 2>/dev/null; then
        rm -f /etc/nginx/sites-enabled/default /etc/nginx/sites-available/default >/dev/null 2>&1 || true
    fi
    for f in /etc/nginx/sites-available/default /etc/nginx/conf.d/telemt-web.conf; do
        [[ -f "$f" ]] && sed -i '/telemt-panel-location/d' "$f" >/dev/null 2>&1 || true
    done
    rm -f /etc/nginx/conf.d/telemt-web.conf "$TELEMT_PANEL_LOC_CONF" /etc/nginx/conf.d/telemt-panel-location.conf >/dev/null 2>&1 || true
    systemctl reload nginx >/dev/null 2>&1 || true
    systemctl stop telemt-panel >/dev/null 2>&1 || true
    systemctl disable telemt-panel >/dev/null 2>&1 || true
    rm -f /etc/systemd/system/telemt-panel*.service >/dev/null 2>&1 || true
    systemctl daemon-reload >/dev/null 2>&1 || true
    rm -rf /etc/telemt-panel /var/lib/telemt-panel >/dev/null 2>&1 || true
    rm -f /usr/local/bin/telemt-panel /etc/sudoers.d/telemt-panel >/dev/null 2>&1 || true
    rm -rf /etc/telemt /opt/mtpr-simple /var/lib/telemt >/dev/null 2>&1 || true
    rm -f /usr/local/bin/telemt /usr/local/bin/mekopr /usr/local/bin/meko >/dev/null 2>&1 || true
    [[ -n "$saved_port" ]] && ufw delete allow "${saved_port}/tcp" >/dev/null 2>&1 || true
    [[ "$found" -eq 1 ]] && echo "MTProto (MEKO / telemt) удалён (правила фикса можно снять через sudo mekopr до удаления лаунчера)."
}

show_mtproto_summary() {
    [[ "$INSTALL_MTPROTO" -eq 1 ]] || return 0
    echo -e "${C}============================================${NC}"
    if [[ "$MTPROTO_FAILED" -eq 1 ]]; then
        echo -e "  ${R}MTProto (MEKO / telemt): ошибка установки (см. ${LOG})${NC}"
    else
        echo -e "  ${G}MTProto (MEKO / telemt) установлен${NC}"
    fi
    echo -e "  ${C}Порт:${NC}       ${MTPROTO_PORT}"
    echo -e "  ${C}SNI:${NC}        ${MTPROTO_SNI}"
    echo -e "  ${C}Версия:${NC}     ${MTPROTO_VERSION}"
    echo -e "  ${C}Фикс:${NC}       ${MTPROTO_FIX_TYPE} (порты ${MTPROTO_FIX_PORT:-$MTPROTO_PORT})"
    echo -e "  ${C}WEB UI:${NC}     https://${MTPROTO_WEB_HOST}"
    echo -e "  ${C}WEB-пользователь:${NC} ${MTPROTO_WEB_USER}"
    echo -e "  ${C}WEB-секрет:${NC} ${MTPROTO_WEB_SECRET}"
    if [[ -n "$MTPROTO_LINKS" ]]; then
        echo -e "  ${C}Ссылки для подключения:${NC}"
        echo "$MTPROTO_LINKS" | sed 's/^/    /'
    else
        echo -e "  ${Y}Ссылки:${NC}     не удалось извлечь из лога (${LOG})"
    fi
    echo -e "  ${Y}Управление:${NC} sudo mekopr"
    echo -e "${C}============================================${NC}"
}


show_telemt_panel_summary() {
    [[ "$INSTALL_MTPROTO" -eq 1 ]] || return 0
    echo -e "${C}============================================${NC}"
    if [[ "$TELEMT_PANEL_FAILED" -eq 1 ]]; then
        echo -e "  ${R}Telemt Panel: ошибка установки/настройки (см. ${LOG})${NC}"
    else
        echo -e "  ${G}Telemt Panel (управление Telemt) установлена${NC}"
    fi
    echo -e "  ${C}URL:${NC}        https://${MTPROTO_WEB_HOST}${TELEMT_PANEL_BASE_PATH}/"
    echo -e "  ${C}Логин:${NC}      ${TELEMT_PANEL_ADMIN_USER}"
    echo -e "  ${C}Пароль:${NC}     ${TELEMT_PANEL_ADMIN_PASS}"
    echo -e "  ${C}Локально:${NC}   http://127.0.0.1:${TELEMT_PANEL_PORT}${TELEMT_PANEL_BASE_PATH}/"
    echo -e "  ${Y}Возможности:${NC} пользователи, квоты, ссылки/QR, конфиг и журналы Telemt"
    echo -e "${C}============================================${NC}"
}

#── 3. Настройка панели ────────────────────────────────────────────────────
setup_panel() {
    stage "Настройка панели"
    mkdir -p /etc/x-ui
    DB=/etc/x-ui/x-ui.db
    sqlite3 "$DB" "CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT);" >/dev/null 2>&1 || true
    upsert_setting() {
        local k="$1" v="$2"
        sqlite3 "$DB" "INSERT INTO settings (key,value) SELECT '$k','$v' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='$k'); UPDATE settings SET value='$v' WHERE key='$k';"
    }
    local panel_default="2096"
    # olcRTC uses 2096 as its subscription port. When installing both products,
    # shift 3x-ui panel off that port to avoid a startup collision.
    [[ "$INSTALL_OLCRTC" -eq 1 ]] && panel_default="2098"
    PANEL_PORT=$(ask "Порт панели [${panel_default}]: " "$panel_default")
    [[ "$PANEL_PORT" =~ ^[0-9]+$ ]] || PANEL_PORT="$panel_default"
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
    upsert_setting subPort "$SUB_PORT"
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
# ── Многостраничный маскирующий сайт (случайный «живой» сайт) ──────────────
mask_rnd() { shuf -i "$1-$2" -n 1 2>/dev/null || printf '%s' "$1"; }
mask_pick() {
    [[ $# -gt 0 ]] || return 0
    local i
    i=$(mask_rnd 1 $#)
    shift $((i - 1))
    printf '%s' "$1"
}

# Рендер одной страницы сайта. Читает локальные переменные generate_mask_site
# (MS_*), видимые благодаря динамической области видимости bash.
mask_render_page() {
    local dir="$1" file="$2" active="$3" title_extra="$4" body="$5"
    local title="$MS_NAME" nav="" key label href cls
    [[ -n "$title_extra" ]] && title="${MS_NAME} — ${title_extra}"
    for key in home about sect blog contact; do
        case "$key" in
            home)    label="Home";     href="index.html" ;;
            about)   label="About";    href="about.html" ;;
            sect)    label="$MS_SECT"; href="services.html" ;;
            blog)    label="$MS_BLOG"; href="blog.html" ;;
            contact) label="Contact";  href="contact.html" ;;
        esac
        cls=""
        [[ "$key" == "$active" ]] && cls=" class=\"active\""
        nav+="<a href=\"${href}\"${cls}>${label}</a>"
    done
    cat > "${dir}/${file}" <<PAGEEOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${title}</title>
<link rel="icon" href="favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="style.css">
</head>
<body>
<header class="site"><div class="wrap"><b>${MS_NAME}</b><nav>${nav}</nav></div></header>
${body}
<footer class="site"><div class="wrap">${MS_ADDR} &middot; ${MS_COPY}</div></footer>
</body>
</html>
PAGEEOF
    chmod 644 "${dir}/${file}" 2>/dev/null || true
}

# Собирает случайный многостраничный статический сайт-заглушку: 8 страниц
# (главная, о нас, услуги, блог + 3 статьи, контакты), общий CSS, favicon и
# robots.txt. Тема, названия, тексты, палитра и шрифт подбираются при каждом
# вызове. Без внешних ресурсов — только локальный HTML/CSS.
# Аргумент $1 — каталог сайта (по умолчанию /var/www/3xui-mask); путь к
# index.html тоже принимается (совместимость со старым вызовом).
generate_mask_site() {
    local dir="${1:-/var/www/3xui-mask}"
    [[ "$dir" == *.html ]] && dir=$(dirname "$dir")
    mkdir -p "$dir" 2>/dev/null || { warn "Не удалось создать каталог сайта: $dir"; return 1; }

    local year kind sfx tags items foot name tag font rad bg fg ac mu cd addr copy
    local sect blog_label found_year phone email slug hours intro outro
    local k j t mo yy n body
    local -a ti tx all_t all_x opts idx pdate pidx mon
    local -a about_pool intro_pool outro_pool
    local MS_NAME MS_SECT MS_BLOG MS_ADDR MS_COPY
    year=$(date +%Y 2>/dev/null || echo "2026")

    # тип (b – название места, p – имя человека)|слова для названия|подзаголовки|
    # пункты «заголовок~текст» (через ^)|подпись (опционально).
    # В текстах нельзя символы | ^ ~ & < > и двойные кавычки.
    IFS='|' read -r kind sfx tags items foot <<<"$(mask_pick \
"b|Coffee^Cafe^Coffee House^Coffee Roasters|Small-batch coffee and slow mornings.^Freshly roasted beans, pastries and a quiet corner.^Good coffee, made without hurry.|Our beans~Single-origin lots roasted every week.^Breakfast~Toast, granola and pastries from the oven.^Brew bar~Filter, espresso and one seasonal drink.^Take home~Whole beans in 250 g bags.^Hours~Weekdays 8 to 6, weekends 9 to 4." \
"b|Bakery^Bakehouse^Bread Co.|Sourdough baked before sunrise.^Bread, buns and cakes from a wood-fired oven.^A neighbourhood bakery since long ago.|Daily bread~Rye, spelt and white sourdough every morning.^Pastries~Cinnamon buns, croissants and fruit tarts.^Cakes to order~Birthday cakes, two days ahead.^Flour~We mill part of our grain on site.^Hours~Open daily from 7 until the bread runs out." \
"p|Photography^Photo Studio^Pictures|Portraits, weddings and quiet landscapes.^Natural light and honest moments.^Stories told in pictures.|Portraits~Relaxed sessions outdoors or in the studio.^Weddings~Full-day coverage with a printed album.^Landscapes~Limited prints from northern coasts.^Prints~Archival paper, signed and numbered.^Booking~Sessions booked about a month ahead.|Written slowly, updated now and then" \
"p|Notes^Journal^Field Notes|Small notes on things I learn.^Writing things down so I do not forget them.^Thoughts on books, tools and long walks.|Reading log~Short notes on every book I finished.^Plain text~Why my notes live in simple files.^A slower kitchen~Learning to bake bread on weekends.^Walking the coast~Notes from a week on foot.^Small habits~What stuck after a year of changes.|Written slowly, updated now and then" \
"b|Books^Bookshop^Book Room|New and second-hand books.^A small shop with a big back room.^Books, maps and a reading chair.|New arrivals~Fiction, travel and essays every Friday.^Second-hand~Used books in good condition.^Children~Picture books and stories.^Book club~First Thursday of every month.^Orders~Anything in print within a week." \
"b|Bicycles^Bike Works^Cycle Shop|Repairs, parts and friendly advice.^Keeping the town on two wheels.^Bikes fixed while you drink a coffee.|Repairs~Brakes, gears and wheels the same day.^Service~A full check-up before the season.^Second-hand~City and touring bikes.^Parts~Tyres, chains, lights and locks.^Workshop~Monday to Saturday, no appointment." \
"b|Flowers^Florist^Flower Shop|Seasonal flowers arranged by hand.^Bouquets for every day and occasion.^Fresh stems from local growers.|Bouquets~Hand-tied and wrapped in paper.^Weddings~Flowers for the ceremony and tables.^Plants~Easy houseplants for small flats.^Subscriptions~A fresh bouquet every week.^Delivery~Same-day delivery across town." \
"b|Yoga^Yoga House^Yoga Studio|Slow classes for busy people.^Move, breathe and rest.^A calm room in the middle of town.|Morning flow~A gentle start, all levels welcome.^Beginners~A four-week course covering basics.^Stretch and rest~Evening classes after work.^Private sessions~One-to-one by appointment.^Timetable~Classes every day except Sunday." \
"b|Translations^Language Services^Translation|English, German and Spanish translations.^Clear texts in another language.^Careful work for people and small firms.|Documents~Certificates, letters and contracts.^Websites~Pages adapted for readers.^Editing~Proofreading for non-native speakers.^Deadlines~Short texts ready in two days.^Quote~Send the text, get a price within a day." \
"b|Architects^Architecture^Design Studio|Homes and small buildings.^Quiet buildings that age well.^Design for houses, shops and gardens.|Houses~New homes and careful renovations.^Interiors~Kitchens, shelves and lighting.^Planning~Drawings and paperwork for permits.^Projects~Recent work available on request.^Visits~Meetings at the studio by appointment." \
"b|Woodworks^Furniture^Joinery|Furniture made to last.^Solid wood, simple shapes.^Tables, shelves and cabinets by hand.|Tables~Oak and ash dining tables to size.^Shelves~Bookcases for awkward corners.^Repairs~Old chairs brought back to life.^Materials~Wood from local sawmills, natural oils.^Workshop~Visitors welcome on Saturdays." \
"b|Guesthouse^Inn^Rooms|Six rooms and a big breakfast.^A quiet place near the old town.^Simple rooms with a garden view.|Rooms~Double and twin rooms with baths.^Breakfast~Served from 8 to 10 in the garden room.^Location~Ten minutes on foot from the station.^Long stays~Lower rates for a week or more.^Booking~Write or call, we answer the same day." \
"b|Ceramics^Pottery^Clay Works|Handmade cups, bowls and plates.^Stoneware for everyday use.^A small pottery with an open door.|Tableware~Plates fired at high temperature.^Classes~Wheel classes on weekday evenings.^Commissions~Sets for cafes and restaurants.^Glazes~Mixed in the studio from simple recipes.^Studio shop~Open on Fridays and Saturdays." \
"b|Music School^Piano Lessons^Music Room|Lessons for all ages.^Piano, guitar and singing.^Learn to play the music you love.|Piano~Lessons for beginners and returning players.^Guitar~Chords to fingerstyle.^Singing~Voice lessons for solo work.^Concerts~Students play twice a year.^Trial lesson~The first half hour is free.")"

    if [[ "${kind:-}" == "p" ]]; then
        name="$(mask_pick Anna Clara Daniel Elena Felix Hanna Iris Jonas Lena Lucas Maya Nina Oscar Paula Ruth Simon Tom Vera)"
        name+=" $(mask_pick Avery Bell Carter Dale Ellis Foster Grant Hale Hart Lowe Marsh Moreau Nolan Price Reyes Sato Vance Wells)"
    else
        name=$(mask_pick Alder Amber Ashgrove Birch Bluestone Bramble Brightwater Cedar Clover Copper Driftwood Eastgate Fern Fieldstone \
            Foxglove Granite Greenway Hazel Heron Highland Hillcrest Juniper Kestrel Lakeside Lantern Larch Linden Maple Meadow Mill Moss \
            Northfield Oakridge Orchard Pinecone Quiet\ Hill Red\ Door Riverside Rowan Saffron Saltmarsh Sparrow Stonebridge Sunfield \
            Thistle Tidewater Two\ Rivers Westbrook Willow Wren)
    fi
    IFS='^' read -ra opts <<<"${sfx:-}"
    name+=" $(mask_pick "${opts[@]}")"
    IFS='^' read -ra opts <<<"${tags:-}"
    tag=$(mask_pick "${opts[@]}")

    # Подписи разделов меню зависят от типа темы
    if [[ "${kind:-}" == "p" ]]; then
        sect=$(mask_pick "Selected work" "Recent projects" "Portfolio")
        blog_label=$(mask_pick "Journal" "Notes" "Blog")
    else
        sect=$(mask_pick "What we offer" "Our services" "What we do")
        blog_label=$(mask_pick "News" "Journal" "From the blog")
    fi

    # Все пункты контента (обычно 5) + три случайных для карточек и статей
    IFS='^' read -ra opts <<<"${items:-}"
    n=${#opts[@]}
    ((n >= 3)) || { warn "generate_mask_site: недостаточно пунктов контента"; return 1; }
    all_t=(); all_x=()
    for ((k = 0; k < n; k++)); do
        all_t+=("${opts[k]%%~*}")
        all_x+=("${opts[k]#*~}")
    done
    idx=()
    for ((k = 0; k < n; k++)); do idx+=("$k"); done
    for ((k = 0; k < n; k++)); do
        j=$(mask_rnd "$k" $((n - 1)))
        t=${idx[k]}; idx[k]=${idx[j]}; idx[j]=$t
    done
    ti=(); tx=(); pdate=()
    mon=(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)
    # Даты статей — только в прошлом: начинаем с прошлого месяца
    mo=$((10#$(date +%m 2>/dev/null || echo 1) - 2)); yy=$year
    ((mo >= 0)) || { mo=$((mo + 12)); yy=$((yy - 1)); }
    for ((k = 0; k < 3; k++)); do
        ti+=("${all_t[${idx[k]}]}")
        tx+=("${all_x[${idx[k]}]}")
        pdate+=("${mon[mo]} $(mask_rnd 1 28), $yy")
        mo=$((mo - $(mask_rnd 1 3)))
        ((mo >= 0)) || { mo=$((mo + 12)); yy=$((yy - 1)); }
    done

    read -r bg fg ac mu cd <<<"$(mask_pick "#f6f7f9 #1f2328 #0969da #57606a #ffffff" "#fdfaf4 #3b2f24 #8a5a2b #7a6a5a #fffdf8" \
        "#111111 #eeeeee #d4a373 #a0a0a0 #1c1c1c" "#f4f1ea #2b2b2b #2f6f4f #6b6b6b #ffffff" "#fbfbfd #1d1d1f #c2410c #6e6e73 #ffffff" \
        "#eef3f8 #102a43 #1f6feb #52606d #ffffff" "#fff8f3 #3d2c2e #b5485d #8c7376 #ffffff" "#f7f7f2 #222222 #6a4c93 #666666 #ffffff" \
        "#0f172a #e2e8f0 #38bdf8 #94a3b8 #1e293b" "#fafaf9 #292524 #4d7c0f #78716c #ffffff")"
    font=$(mask_pick "-apple-system,Segoe UI,Roboto,sans-serif" "Georgia,serif" "Helvetica,Arial,sans-serif" \
        "ui-monospace,Menlo,Consolas,monospace" "Palatino,Book Antiqua,serif" "Verdana,Geneva,sans-serif")
    rad=$(mask_pick 0 4px 6px 10px 16px)
    addr=$(mask_rnd 2 180)" "$(mask_pick "Mill Lane" "Station Road" "Church Street" "Bridge Street" "Park Avenue" "Market Square" \
        "Garden Row" "Orchard Way" "River Walk" "Hill Road" "Elm Street" "Harbour Road" "Chapel Lane" "Meadow Close")
    copy="&copy; $year $name"

    # Реквизиты «живого» сайта
    found_year=$(mask_rnd 2005 2019)
    phone="+1 (555) 0$(mask_rnd 10 99)-$(mask_rnd 1000 9999)"
    hours=$(mask_pick "Mon-Fri 9:00-18:00, Sat 10:00-14:00" "Tue-Sat 10:00-17:00, closed Sunday and Monday" \
        "Daily 8:00-20:00" "Mon-Sat 7:00-15:00, Sunday closed")
    slug=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9' '-' | sed 's/--*/-/g; s/^-//; s/-$//')
    email="hello@${slug:-site}.example"

    # Динамически видимые mask_render_page переменные
    MS_NAME="$name"
    MS_SECT="$sect"
    MS_BLOG="$blog_label"
    MS_ADDR="$addr"
    MS_COPY="$copy"

    # ── Общие файлы сайта ───────────────────────────────────────────────
    cat > "${dir}/style.css" <<CSSEOF
:root{--bg:$bg;--fg:$fg;--ac:$ac;--mu:$mu;--cd:$cd;--rad:$rad;--line:${mu}33}
*{box-sizing:border-box}
body{margin:0;font-family:$font;background:var(--bg);color:var(--fg);line-height:1.6}
a{color:var(--ac)}
.wrap{max-width:960px;margin:0 auto;padding:0 20px}
header.site{background:var(--ac);color:var(--cd)}
header.site .wrap{display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:8px;padding-top:14px;padding-bottom:14px}
header.site b{font-size:18px}
header.site nav a{color:var(--cd);text-decoration:none;margin-left:16px;font-size:15px;opacity:.85}
header.site nav a.active,header.site nav a:hover{text-decoration:underline;opacity:1}
.hero{padding:56px 0 20px}
.hero h1{font-size:36px;margin:0 0 8px}
.hero p.lead{font-size:18px;color:var(--mu);max-width:640px;margin:0 0 20px}
.btn{display:inline-block;background:var(--ac);color:var(--cd);padding:10px 22px;border-radius:var(--rad);text-decoration:none}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:16px;padding:8px 0 32px}
.card{background:var(--cd);border:1px solid var(--line);border-radius:var(--rad);padding:18px}
.card b{display:block;margin-bottom:6px}
.card span{color:var(--mu);font-size:14px}
h1.sec,h2.sec{font-size:24px;margin:32px 0 10px}
.item{padding:16px 0;border-top:1px solid var(--line)}
.item h3{margin:0 0 4px;font-size:17px;color:var(--ac)}
.item p{margin:0;color:var(--mu)}
.meta{color:var(--mu);font-size:13px}
.post{padding:18px 0;border-top:1px solid var(--line)}
.post h3{margin:2px 0 4px;font-size:18px}
.post h3 a{color:var(--ac);text-decoration:none}
.post h3 a:hover{text-decoration:underline}
.post p{margin:0;color:var(--mu)}
.article{max-width:680px;margin:0 auto;padding:36px 20px 48px}
.article h1{font-size:30px;margin:8px 0 4px}
.article p{margin:14px 0}
.back{display:inline-block;margin-top:24px}
.info{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:16px;padding:8px 0 24px}
form{max-width:520px;padding:8px 0 48px}
label{display:block;margin:14px 0 4px;font-size:14px;color:var(--mu)}
input,textarea{width:100%;padding:10px 12px;border:1px solid var(--line);border-radius:var(--rad);background:var(--cd);color:var(--fg);font:inherit}
button{margin-top:16px;background:var(--ac);color:var(--cd);border:0;padding:10px 22px;border-radius:var(--rad);font:inherit;cursor:pointer}
footer.site{color:var(--mu);font-size:13px;padding:26px 0 40px;border-top:1px solid var(--line);margin-top:24px}
@media(max-width:640px){.hero h1{font-size:28px}header.site nav a{margin-left:10px}}
CSSEOF
    chmod 644 "${dir}/style.css" 2>/dev/null || true

    cat > "${dir}/favicon.svg" <<FAVEOF
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="64" height="64" rx="12" fill="$ac"/><text x="32" y="43" font-size="34" font-family="Georgia,serif" fill="$cd" text-anchor="middle">${name:0:1}</text></svg>
FAVEOF
    chmod 644 "${dir}/favicon.svg" 2>/dev/null || true

    printf 'User-agent: *\nAllow: /\n' > "${dir}/robots.txt" 2>/dev/null || true
    chmod 644 "${dir}/robots.txt" 2>/dev/null || true

    # ── Страницы ────────────────────────────────────────────────────────
    # 1. Главная
    body="<main class=\"wrap\">
<section class=\"hero\"><h1>${name}</h1><p class=\"lead\">${tag}</p><a class=\"btn\" href=\"services.html\">${sect}</a></section>
<section class=\"grid\">"
    for ((k = 0; k < 3; k++)); do
        body+="<div class=\"card\"><b>${ti[k]}</b><span>${tx[k]}</span></div>"
    done
    body+="</section>
<h2 class=\"sec\">${blog_label}</h2>"
    for ((k = 0; k < 2; k++)); do
        body+="<div class=\"post\"><span class=\"meta\">${pdate[k]}</span><h3><a href=\"post-$((k + 1)).html\">${ti[k]}</a></h3><p>${tx[k]}</p></div>"
    done
    body+="</main>"
    mask_render_page "$dir" "index.html" "home" "" "$body"

    # 2. О нас
    about_pool=(
        "${name} was started in ${found_year} by a small team who wanted to do things slowly and properly."
        "What began as a one-room workshop has become a familiar address for people from the neighbourhood."
        "We keep the list of things we do on purpose, so every one of them can be done well."
        "Most of what we know was learned by hand, one project at a time, over many years."
        "People come back because nothing here is rushed and nothing is hidden."
        "A plain and honest way of working is still the best one we know."
    )
    pidx=()
    for ((k = 0; k < 6; k++)); do pidx+=("$k"); done
    for ((k = 0; k < 6; k++)); do
        j=$(mask_rnd "$k" 5)
        t=${pidx[k]}; pidx[k]=${pidx[j]}; pidx[j]=$t
    done
    body="<main class=\"wrap\">
<h1 class=\"sec\">About ${name}</h1>
<p>${about_pool[${pidx[0]}]}</p>
<p>${about_pool[${pidx[1]}]}</p>
<p>${about_pool[${pidx[2]}]}</p>
<section class=\"grid\">"
    for ((k = 0; k < 3; k++)); do
        body+="<div class=\"card\"><b>${ti[k]}</b><span>${tx[k]}</span></div>"
    done
    body+="</section>
<p class=\"meta\">Established ${found_year}. ${addr}</p>"
    [[ -n "${foot:-}" ]] && body+="<p class=\"meta\">${foot}</p>"
    body+="</main>"
    mask_render_page "$dir" "about.html" "about" "About" "$body"

    # 3. Услуги / разделы
    body="<main class=\"wrap\">
<h1 class=\"sec\">${sect}</h1>"
    for ((k = 0; k < n; k++)); do
        body+="<div class=\"item\"><h3>${all_t[k]}</h3><p>${all_x[k]}</p></div>"
    done
    body+="<p class=\"meta\">${hours}. If your question is not listed here, just call us.</p>
</main>"
    mask_render_page "$dir" "services.html" "sect" "$sect" "$body"

    # 4. Блог (список)
    body="<main class=\"wrap\">
<h1 class=\"sec\">${blog_label}</h1>"
    for ((k = 0; k < 3; k++)); do
        body+="<div class=\"post\"><span class=\"meta\">${pdate[k]}</span><h3><a href=\"post-$((k + 1)).html\">${ti[k]}</a></h3><p>${tx[k]}</p></div>"
    done
    body+="</main>"
    mask_render_page "$dir" "blog.html" "blog" "$blog_label" "$body"

    # 5-7. Статьи блога
    intro_pool=(
        "We have been meaning to write this down for a while, so here it is."
        "A short note from the workshop, written between two jobs."
        "Some news from us, in case you were wondering what we have been up to."
        "This started as a question from a customer and turned into a small project."
        "A few words about how this came about, for anyone interested."
    )
    outro_pool=(
        "If that sounds like something you need, write to us and we will find a time."
        "We will add more photos once the next batch is ready."
        "Thanks for reading, and see you soon."
        "Questions are welcome by phone or at the front desk."
        "More details will follow next week."
    )
    for ((k = 0; k < 3; k++)); do
        intro=$(mask_pick "${intro_pool[@]}")
        outro=$(mask_pick "${outro_pool[@]}")
        body="<main><article class=\"article\">
<p class=\"meta\">${pdate[k]}</p>
<h1>${ti[k]}</h1>
<p>${intro}</p>
<p>${tx[k]}</p>
<p>${outro}</p>
<a class=\"back\" href=\"blog.html\">&larr; Back to ${blog_label}</a>
</article></main>"
        mask_render_page "$dir" "post-$((k + 1)).html" "blog" "${ti[k]}" "$body"
    done

    # 8. Контакты
    body="<main class=\"wrap\">
<h1 class=\"sec\">Contact</h1>
<section class=\"info\">
<div class=\"card\"><b>Address</b><span>${addr}</span></div>
<div class=\"card\"><b>Hours</b><span>${hours}</span></div>
<div class=\"card\"><b>Phone</b><span>${phone}</span></div>
<div class=\"card\"><b>Email</b><span>${email}</span></div>
</section>
<form>
<label for=\"cf-name\">Name</label><input id=\"cf-name\" name=\"name\">
<label for=\"cf-email\">Email</label><input id=\"cf-email\" type=\"email\" name=\"email\">
<label for=\"cf-msg\">Message</label><textarea id=\"cf-msg\" name=\"message\" rows=\"4\"></textarea>
<button type=\"submit\">Send</button>
</form>
</main>"
    mask_render_page "$dir" "contact.html" "contact" "Contact" "$body"

    local count
    count=$(find "$dir" -maxdepth 1 -name '*.html' 2>/dev/null | wc -l)
    info "Маскирующий сайт сгенерирован: $dir (${count} страниц)"
}

configure_nginx() {
    stage "Настройка Nginx"
    NGINX_PORT=$(ask "Порт Nginx [443]: " "443")
    [[ "$NGINX_PORT" =~ ^[0-9]+$ ]] || NGINX_PORT="443"
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true
    ufw allow 80/tcp >/dev/null 2>&1 || true
    rm -f /etc/nginx/sites-enabled/default 2>/dev/null || true
    if grep -q 'telemt_web' /etc/nginx/sites-available/default 2>/dev/null; then
        rm -f /etc/nginx/sites-available/default 2>/dev/null || true
    fi
    mkdir -p /etc/nginx/sites-enabled /var/www/3xui-mask
    generate_mask_site /var/www/3xui-mask
}

# ── 6. Создание inbounds через SQLite ───────────────────────────────────────
configure_protocols() {
    stage "Настройка 8 протоколов"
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
    local reserved_ports="${RESERVED_PORTS},${PANEL_PORT:-2096},${SUB_PORT:-2097},${NGINX_PORT:-443}"
    [[ -n "${OLCRTC_ADMIN_PORT_DETECTED:-}" ]] && reserved_ports="${reserved_ports},${OLCRTC_ADMIN_PORT_DETECTED}"
    [[ -n "${OLCRTC_SUB_PORT_DETECTED:-}" ]] && reserved_ports="${reserved_ports},${OLCRTC_SUB_PORT_DETECTED}"
    REALITY_PORT=$(pick_free_port "${reserved_ports}") || REALITY_PORT=$(shuf -i 10000-60000 -n 1)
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

    local vuuid; vuuid=$(gen_uuid)
    local omega_pass; omega_pass=$(gen_pass 16)
    local tpass="$omega_pass"
    local spass="$omega_pass"
    local tupass="$omega_pass"
    local omega_email="omega"
    local omega_sub_id
    omega_sub_id=$(openssl rand -hex 8 2>/dev/null | tr -dc 'a-z0-9' | head -c 16)
    [[ -z "$omega_sub_id" ]] && omega_sub_id=$(gen_pass 16 | tr 'A-Z' 'a-z')
    OMEGA_SUB_ID="$omega_sub_id"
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
    # Миграция: удаляем инбаунды из установок до LUDI, чтобы не было дублей.
    local legacy_tag_prefix="3xui-ins""taller-"
    sqlite3 "$XUI_DB" "DELETE FROM inbounds WHERE tag LIKE 'ludi-%' OR tag LIKE '${legacy_tag_prefix}%';" 2>/dev/null || true
    # Старые версии инсталлятора добавляли клиентов только в JSON inbound-настроек.
    # В 3x-ui вкладка "Клиенты" и runtime-конфиг берут клиентов из таблиц
    # clients/client_inbounds; на свежей установке сидер ClientsTable мог быть
    # помечен выполненным до вставки наших инбаундов. Сбрасываем метку, чтобы
    # следующий старт x-ui пересоздал client records/links из settings.clients.
    sqlite3 "$XUI_DB" "DELETE FROM history_of_seeders WHERE seeder_name='ClientsTable';" 2>/dev/null || true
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
    local reality_settings reality_stream hy2_settings hy2_stream xhttp_settings xhttp_stream vlessws_settings vlessws_stream trojan_settings trojan_stream vmess_settings vmess_stream ss_settings ss_stream tuic_settings
    reality_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"flow\":\"xtls-rprx-vision\",\"email\":\"${omega_email}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}],\"decryption\":\"none\",\"fallbacks\":[]}"
    reality_stream="{\"network\":\"tcp\",\"security\":\"reality\",\"realitySettings\":{\"show\":false,\"xver\":0,\"dest\":\"${reality_sni}:443\",\"target\":\"${reality_sni}:443\",\"serverNames\":[\"${reality_sni}\"],\"privateKey\":\"${rprivate}\",\"publicKey\":\"${rpub}\",\"settings\":{\"publicKey\":\"${rpub}\",\"fingerprint\":\"chrome\",\"serverName\":\"\",\"spiderX\":\"/\"},\"minClient\":\"\",\"maxClient\":\"\",\"maxTimediff\":0,\"shortIds\":[\"${rsk}\"]},\"tcpSettings\":{\"acceptProxyProtocol\":false,\"header\":{\"type\":\"none\"}}}"
    add_inbound "${remark_prefix}REALITY-Vision" "$REALITY_PORT" "vless" "" "$reality_settings" "$reality_stream" "ludi-reality"
    hy2_settings="{\"version\":2,\"clients\":[{\"email\":\"${omega_email}\",\"auth\":\"${omega_pass}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}]}"
    hy2_stream="{\"network\":\"hysteria\",\"security\":\"tls\",\"tlsSettings\":{\"serverName\":\"${pub_host}\",\"minVersion\":\"1.2\",\"maxVersion\":\"1.3\",\"certificates\":[{\"certificateFile\":\"${s_cert}\",\"keyFile\":\"${s_key}\"}],\"alpn\":[\"h3\"]},\"hysteriaSettings\":{\"version\":2}}"
    add_inbound "${remark_prefix}Hysteria2" "$HY2_PORT" "hysteria" "" "$hy2_settings" "$hy2_stream" "ludi-hy2"
    # Nginx-proxied inbounds: TLS is terminated by nginx, backend must be plain (no TLS).
    xhttp_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"${omega_email}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}],\"decryption\":\"none\"}"
    xhttp_stream="{\"network\":\"xhttp\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"xhttpSettings\":{\"path\":\"${XHTTP_PATH}\",\"host\":\"\",\"headers\":{}}}"
    add_inbound "${remark_prefix}XHTTP" "2444" "vless" "127.0.0.1" "$xhttp_settings" "$xhttp_stream" "ludi-xhttp"
    vlessws_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"${omega_email}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}],\"decryption\":\"none\"}"
    vlessws_stream="{\"network\":\"ws\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"wsSettings\":{\"path\":\"${VLESS_WS_PATH}\",\"headers\":{}}}"
    add_inbound "${remark_prefix}VLESS-WebSocket" "2445" "vless" "127.0.0.1" "$vlessws_settings" "$vlessws_stream" "ludi-vless-ws"
    trojan_settings="{\"clients\":[{\"password\":\"${tpass}\",\"email\":\"${omega_email}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}],\"fallbacks\":[]}"
    trojan_stream="{\"network\":\"grpc\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"grpcSettings\":{\"serviceName\":\"${TROJAN_GRPC_SERVICE}\",\"multiMode\":false}}"
    add_inbound "${remark_prefix}Trojan-gRPC" "2446" "trojan" "127.0.0.1" "$trojan_settings" "$trojan_stream" "ludi-trojan"
    vmess_settings="{\"clients\":[{\"id\":\"${vuuid}\",\"email\":\"${omega_email}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}]}"
    vmess_stream="{\"network\":\"ws\",\"security\":\"none\",\"externalProxy\":[{\"forceTls\":\"tls\",\"dest\":\"${pub_host}\",\"port\":${NGINX_PORT},\"remarks\":\"\"}],\"wsSettings\":{\"path\":\"${VMESS_WS_PATH}\",\"headers\":{}}}"
    add_inbound "${remark_prefix}VMess-WebSocket" "2447" "vmess" "127.0.0.1" "$vmess_settings" "$vmess_stream" "ludi-vmess"
    ss_settings="{\"method\":\"chacha20-ietf-poly1305\",\"password\":\"${spass}\",\"network\":\"tcp,udp\",\"clients\":[{\"email\":\"${omega_email}\",\"password\":\"${spass}\",\"method\":\"chacha20-ietf-poly1305\",\"subId\":\"${omega_sub_id}\",\"enable\":true}]}"
    ss_stream="{\"network\":\"tcp\",\"security\":\"none\"}"
    add_inbound "${remark_prefix}Shadowsocks" "$ss_port" "shadowsocks" "" "$ss_settings" "$ss_stream" "ludi-ss"
    ufw allow "${ss_port}/tcp" >/dev/null 2>&1 || true
    ufw allow "${ss_port}/udp" >/dev/null 2>&1 || true
    tuic_settings="{\"server\":{\"certificate\":\"${s_cert}\",\"private_key\":\"${s_key}\",\"congestion_control\":\"bbr\",\"alpn\":[\"h3\"],\"udp_relay_mode\":\"native\",\"zero_rtt_handshake\":false,\"log_level\":\"warn\",\"sni\":\"${pub_host}\"},\"clients\":[{\"uuid\":\"${vuuid}\",\"id\":\"\",\"password\":\"${omega_pass}\",\"email\":\"${omega_email}\",\"subId\":\"${omega_sub_id}\",\"enable\":true}]}"
    add_inbound "${remark_prefix}TUIC" "$TUIC_PORT" "tuic" "" "$tuic_settings" "{}" "ludi-tuic"
    ufw allow "${REALITY_PORT}/tcp" >/dev/null 2>&1 || true
    ufw allow "${NGINX_PORT}/tcp" >/dev/null 2>&1 || true
    [[ -n "$s_cert" && -f "$s_cert" ]] && ufw allow "${HY2_PORT}/udp" >/dev/null 2>&1 || true && ufw allow "${TUIC_PORT}/udp" >/dev/null 2>&1 || true
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2
    local count; count=$(sqlite3 "$XUI_DB" "SELECT COUNT(*) FROM inbounds WHERE tag LIKE 'ludi-%';" 2>/dev/null || echo 0)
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
    local py_out rc
    py_out=$(python3 - "$XUI_DB" 2>&1 <<'PY'
import json, sqlite3, sys

db = sys.argv[1]
DEFAULT = {
  "log": {"access": "none", "dnsLog": False, "error": "", "loglevel": "warning", "maskAddress": ""},
  "api": {"tag": "api", "services": ["HandlerService", "LoggerService", "StatsService", "RoutingService"]},
  "inbounds": [{"tag": "api", "listen": "127.0.0.1", "port": 62789, "protocol": "tunnel", "settings": {"rewriteAddress": "127.0.0.1"}}],
  "outbounds": [
    {"tag": "direct", "protocol": "freedom", "settings": {"finalRules": [{"action": "block", "ip": ["geoip:private"]}, {"action": "allow"}]}},
    {"tag": "blocked", "protocol": "blackhole", "settings": {}}
  ],
  "policy": {"levels": {"0": {"statsUserDownlink": True, "statsUserUplink": True}}, "system": {"statsInboundDownlink": True, "statsInboundUplink": True, "statsOutboundDownlink": False, "statsOutboundUplink": False}},
  "routing": {"domainStrategy": "AsIs", "rules": [
    {"type": "field", "inboundTag": ["api"], "outboundTag": "api"},
    {"type": "field", "outboundTag": "blocked", "ip": ["geoip:private"]},
    {"type": "field", "outboundTag": "blocked", "protocol": ["bittorrent"]}
  ]},
  "stats": {},
  "metrics": {"listen": "127.0.0.1:11111", "tag": "metrics_out"}
}

def unwrap(v):
    for _ in range(8):
        if isinstance(v, str):
            v = json.loads(v)
        if not isinstance(v, dict):
            return v
        inner = v.get("xraySetting")
        if inner is None:
            return v
        # Real config has these keys; wrapped payload does not.
        if any(k in v for k in ("inbounds", "outbounds", "routing", "api", "dns", "log", "policy", "stats")):
            return v
        v = inner
    return v

con = sqlite3.connect(db)
cur = con.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT)")
cur.execute("SELECT value FROM settings WHERE key='xrayTemplateConfig' LIMIT 1")
row = cur.fetchone()
raw = row[0] if row and row[0] else None
source = "default"
cfg = None
if raw:
    try:
        cfg = unwrap(json.loads(raw))
        if isinstance(cfg, dict):
            source = "existing"
        else:
            cfg = None
    except Exception:
        cfg = None
if not isinstance(cfg, dict):
    cfg = json.loads(json.dumps(DEFAULT))
    source = "default"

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

new_rule = {"type": "field", "domain": ["geosite:category-ads-all"], "outboundTag": "blocked"}

def is_ads_block_rule(r):
    return isinstance(r, dict) and r.get("outboundTag") == "blocked" and "geosite:category-ads-all" in (r.get("domain") or [])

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

# Verify the rule is actually present after write.
cur.execute("SELECT value FROM settings WHERE key='xrayTemplateConfig' LIMIT 1")
row = cur.fetchone()
ok = False
if row and row[0]:
    try:
        v = unwrap(json.loads(row[0]))
        rs = ((v or {}).get("routing") or {}).get("rules") or []
        ok = any(is_ads_block_rule(r) for r in rs)
    except Exception:
        ok = False
print(("OK" if ok else "MISS") + ":" + source)
sys.exit(0 if ok else 2)
PY
    )
    rc=$?
    if [[ $rc -eq 0 ]]; then
        info "Правило маршрутизации добавлено: Block Ads (geosite:category-ads-all -> blocked) [${py_out}]"
    else
        warn "Не удалось добавить правило блокировки рекламы (${py_out:-rc=$rc}, см. $LOG)"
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
    local count; count=$(sqlite3 "$XUI_DB" "SELECT COUNT(*) FROM inbounds WHERE tag LIKE 'ludi-%';" 2>/dev/null || echo 0)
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
        NODE_API_TOKEN=$("$xui_bin" setting -getApiToken -tokenName=ludi-node -tokenScope=admin 2>>"$LOG" \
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
             DELETE FROM api_tokens WHERE name='ludi-node';
             INSERT INTO api_tokens (name, token, enabled, created_at, scope, expires_at) VALUES ('ludi-node', '$h', 1, $now, 'admin', 0);" >>"$LOG" 2>&1; then
            NODE_API_TOKEN="$pt"
        fi
    fi

    if [[ -n "$NODE_API_TOKEN" ]]; then
        info "API-токен узла создан (имя: ludi-node, scope: admin)"
    else
        warn "Не удалось создать API-токен. Создайте его вручную: панель → Settings → API Tokens → Create (scope: admin)"
    fi
}

# ── 9. Финальная настройка Nginx и итоговый вывод ──────────────────────────
write_nginx_config() {
    [[ "$INSTALL_3XUI" -eq 0 ]] && return 0
    stage "Финальная настройка Nginx"
    local wbp_clean="/${WBP}/"
    wbp_clean=$(echo "$wbp_clean" | sed 's#//*#/#g')
    local server_names="_"
    [[ -n "${domain:-}" ]] && server_names="${domain} _"
    local cascade_inc=""
    [[ -s /etc/nginx/ludi-cascade-locations.conf ]] && cascade_inc="    include /etc/nginx/ludi-cascade-locations.conf;"
    cat > /etc/nginx/sites-enabled/3xui-main.conf <<NGINXEOF
server {
    listen ${NGINX_PORT} ssl http2 default_server;
${cascade_inc}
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
    location / { root /var/www/3xui-mask; index index.html; try_files \$uri \$uri.html \$uri/ /index.html; }
}
server {
    listen 80 default_server;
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
}

show_3xui_summary() {
    [[ "$INSTALL_3XUI" -eq 1 ]] || return 0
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
    local omega_sub_url=""
    if [[ -n "${OMEGA_SUB_ID:-}" ]]; then
        omega_sub_url="${sub_url}${OMEGA_SUB_ID}"
    fi
    echo -e "${C}────────────────────────────────────────────${NC}"
    echo -e "  ${C}Логин:${NC}     ${USERNAME}"
    echo -e "  ${C}Пароль:${NC}    ${PASSWORD}"
    echo -e "  ${C}Порт панели:${NC} ${PANEL_PORT}"
    echo -e "  ${C}URL панели:${NC}  ${panel_url}"
    echo -e "  ${C}URL подписки (база):${NC} ${sub_url}"
    if [[ -n "$omega_sub_url" ]]; then
        echo -e "  ${C}Клиент:${NC}      omega (назначен на все инбаунды)"
        echo -e "  ${C}Подписка omega:${NC} ${omega_sub_url}"
    fi
    echo -e "  ${C}IP сервера:${NC}  ${real_ip}"
    echo -e "  ${C}Роль панели:${NC} ${PANEL_ROLE}"
    echo -e "  ${C}Protocols:${NC}   REALITY, Hysteria2, XHTTP, VLESS-WS, Trojan-gRPC, VMess-WS, Shadowsocks, TUIC"
    local tg_state="выключен"
    [[ "$(sqlite3 "$XUI_DB" "SELECT value FROM settings WHERE key='tgBotEnable' LIMIT 1;" 2>/dev/null || true)" == "true" ]] && tg_state="включён (${C}sudo ludi --tg-bot off${NC} для отключения)"
    echo -e "  ${C}Telegram-бот:${NC} ${tg_state}"
    if [[ -n "$omega_sub_url" ]]; then
        echo -e "${C}────────────────────────────────────────────${NC}"
        echo -e "  ${C}QR подписки omega:${NC}"
        if command -v qrencode >/dev/null 2>&1; then
            qrencode -t ANSIUTF8 -o - "$omega_sub_url" 2>/dev/null || qrencode -t UTF8 -o - "$omega_sub_url" 2>/dev/null || qrencode -o - "$omega_sub_url" 2>/dev/null || warn "Не удалось отрисовать QR-код (ссылка выше)"
        else
            warn "qrencode не найден, QR не выведен (используйте ссылку выше)"
        fi
    fi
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
}

show_olcrtc_summary() {
    [[ "$INSTALL_OLCRTC" -eq 1 ]] || return 0
    local pub ip admin_user admin_pass
    ip=$(get_ip)
    pub="${domain:-$ip}"
    if [[ -f /etc/olcrtc/admin.env ]]; then
        admin_user=$(grep -E '^OLCRTC_ADMIN_USER=' /etc/olcrtc/admin.env 2>/dev/null | cut -d= -f2-)
        admin_pass=$(grep -E '^OLCRTC_ADMIN_PASS=' /etc/olcrtc/admin.env 2>/dev/null | cut -d= -f2-)
    fi
    echo -e "${C}============================================${NC}"
    echo -e "  ${G}OlConnect_manager (olcRTC) установлен${NC}"
    if [[ -n "${OLCRTC_ADMIN_PORT_DETECTED:-}" ]]; then
        echo -e "  ${C}Admin UI:${NC}   https://${pub}:${OLCRTC_ADMIN_PORT_DETECTED}"
    else
        echo -e "  ${C}Admin UI:${NC}   проверьте /etc/olcrtc/admin.env (порт 8443/9443/...)"
    fi
    echo -e "  ${C}Пользователь:${NC} ${admin_user:-admin}"
    echo -e "  ${C}Пароль:${NC}      ${admin_pass:-admin}"
    if [[ -n "${OLCRTC_SUB_PORT_DETECTED:-}" ]]; then
        echo -e "  ${C}Подписка:${NC}   https://${pub}:${OLCRTC_SUB_PORT_DETECTED}/sub/ (внутренний сервис olcRTC)"
    fi
    echo -e "  ${Y}Сервисы:${NC}    olcrtc-server.service, olcrtc-admin.service"
    echo -e "${C}============================================${NC}"
}


# Повторный вывод итоговой сводки (пароли, ссылки, QR) без переустановки.
show_saved_summary() {
    check_root
    if [[ ! -s "$LUDI_SUMMARY_FILE" ]]; then
        warn "Сохранённая сводка не найдена: ${LUDI_SUMMARY_FILE}"
        printf 'Установка: sudo bash -c "$(curl -sSfL %s)"\n' "$LUDI_REPO_URL"
        return 1
    fi
    cat "$LUDI_SUMMARY_FILE"
}

show_help() {
    echo -e "${C}Lotus Universal Door Installer (LUDI) v${LUDI_VERSION}${NC}"
    echo ""
    echo "Использование: sudo ludi [команда]"
    echo ""
    echo "  (без аргументов)    установка / повторная настройка компонентов"
    echo "  --show, show        вывести итоговую сводку (пароли, ссылки, QR)"
    echo "  --cascade <cmd>     управление каскадом (add|remove|sync|list|restrict|add-entry)"
    echo "  --tg-bot [off]      включить/отключить Telegram-бот 3x-ui"
    echo "  --uninstall         удалить установленные компоненты"
    echo "  --help              эта справка"
    echo ""
    echo "Сводка сохраняется в ${LUDI_SUMMARY_FILE} (права 0600)."
}

show_cascade_summary() {
    [[ "${INSTALL_CASCADE:-0}" -eq 1 || -s "${CASCADE_EXITS_CONF:-}" ]] || return 0
    echo -e "${C}============================================${NC}"
    echo -e "  ${G}LUDI каскад: RU-вход → EU-выходы${NC}"
    local line flag
    while IFS='|' read -r _id cc label host _su _sp _svc _pr _sec _combo _pp _en _entry _protos; do
        [[ -z "${host:-}" ]] && continue
        flag=$(cascade_flag "${cc:-}")
        echo -e "  ${C}${flag} ${label}:${NC} ${host} (${_combo})"
    done < "${CASCADE_EXITS_CONF:-/dev/null}"
    [[ -s "${CASCADE_STANDALONE_CONF:-}" ]] && echo -e "  ${D}Отдельные EU без 3x-ui: $(wc -l < "$CASCADE_STANDALONE_CONF") шт.${NC}"
    echo -e "  ${Y}Управление:${NC} sudo ludi --cascade add|remove|sync|list|restrict|add-entry"
    echo -e "${C}============================================${NC}"
}

# Весь итоговый вывод одним блоком и одновременно в файл для `ludi --show`.
show_final_summary() {
    mkdir -p "$LUDI_STATE_DIR" >/dev/null 2>&1 || true
    chmod 700 "$LUDI_STATE_DIR" >/dev/null 2>&1 || true
    : > "$LUDI_SUMMARY_FILE" 2>/dev/null || return 0
    chmod 600 "$LUDI_SUMMARY_FILE" >/dev/null 2>&1 || true
    {
        show_3xui_summary
        show_olcrtc_summary
        show_mtproto_summary
        show_telemt_panel_summary
        show_cascade_summary
    } | tee "$LUDI_SUMMARY_FILE"
}

write_state_env() {
    mkdir -p "$LUDI_STATE_DIR" >/dev/null 2>&1 || return 0
    chmod 700 "$LUDI_STATE_DIR" >/dev/null 2>&1 || true
    cat > "$LUDI_STATE_ENV" <<ENVEOF
LUDI_VERSION=${LUDI_VERSION}
INSTALL_MODE=${INSTALL_MODE:-}
INSTALL_3XUI=${INSTALL_3XUI:-0}
INSTALL_OLCRTC=${INSTALL_OLCRTC:-0}
INSTALL_MTPROTO=${INSTALL_MTPROTO:-0}
PANEL_ROLE=${PANEL_ROLE:-master}
PANEL_PORT=${PANEL_PORT:-}
NGINX_PORT=${NGINX_PORT:-443}
USERNAME=${USERNAME:-}
PASSWORD=${PASSWORD:-}
PANEL_BASE_PATH=${PANEL_BASE_PATH:-}
SUB_PORT=${SUB_PORT:-2097}
MTPROTO_PORT=${MTPROTO_PORT:-}
MTPROTO_WEB_HOST=${MTPROTO_WEB_HOST:-}
MTPROTO_WEB_USER=${MTPROTO_WEB_USER:-}
MTPROTO_WEB_SECRET=${MTPROTO_WEB_SECRET:-}
TELEMT_PANEL_PORT=${TELEMT_PANEL_PORT:-}
TELEMT_PANEL_ADMIN_USER=${TELEMT_PANEL_ADMIN_USER:-}
TELEMT_PANEL_ADMIN_PASS=${TELEMT_PANEL_ADMIN_PASS:-}
ENVEOF
    chmod 600 "$LUDI_STATE_ENV" >/dev/null 2>&1 || true
}

# ── Каскад RU → EU: состояние, SSH и управление выходами ────────────────────
# Формат exits.conf (| Разделитель, одна строка на выход):
#   id|country|label|host|ssh_user|ssh_port|service_port|service_proto|service_secret|combo|panel_port|enabled|entry_id|protocols|panel_access (ru|any|ip:<addr>)|node_id (- если не добавлен как узел)
# Формат entries.conf (одна строка на RU-вход, заложено под несколько RU):
#   entry_id|host|public_ip|created_at
# Формат standalone.conf (EU без 3x-ui, не является каскадным выходом):
#   id|country|label|host|combo|entry_id

cascade_init_state() {
    mkdir -p "$CASCADE_DIR" >/dev/null 2>&1 || return 1
    chmod 700 "$CASCADE_DIR" >/dev/null 2>&1 || true
    for f in "$CASCADE_EXITS_CONF" "$CASCADE_ENTRIES_CONF" "$CASCADE_STANDALONE_CONF"; do
        touch "$f" 2>/dev/null || true
        chmod 600 "$f" 2>/dev/null || true
    done
}

cascade_load_entry() {
    cascade_init_state || return 1
    local ip; ip=$(get_ip)
    LUDI_ENTRY_ID=$(hostname 2>/dev/null | tr -cd 'a-zA-Z0-9' | cut -c1-16)
    [[ -z "$LUDI_ENTRY_ID" ]] && LUDI_ENTRY_ID="ru$(echo "$ip" | tr -cd '0-9' | cut -c1-6)"
    if ! grep -qF "|${ip}|" "$CASCADE_ENTRIES_CONF" 2>/dev/null; then
        echo "${LUDI_ENTRY_ID}|$(hostname -f 2>/dev/null || echo "$ip")|${ip}|$(date +%Y-%m-%d)" >> "$CASCADE_ENTRIES_CONF"
    fi
}

cascade_ssh_key_setup() {
    cascade_init_state || return 1
    if [[ ! -f "$CASCADE_KEY" ]]; then
        ssh-keygen -t ed25519 -N '' -f "$CASCADE_KEY" -q </dev/null || return 1
        chmod 600 "$CASCADE_KEY"
        chmod 644 "${CASCADE_KEY}.pub"
    fi
    if ! command -v sshpass >/dev/null 2>&1; then
        apt-get install -y -qq sshpass >/dev/null 2>&1 || true
    fi
}

# Выполнение команды на EU: сначала по паролю (однократно), затем по ключу.
cascade_ssh() {
    local host="$1" port="$2" user="$3" pass="${4:-}" cmd="$5"
    local opts="-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$CASCADE_DIR/known_hosts -o ConnectTimeout=10"
    if [[ -n "$pass" ]]; then
        if command -v sshpass >/dev/null 2>&1; then
            sshpass -p "$pass" ssh $opts -p "$port" "${user}@${host}" "$cmd"
            return $?
        fi
    fi
    ssh -i "$CASCADE_KEY" -o BatchMode=yes $opts -p "$port" "${user}@${host}" "$cmd"
}

cascade_bootstrap_key() {
    local host="$1" port="$2" user="$3" pass="$4"
    cascade_ssh_key_setup || return 1
    [[ -n "$pass" ]] || return 0
    local opts="-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$CASCADE_DIR/known_hosts -o ConnectTimeout=10"
    if command -v sshpass >/dev/null 2>&1; then
        sshpass -p "$pass" ssh-copy-id -i "${CASCADE_KEY}.pub" $opts -p "$port" "${user}@${host}" >>"$LOG" 2>&1 || return 1
    fi
    cascade_ssh "$host" "$port" "$user" "" "true" >/dev/null 2>&1
}

cascade_scp() {
    local src="$1" host="$2" port="$3" user="$4" dst="$5"
    scp -i "$CASCADE_KEY" -o StrictHostKeyChecking=accept-new \
        -o "UserKnownHostsFile=$CASCADE_DIR/known_hosts" -P "$port" "$src" "${user}@${host}:${dst}" >>"$LOG" 2>&1
}

cascade_flag() { flag_from_country_code "$1"; }

# Состав EU из меню 1–7; 3x-ui обязателен только для каскадного выхода.
cascade_combo_has_xui() {
    case "$1" in 1|2|3|4) return 0 ;; *) return 1 ;; esac
}

cascade_combo_label() {
    case "$1" in
        1) echo "3x-ui" ;;
        2) echo "3x-ui+meko" ;;
        3) echo "3x-ui+olcrtc" ;;
        4) echo "3x-ui+olcrtc+meko" ;;
        5) echo "olcrtc" ;;
        6) echo "olcrtc+meko" ;;
        7) echo "meko" ;;
        *) echo "unknown" ;;
    esac
}

# AUTO_ANSWERS для установки выбранной комбинации на свежем EU-сервере.
cascade_eu_answers() {
    local combo="$1" ans="$1"
    ans+=$'\nmaster\n\n\n\n\n'   # роль, порт панели, webBasePath, порт nginx, домен
    ans+="n"                           # Telegram-бот (не включаем на EU по умолчанию)
    case "$combo" in
        3|4) ans+=$'\n\n\n\n' ;;  # carrier, transport, name, room_id
    esac
    case "$combo" in
        2|4|6|7) ans+=$'\n\n\n\n\n' ;;  # sni, port, web host, web user, web secret
    esac
    printf '%s\n' "$ans"
}

# Установка LUDI на EU (если ещё не установлен) с выбранной комбинацией.
cascade_ensure_eu_install() {
    local host="$1" port="$2" user="$3" combo="$4" answers_file="$5" installed=""
    installed=$(cascade_ssh "$host" "$port" "$user" "" "[ -f /etc/ludi/state.env ] && grep -o 'INSTALL_MODE=[^ ]*' /etc/ludi/state.env | head -1 || true" 2>/dev/null || true)
    if [[ -n "$installed" ]]; then
        info "LUDI на ${host} уже установлен (${installed}) — переустанавливать не буду"
        return 0
    fi
    if [[ ! -f "$LUDI_SH" ]]; then
        err "Локальный ${LUDI_SH} не найден — нечего скопировать на EU"
        return 1
    fi
    info "Устанавливаю LUDI на EU ${host} (состав: $(cascade_combo_label "$combo"))"
    cascade_scp "$LUDI_SH" "$host" "$port" "$user" "/tmp/ludi-cascade.sh" || return 1
    cascade_scp "$answers_file" "$host" "$port" "$user" "/tmp/ludi-cascade.answers" || return 1
    cascade_ssh "$host" "$port" "$user" "" \
        "LUDI_COUNTRY=\$(curl -fsS --max-time 6 https://ipwho.is/\$(curl -fsS --max-time 6 https://api.ipify.org) 2>/dev/null | python3 -c 'import sys,json;print(json.load(sys.stdin).get(\"country_code\",\"\"))' 2>/dev/null) AUTO_ANSWERS=\$(cat /tmp/ludi-cascade.answers) bash /tmp/ludi-cascade.sh" >>"$LOG" 2>&1 || return 1
    cascade_ssh "$host" "$port" "$user" "" "rm -f /tmp/ludi-cascade.sh /tmp/ludi-cascade.answers" >/dev/null 2>&1 || true
    return 0
}

# Создание одного служебного inbound на EU для соединений только с RU-входа.
# Выводит "порт|uuid".
cascade_eu_add_service_inbound() {
    local host="$1" port="$2" user="$3" entry_ip="$4" tag="$5"
    local svc_port svc_uuid py
    svc_port=$(cascade_ssh "$host" "$port" "$user" "" "shuf -i 20000-55000 -n 1" 2>/dev/null | tr -dc '0-9' || true)
    [[ "$svc_port" =~ ^[0-9]+$ ]] || { err "Не удалось подобрать порт на ${host}"; return 1; }
    svc_uuid=$(openssl rand -hex 16 2>/dev/null || cat /proc/sys/kernel/random/uuid | tr -d '-')
    py=$(cat <<'PYEOF'
import json, sqlite3, sys
db, svc_port, svc_uuid, tag = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
con = sqlite3.connect(db)
con.execute("CREATE TABLE IF NOT EXISTS inbounds (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER DEFAULT 1, up INTEGER DEFAULT 0, down INTEGER DEFAULT 0, total INTEGER DEFAULT 0, remark TEXT, enable INTEGER DEFAULT 1, expiry_time INTEGER DEFAULT 0, listen TEXT DEFAULT '', port INTEGER, protocol TEXT, settings TEXT, stream_settings TEXT, tag TEXT DEFAULT '', sniffing TEXT DEFAULT '{}', allocate TEXT DEFAULT '{}')")
con.execute("DELETE FROM inbounds WHERE tag=?", (tag,))
settings = json.dumps({"clients": [{"id": svc_uuid, "email": "ludi-cascade", "enable": True}], "decryption": "none"}, separators=(",", ":"))
stream = json.dumps({"network": "tcp", "security": "none"}, separators=(",", ":"))
con.execute("INSERT INTO inbounds (user_id, remark, enable, listen, port, protocol, settings, stream_settings, tag) VALUES (1, ?, 1, '', ?, 'vless', ?, ?, ?)",
            ("LUDI CASCADE (" + tag + ")", svc_port, settings, stream, tag))
con.execute("DELETE FROM history_of_seeders WHERE seeder_name='ClientsTable'")
con.commit()
con.close()
PYEOF
)
    local b64; b64=$(printf '%s' "$py" | base64 -w0)
    cascade_ssh "$host" "$port" "$user" "" \
        "python3 -c \"import base64;exec(base64.b64decode('${b64}').decode())\" /etc/x-ui/x-ui.db ${svc_port} ${svc_uuid} ${tag}" >>"$LOG" 2>&1 || return 1
    cascade_ssh "$host" "$port" "$user" "" \
        "ufw allow from ${entry_ip} to any port ${svc_port} proto tcp >/dev/null 2>&1 || true; systemctl restart x-ui >/dev/null 2>&1 || true" >>"$LOG" 2>&1 || true
    printf '%s|%s' "$svc_port" "$svc_uuid"
}

cascade_eu_del_service_inbound() {
    local host="$1" port="$2" user="$3" svc_port="$4" tag="$5" entry_ip="$6"
    cascade_ssh "$host" "$port" "$user" "" \
        "sqlite3 /etc/x-ui/x-ui.db \"DELETE FROM inbounds WHERE tag='${tag}';\" >/dev/null 2>&1 || true; \
         ufw delete allow from ${entry_ip} to any port ${svc_port} proto tcp >/dev/null 2>&1 || true; \
         systemctl restart x-ui >/dev/null 2>&1 || true" >>"$LOG" 2>&1 || true
}

# Уровень доступа к панели EU (панель проксируется nginx на 443, поэтому
# ограничивается 443 в UFW; служебный inbound открыт только с RU отдельно).
# access: "ru" | "any" | "ip:<адрес>"
cascade_eu_set_panel_access() {
    local host="$1" port="$2" user="$3" entry_ip="$4" access="${5:-ru}" panel_port="${6:-}"
    local cmd="ufw delete allow 443/tcp >/dev/null 2>&1 || true; \
ufw delete allow from ${entry_ip} to any port 443 proto tcp >/dev/null 2>&1 || true; \
ufw delete allow from any to any port 443 proto tcp >/dev/null 2>&1 || true"
    case "$access" in
        any)
            cmd+="; ufw allow 443/tcp >/dev/null 2>&1 || true" ;;
        ip:*)
            local extra_ip="${access#ip:}"
            cmd+="; ufw allow from ${entry_ip} to any port 443 proto tcp >/dev/null 2>&1 || true"
            [[ -n "$extra_ip" ]] && cmd+="; ufw allow from ${extra_ip} to any port 443 proto tcp >/dev/null 2>&1 || true" ;;
        *)
            cmd+="; ufw allow from ${entry_ip} to any port 443 proto tcp >/dev/null 2>&1 || true" ;;
    esac
    # Если webListen открыт напрямую, ограничиваем и порт панели.
    if [[ -n "$panel_port" ]]; then
        cmd+="; ufw delete allow ${panel_port}/tcp >/dev/null 2>&1 || true"
        case "$access" in
            any) cmd+="; ufw allow ${panel_port}/tcp >/dev/null 2>&1 || true" ;;
            ip:*)
                local extra_ip2="${access#ip:}"
                cmd+="; ufw allow from ${entry_ip} to any port ${panel_port} proto tcp >/dev/null 2>&1 || true"
                [[ -n "$extra_ip2" ]] && cmd+="; ufw allow from ${extra_ip2} to any port ${panel_port} proto tcp >/dev/null 2>&1 || true" ;;
            *) cmd+="; ufw allow from ${entry_ip} to any port ${panel_port} proto tcp >/dev/null 2>&1 || true" ;;
        esac
    fi
    cascade_ssh "$host" "$port" "$user" "" "$cmd" >>"$LOG" 2>&1 || true
}

cascade_next_id() {
    local country="$1" n=1 id
    while :; do
        id="${country,,}${n}"
        if ! grep -qE "^${id}\|" "$CASCADE_EXITS_CONF" 2>/dev/null && ! grep -qE "^${id}\|" "$CASCADE_STANDALONE_CONF" 2>/dev/null; then
            echo "$id"; return 0
        fi
        n=$((n+1))
        [[ "$n" -gt 99 ]] && { echo "${country,,}$(openssl rand -hex 2 | tr -dc 'a-z0-9')"; return 0; }
    done
}

# Повторная сборка конфигурации RU-мастера по реестру выходов.
cascade_rebuild_master() {
    cascade_rebuild_xray || return 1
    cascade_rebuild_inbounds || return 1
    local line p proto
    if [[ -s "$CASCADE_DIR/ufw-ports.conf" ]]; then
        while IFS='|' read -r p proto; do
            [[ "$p" =~ ^[0-9]+$ ]] || continue
            case "$proto" in
                tcp) ufw allow "${p}/tcp" >/dev/null 2>&1 || true ;;
                udp) ufw allow "${p}/udp" >/dev/null 2>&1 || true ;;
                both) ufw allow "${p}/tcp" >/dev/null 2>&1 || true; ufw allow "${p}/udp" >/dev/null 2>&1 || true ;;
            esac
        done < "$CASCADE_DIR/ufw-ports.conf"
    fi
    write_nginx_config || true
    configure_subscription || true
    show_final_summary >/dev/null || true
}

# Обновление outbounds и правил маршрутизации в xrayTemplateConfig.
# Правила каскада добавляются ПОСЛЕ Block Ads / geoip:private / bittorrent,
# чтобы приоритет блокировки рекламы не нарушался.
cascade_rebuild_xray() {
    python3 - "$CASCADE_EXITS_CONF" "$XUI_DB" <<'PY'
import json, sqlite3, sys

exits_conf, db = sys.argv[1], sys.argv[2]
DEFAULT = {
  "log": {"access": "none", "dnsLog": False, "error": "", "loglevel": "warning", "maskAddress": ""},
  "api": {"tag": "api", "services": ["HandlerService", "LoggerService", "StatsService", "RoutingService"]},
  "inbounds": [{"tag": "api", "listen": "127.0.0.1", "port": 62789, "protocol": "tunnel", "settings": {"rewriteAddress": "127.0.0.1"}}],
  "outbounds": [
    {"tag": "direct", "protocol": "freedom", "settings": {"finalRules": [{"action": "block", "ip": ["geoip:private"]}, {"action": "allow"}]}},
    {"tag": "blocked", "protocol": "blackhole", "settings": {}}
  ],
  "routing": {"domainStrategy": "AsIs", "rules": [
    {"type": "field", "inboundTag": ["api"], "outboundTag": "api"},
    {"type": "field", "outboundTag": "blocked", "ip": ["geoip:private"]},
    {"type": "field", "outboundTag": "blocked", "protocol": ["bittorrent"]},
    {"type": "field", "domain": ["geosite:category-ads-all"], "outboundTag": "blocked"}
  ]},
  "stats": {},
  "metrics": {"listen": "127.0.0.1:11111", "tag": "metrics_out"}
}

def unwrap(v):
    for _ in range(8):
        if isinstance(v, str):
            v = json.loads(v)
        if not isinstance(v, dict):
            return v
        inner = v.get("xraySetting")
        if inner is None or any(k in v for k in ("inbounds", "outbounds", "routing", "api", "dns", "log", "policy", "stats")):
            return v
        v = inner
    return v

con = sqlite3.connect(db)
cur = con.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT)")
cur.execute("SELECT value FROM settings WHERE key='xrayTemplateConfig' LIMIT 1")
row = cur.fetchone()
cfg = None
if row and row[0]:
    try:
        parsed = unwrap(json.loads(row[0]))
        if isinstance(parsed, dict):
            cfg = parsed
    except Exception:
        cfg = None
if cfg is None:
    cfg = json.loads(json.dumps(DEFAULT))

outbounds = cfg.setdefault("outbounds", [])
routing = cfg.setdefault("routing", {})
rules = routing.setdefault("rules", [])
outbounds[:] = [o for o in outbounds if not (isinstance(o, dict) and str(o.get("tag", "")).startswith("ludi-cascade-"))]
rules[:] = [r for r in rules if not (isinstance(r, dict) and str(r.get("outboundTag", "")).startswith("ludi-cascade-"))]

try:
    lines = [l.strip() for l in open(exits_conf, encoding="utf-8") if l.strip()]
except FileNotFoundError:
    lines = []

PROTOS = ["reality", "hy2", "xhttp", "vlessws", "trojan", "vmess", "ss", "tuic"]
for line in lines:
    parts = line.split("|")
    if len(parts) < 14 or parts[11] != "1":
        continue
    eid, country, label, host, _su, _sp, svc_port, _sproto, svc_secret, _combo, _pp, _en, _eid, protocols = parts[:14]
    try:
        svc_port = int(svc_port)
    except ValueError:
        continue
    otag = "ludi-cascade-" + eid
    outbounds.append({
        "tag": otag,
        "protocol": "vless",
        "settings": {"vnext": [{"address": host, "port": svc_port, "users": [{"id": svc_secret, "encryption": "none"}]}]},
        "streamSettings": {"network": "tcp", "security": "none"}
    })
    chosen = [x for x in protocols.split(",") if x in PROTOS] if protocols != "all" else PROTOS
    inbound_tags = ["ludi-c-" + eid + "-" + pr for pr in chosen]
    rules.append({"type": "field", "inboundTag": inbound_tags, "outboundTag": otag})

val = json.dumps(cfg, ensure_ascii=False, separators=(",", ":"))
cur.execute("UPDATE settings SET value=? WHERE key='xrayTemplateConfig'", (val,))
if cur.rowcount == 0:
    cur.execute("INSERT INTO settings (key, value) VALUES ('xrayTemplateConfig', ?)", (val,))
con.commit()
con.close()
print("CASCADE_XRAY_OK")
PY
    systemctl restart x-ui >/dev/null 2>&1 || true
    sleep 2
}

# Генерация клиентских инбаундов «страна × протокол» на RU-мастере.
# Порты, пути и учётные данные omega стабильны между пересборками (state.json).
cascade_rebuild_inbounds() {
    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1
    local xray_bin="${XUI_DIR}/bin/xray-linux-amd64"
    [[ ! -f "$xray_bin" ]] && xray_bin="${XUI_DIR}/bin/xray-linux-arm64-v8a"
    python3 - "$CASCADE_EXITS_CONF" "$CASCADE_DIR/state.json" "$XUI_DB" \
        "${LUDI_CASCADE_NGINX_LOC:-/etc/nginx/ludi-cascade-locations.conf}" "$CASCADE_DIR/ufw-ports.conf" \
        "${domain:-$(get_ip)}" "$SSL_CERT" "$SSL_KEY" "$xray_bin" "${RESERVED_PORTS}" <<'PY'
import base64, json, os, random, socket, sqlite3, subprocess, sys

exits_conf, state_path, db, nginx_loc, ufw_conf, pub_host, cert, key, xray_bin, reserved = sys.argv[1:]
PROTOS = ["reality", "hy2", "xhttp", "vlessws", "trojan", "vmess", "ss", "tuic"]
FLAGS = {
 "RU":"🇷🇺","FR":"🇫🇷","DE":"🇩🇪","NL":"🇳🇱","PL":"🇵🇱","GB":"🇬🇧","US":"🇺🇸","SE":"🇸🇪",
 "FI":"🇫🇮","NO":"🇳🇴","CH":"🇨🇭","LT":"🇱🇹","LV":"🇱🇻","EE":"🇪🇪","CA":"🇨🇦","SG":"🇸🇬",
 "TR":"🇹🇷","BG":"🇧🇬","RO":"🇷🇴","CZ":"🇨🇿","AT":"🇦🇹","IT":"🇮🇹","ES":"🇪🇸","IE":"🇮🇪",
 "BE":"🇧🇪","LU":"🇱🇺","DK":"🇩🇰","IS":"🇮🇸","PT":"🇵🇹","GR":"🇬🇷","HU":"🇭🇺","SK":"🇸🇰",
 "HR":"🇭🇷","SI":"🇸🇮","JP":"🇯🇵","KR":"🇰🇷","AU":"🇦🇺","BR":"🇧🇷","MX":"🇲🇽","IN":"🇮🇳",
 "AE":"🇦🇪","IL":"🇮🇱","ZA":"🇿🇦","UA":"🇺🇦","KZ":"🇰🇿","GE":"🇬🇪","AM":"🇦🇲","BY":"🇧🇾"
}
NAMES = {
 "reality": "REALITY-Vision", "hy2": "Hysteria2", "xhttp": "XHTTP",
 "vlessws": "VLESS-WebSocket", "trojan": "Trojan-gRPC",
 "vmess": "VMess-WebSocket", "ss": "Shadowsocks", "tuic": "TUIC"
}
NGINX_PROTOS = {"xhttp", "vlessws", "trojan", "vmess"}
DIRECT_FW = {"reality": "tcp", "hy2": "udp", "tuic": "udp", "ss": "both"}

state = {}
if os.path.exists(state_path):
    try:
        state = json.load(open(state_path, encoding="utf-8"))
    except Exception:
        state = {}
omega = state.get("omega") or {}
if not omega:
    omega = {
        "uuid": os.urandom(16).hex(),
        "pass": os.urandom(8).hex(),
        "subId": os.urandom(8).hex(),
        "rprivate": "", "rpub": "", "rsk": os.urandom(4).hex()
    }
    if os.path.exists(xray_bin):
        try:
            kp = subprocess.check_output([xray_bin, "x25519"], stderr=subprocess.DEVNULL, timeout=5).decode("utf-8", "replace")
            for line in kp.splitlines():
                low = line.lower()
                if "private" in low:
                    omega["rprivate"] = line.split(":")[-1].strip().split()[-1]
                elif "public" in low or "password" in low:
                    omega["rpub"] = line.split(":")[-1].strip().split()[-1]
        except Exception:
            pass
    state["omega"] = omega

ports = state.setdefault("ports", {})
paths = state.setdefault("paths", {})
used = set()
for x in reserved.split(","):
    if x.strip().isdigit():
        used.add(int(x.strip()))
for v in ports.values():
    used.add(int(v))

def pick_port():
    for _ in range(500):
        p = random.randint(10000, 60000)
        if p in used:
            continue
        try:
            s = socket.socket()
            s.bind(("0.0.0.0", p))
            s.close()
        except OSError:
            continue
        used.add(p)
        return p
    raise RuntimeError("no free port")

def get_port(key):
    if key not in ports or not str(ports[key]).isdigit():
        ports[key] = pick_port()
    return int(ports[key])

def get_path(key, proto):
    if key not in paths:
        if proto == "trojan":
            paths[key] = os.urandom(4).hex()
        else:
            paths[key] = "/" + os.urandom(5).hex()
    return paths[key]

def esc(v):
    return str(v).replace("'", "''")

con = sqlite3.connect(db)
cur = con.cursor()
cur.execute("CREATE TABLE IF NOT EXISTS inbounds (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER DEFAULT 1, up INTEGER DEFAULT 0, down INTEGER DEFAULT 0, total INTEGER DEFAULT 0, remark TEXT, enable INTEGER DEFAULT 1, expiry_time INTEGER DEFAULT 0, listen TEXT DEFAULT '', port INTEGER, protocol TEXT, settings TEXT, stream_settings TEXT, tag TEXT DEFAULT '', sniffing TEXT DEFAULT '{}', allocate TEXT DEFAULT '{}')")
cur.execute("DELETE FROM inbounds WHERE tag LIKE 'ludi-c-%'")

try:
    lines = [l.strip() for l in open(exits_conf, encoding="utf-8") if l.strip()]
except FileNotFoundError:
    lines = []

locations = []
fw_lines = []
count = 0
for line in lines:
    parts = line.split("|")
    if len(parts) < 14 or parts[11] != "1":
        continue
    eid, country, label, host, _su, _sp, svc_port, _sproto, svc_secret, _combo, _pp, _en, _entry, protocols = parts[:14]
    chosen = [x for x in protocols.split(",") if x in PROTOS] if protocols != "all" else PROTOS
    flag = FLAGS.get(country, "")
    prefix = (flag + " " if flag else ("[" + country + "] " if country else ""))
    if label and label.upper() != country.upper():
        prefix += label + " "

    for pr in chosen:
        key = eid + ":" + pr
        port = get_port(key)
        tag = "ludi-c-" + eid + "-" + pr
        remark = prefix + NAMES[pr]
        listen = "127.0.0.1" if pr in NGINX_PROTOS else ""
        ext = json.dumps([{"forceTls": "tls", "dest": pub_host, "port": 443, "remarks": ""}], separators=(",", ":"))
        uuid = omega["uuid"]; pwd = omega["pass"]; sub = omega["subId"]
        email = "omega"
        if pr == "reality":
            proto = "vless"
            settings = {"clients": [{"id": uuid, "flow": "xtls-rprx-vision", "email": email, "subId": sub, "enable": True}], "decryption": "none", "fallbacks": []}
            stream = {"network": "tcp", "security": "reality", "realitySettings": {"show": False, "xver": 0,
                "dest": "dl.google.com:443", "target": "dl.google.com:443", "serverNames": ["dl.google.com"],
                "privateKey": omega["rprivate"], "publicKey": omega["rpub"],
                "settings": {"publicKey": omega["rpub"], "fingerprint": "chrome", "serverName": "", "spiderX": "/"},
                "minClient": "", "maxClient": "", "maxTimediff": 0, "shortIds": [omega["rsk"]]},
                "tcpSettings": {"acceptProxyProtocol": False, "header": {"type": "none"}}}
        elif pr == "hy2":
            proto = "hysteria"
            settings = {"version": 2, "clients": [{"email": email, "auth": pwd, "subId": sub, "enable": True}]}
            stream = {"network": "hysteria", "security": "tls", "tlsSettings": {"serverName": pub_host,
                "minVersion": "1.2", "maxVersion": "1.3", "certificates": [{"certificateFile": cert, "keyFile": key}],
                "alpn": ["h3"]}, "hysteriaSettings": {"version": 2}}
        elif pr == "xhttp":
            proto = "vless"
            p = get_path(key, pr)
            settings = {"clients": [{"id": uuid, "email": email, "subId": sub, "enable": True}], "decryption": "none"}
            stream = {"network": "xhttp", "security": "none", "externalProxy": json.loads(ext),
                      "xhttpSettings": {"path": p, "host": "", "headers": {}}}
            locations.append("location %s { grpc_pass grpc://127.0.0.1:%d; grpc_set_header Host $host; grpc_read_timeout 300s; grpc_send_timeout 300s; client_body_timeout 300s; }" % (p, port))
        elif pr == "vlessws":
            proto = "vless"
            p = get_path(key, pr)
            settings = {"clients": [{"id": uuid, "email": email, "subId": sub, "enable": True}], "decryption": "none"}
            stream = {"network": "ws", "security": "none", "externalProxy": json.loads(ext),
                      "wsSettings": {"path": p, "headers": {}}}
            locations.append("location %s { proxy_pass http://127.0.0.1:%d; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection \"upgrade\"; proxy_set_header Host $host; proxy_read_timeout 86400; }" % (p, port))
        elif pr == "trojan":
            proto = "trojan"
            p = "/" + get_path(key, pr) + "/"
            settings = {"clients": [{"password": pwd, "email": email, "subId": sub, "enable": True}], "fallbacks": []}
            stream = {"network": "grpc", "security": "none", "externalProxy": json.loads(ext),
                      "grpcSettings": {"serviceName": get_path(key, pr), "multiMode": False}}
            locations.append("location %s { grpc_pass grpc://127.0.0.1:%d; grpc_set_header Host $host; }" % (p, port))
        elif pr == "vmess":
            proto = "vmess"
            p = get_path(key, pr)
            settings = {"clients": [{"id": uuid, "email": email, "subId": sub, "enable": True}]}
            stream = {"network": "ws", "security": "none", "externalProxy": json.loads(ext),
                      "wsSettings": {"path": p, "headers": {}}}
            locations.append("location %s { proxy_pass http://127.0.0.1:%d; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection \"upgrade\"; proxy_set_header Host $host; proxy_read_timeout 86400; }" % (p, port))
        elif pr == "ss":
            proto = "shadowsocks"
            settings = {"method": "chacha20-ietf-poly1305", "password": pwd, "network": "tcp,udp",
                        "clients": [{"email": email, "password": pwd, "method": "chacha20-ietf-poly1305", "subId": sub, "enable": True}]}
            stream = {"network": "tcp", "security": "none"}
        elif pr == "tuic":
            proto = "tuic"
            settings = {"server": {"certificate": cert, "private_key": key, "congestion_control": "bbr",
                                   "alpn": ["h3"], "udp_relay_mode": "native", "zero_rtt_handshake": False,
                                   "log_level": "warn", "sni": pub_host},
                        "clients": [{"uuid": uuid, "id": "", "password": pwd, "email": email, "subId": sub, "enable": True}]}
            stream = {}
        else:
            continue

        sniff = json.dumps({"enabled": True, "destOverride": ["http", "tls", "quic"], "metadataOnly": False, "routeOnly": False}, separators=(",", ":"))
        cur.execute("INSERT INTO inbounds (user_id, remark, enable, listen, port, protocol, settings, stream_settings, tag, sniffing) VALUES (1, ?, 1, ?, ?, ?, ?, ?, ?, ?)",
                    (remark, listen, port, proto, esc(json.dumps(settings, separators=(",", ":"))), esc(json.dumps(stream, separators=(",", ":"))), tag, esc(sniff)))
        if pr in DIRECT_FW:
            fw_lines.append("%d|%s" % (port, DIRECT_FW[pr]))
        count += 1

cur.execute("CREATE TABLE IF NOT EXISTS history_of_seeders (seeder_name TEXT)")
cur.execute("DELETE FROM history_of_seeders WHERE seeder_name='ClientsTable'")
con.commit()
con.close()

with open(nginx_loc, "w", encoding="utf-8") as f:
    f.write("\n".join(locations) + ("\n" if locations else ""))
with open(ufw_conf, "w", encoding="utf-8") as f:
    f.write("\n".join(fw_lines) + ("\n" if fw_lines else ""))
with open(state_path, "w", encoding="utf-8") as f:
    json.dump(state, f, ensure_ascii=False, indent=2)
os.chmod(state_path, 0o600)
os.chmod(nginx_loc, 0o644)
print("CASCADE_INBOUNDS_OK:%d" % count)
PY
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2
}

cascade_ufw_remove_exit() {
    local eid="$1" state_file="$CASCADE_DIR/state.json" p
    [[ -f "$state_file" ]] || return 0
    while read -r p; do
        [[ "$p" =~ ^[0-9]+$ ]] || continue
        ufw delete allow "${p}/tcp" >/dev/null 2>&1 || true
        ufw delete allow "${p}/udp" >/dev/null 2>&1 || true
    done < <(python3 - "$state_file" "$eid" <<'PY'
import json, sys
st = json.load(open(sys.argv[1], encoding="utf-8"))
eid = sys.argv[2]
for k, v in st.get("ports", {}).items():
    if k.startswith(eid + ":"):
        print(v)
PY
)
}

# API-токен master-панели (admin) для управления узлами через /panel/api/nodes/*.
cascade_master_api_token() {
    python3 - <<'PY'
import hashlib, secrets, sqlite3, subprocess, sys, time
name = "ludi-cascade-master"
tok = ""
try:
    out = subprocess.check_output(["/usr/local/x-ui/x-ui", "setting", "-getApiToken", "-tokenName=" + name, "-tokenScope=admin"], stderr=subprocess.DEVNULL, timeout=10).decode("utf-8", "replace")
    for line in out.splitlines():
        if line.lower().startswith("apitoken:"):
            tok = line.split(":", 1)[1].strip()
except Exception:
    pass
if not tok:
    tok = secrets.token_hex(24)
    h = hashlib.sha256(tok.encode()).hexdigest()
    con = sqlite3.connect("/etc/x-ui/x-ui.db")
    con.execute("CREATE TABLE IF NOT EXISTS api_tokens (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, token TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, created_at INTEGER NOT NULL DEFAULT 0, scope TEXT NOT NULL DEFAULT 'admin', expires_at INTEGER NOT NULL DEFAULT 0)")
    con.execute("DELETE FROM api_tokens WHERE name=?", (name,))
    con.execute("INSERT INTO api_tokens (name,token,enabled,created_at,scope,expires_at) VALUES (?,?,1,?,'admin',0)", (name, h, int(time.time())))
    con.commit()
    con.close()
print(tok)
PY
}

# API-токен admin на удалённом EU (по SSH).
cascade_remote_api_token() {
    local host="$1" port="$2" user="$3" name="$4" py b64
    py=$(cat <<'PYEOF'
import base64, hashlib, secrets, sqlite3, subprocess, sys, time
name = sys.argv[1]
tok = ""
try:
    out = subprocess.check_output(["/usr/local/x-ui/x-ui", "setting", "-getApiToken", "-tokenName=" + name, "-tokenScope=admin"], stderr=subprocess.DEVNULL, timeout=10).decode("utf-8", "replace")
    for line in out.splitlines():
        if line.lower().startswith("apitoken:"):
            tok = line.split(":", 1)[1].strip()
except Exception:
    pass
if not tok:
    tok = secrets.token_hex(24)
    h = hashlib.sha256(tok.encode()).hexdigest()
    con = sqlite3.connect("/etc/x-ui/x-ui.db")
    con.execute("CREATE TABLE IF NOT EXISTS api_tokens (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, token TEXT NOT NULL, enabled INTEGER NOT NULL DEFAULT 1, created_at INTEGER NOT NULL DEFAULT 0, scope TEXT NOT NULL DEFAULT 'admin', expires_at INTEGER NOT NULL DEFAULT 0)")
    con.execute("DELETE FROM api_tokens WHERE name=?", (name,))
    con.execute("INSERT INTO api_tokens (name,token,enabled,created_at,scope,expires_at) VALUES (?,?,1,?,'admin',0)", (name, h, int(time.time())))
    con.commit()
    con.close()
print(tok)
PYEOF
)
    b64=$(printf '%s' "$py" | base64 -w0)
    cascade_ssh "$host" "$port" "$user" "" \
        "python3 -c \"import base64;exec(base64.b64decode('${b64}').decode())\" ${name}" 2>/dev/null | tail -n1
}

# Скрыть все инбаунды, принадлежащие узлам, из клиентской подписки:
# клиенты должны видеть только RU-инбаунды каскада.
cascade_hide_node_inbounds() {
    python3 - "$XUI_DB" <<'PY'
import sqlite3, sys
con = sqlite3.connect(sys.argv[1])
cols = [r[1] for r in con.execute("PRAGMA table_info(inbounds)")]
if "exclude_from_sub" not in cols:
    con.execute("ALTER TABLE inbounds ADD COLUMN exclude_from_sub INTEGER NOT NULL DEFAULT 0")
con.execute("UPDATE inbounds SET exclude_from_sub=1 WHERE node_id IS NOT NULL")
con.commit()
con.close()
PY
    systemctl restart x-ui >/dev/null 2>&1 || true
    sleep 2
}

# Добавить EU в мастер-панель как узел. Выводит node_id.
cascade_node_add() {
    local host="$1" ssh_port="$2" user="$3" label="$4" country="$5" panel_port="$6"
    local master_token eu_token scheme wbp payload resp node_id
    master_token=$(cascade_master_api_token)
    [[ -n "$master_token" ]] || { err "Не удалось получить API-токен мастер-панели"; return 1; }
    eu_token=$(cascade_remote_api_token "$host" "$ssh_port" "$user" "ludi-cascade-eu") || true
    [[ -n "$eu_token" ]] || { err "Не удалось получить API-токен панели EU ${host}"; return 1; }
    scheme=$(cascade_ssh "$host" "$ssh_port" "$user" "" \
        "sqlite3 /etc/x-ui/x-ui.db \"SELECT value FROM settings WHERE key='webCertFile' LIMIT 1;\" 2>/dev/null | grep -q . && echo https || echo http" 2>/dev/null || echo http)
    wbp=$(cascade_ssh "$host" "$ssh_port" "$user" "" \
        "sqlite3 /etc/x-ui/x-ui.db \"SELECT value FROM settings WHERE key='webBasePath' LIMIT 1;\" 2>/dev/null | tr -d '[:space:]'" 2>/dev/null || true)
    [[ "$wbp" == /* ]] || wbp="/${wbp}/"
    [[ "$wbp" == */ ]] || wbp="${wbp}/"
    # Собираем JSON безопасно через python (без ручного экранирования кавычек)
    payload=$(NODE_NAME="${label}" NODE_SCHEME="$scheme" NODE_HOST="$host" NODE_PORT="$panel_port" \
        NODE_WBP="$wbp" NODE_TOKEN="$eu_token" python3 - <<'PY'
import json, os
print(json.dumps({
  "name": os.environ["NODE_NAME"], "scheme": os.environ["NODE_SCHEME"],
  "address": os.environ["NODE_HOST"], "port": int(os.environ["NODE_PORT"]),
  "basePath": os.environ["NODE_WBP"], "apiToken": os.environ["NODE_TOKEN"],
  "enable": True, "allowPrivateAddress": True
}))
PY
)
    local api_url wbp_clean="/${WBP}/"
    wbp_clean=$(echo "$wbp_clean" | sed 's#//*#/#g')
    api_url="http://127.0.0.1:${PANEL_PORT}${wbp_clean}api/nodes/add"
    resp=$(curl -fsS --max-time 15 -X POST -H "Authorization: Bearer ${master_token}" \
        -H "Content-Type: application/json" -d "$payload" "$api_url" 2>>"$LOG" || true)
    node_id=$(printf '%s' "$resp" | python3 -c 'import json,sys
try:
    d=json.load(sys.stdin); print(d.get("obj",{}).get("id", d.get("id","")) if isinstance(d,dict) else "")
except Exception: pass' 2>/dev/null || true)
    if [[ ! "$node_id" =~ ^[0-9]+$ ]]; then
        warn "Не удалось добавить EU ${host} как узел мастер-панели (ответ: ${resp:0:180})"
        return 1
    fi
    cascade_hide_node_inbounds
    info "EU ${host} добавлен в мастер-панель как узел #${node_id} (инбаунды узла скрыты из подписки)"
    echo "$node_id"
}

cascade_node_del() {
    local node_id="$1" master_token resp
    [[ "$node_id" =~ ^[0-9]+$ ]] || return 0
    master_token=$(cascade_master_api_token)
    [[ -n "$master_token" ]] || return 1
    local wbp_clean="/${WBP}/"
    wbp_clean=$(echo "$wbp_clean" | sed 's#//*#/#g')
    resp=$(curl -fsS --max-time 15 -X POST -H "Authorization: Bearer ${master_token}" \
        "http://127.0.0.1:${PANEL_PORT}${wbp_clean}api/nodes/del/${node_id}" 2>>"$LOG" || true)
    cascade_hide_node_inbounds
    info "Узел #${node_id} удалён из мастер-панели"
}

cascade_cli() {
    check_root
    cascade_load_entry || return 1
    local cmd="${1:-list}"
    case "$cmd" in
        list)
            echo -e "${C}RU-входы (entries):${NC}"
            cat "$CASCADE_ENTRIES_CONF"
            echo -e "${C}Каскадные выходы (exits):${NC}"
            [[ -s "$CASCADE_EXITS_CONF" ]] && cat "$CASCADE_EXITS_CONF" || echo "  (пока нет)"
            echo -e "${C}Отдельные серверы без 3x-ui (standalone):${NC}"
            [[ -s "$CASCADE_STANDALONE_CONF" ]] && cat "$CASCADE_STANDALONE_CONF" || echo "  (пока нет)"
            ;;
        add-entry)
            local eh eip eid
            eh=$(ask "Хост/имя нового RU-входа: " "")
            eip=$(ask "Публичный IP нового RU-входа: " "")
            [[ -z "$eh" || -z "$eip" ]] && { err "Нужны хост и IP"; return 1; }
            eid="ru$(echo "$eip" | tr -cd '0-9' | cut -c1-6)"
            if ! grep -qF "|${eip}|" "$CASCADE_ENTRIES_CONF"; then
                echo "${eid}|${eh}|${eip}|$(date +%Y-%m-%d)" >> "$CASCADE_ENTRIES_CONF"
                info "RU-вход ${eid} (${eip}) зарегистрирован в реестре"
            else
                info "Этот RU-вход уже есть в реестре"
            fi
            ;;
        add)
            local host ssh_port ssh_user pass combo pa extra_ip access cc flag label eid id
            local answers_file svc_info svc_port svc_uuid protocols panel_port node_ans node_id
            host=$(ask "IP или домен EU-сервера: " "")
            [[ -z "$host" ]] && { err "Хост не указан"; return 1; }
            ssh_port=$(ask "SSH порт [22]: " "22")
            ssh_user=$(ask "SSH пользователь [root]: " "root")
            printf 'Пароль %s@%s (для однократного копирования ключа): ' "$ssh_user" "$host" >&2
            read -rs pass || pass=""
            echo "" >&2
            combo=$(ask "Состав на EU [1-7, по умолчанию 4]: " "4")
            cascade_combo_has_xui "$combo" || info "Состав без 3x-ui не сможет быть каскадным выходом"
            echo -e "${C}Доступ к панели EU:${NC}"
            echo "  1) только с RU-сервера (минимальный отсвет)"
            echo "  2) с любого IP"
            echo "  3) с RU + одного дополнительного IP"
            pa=$(ask "Выбор [1-3, по умолчанию 1]: " "1")
            case "$pa" in
                2) access="any" ;;
                3) extra_ip=$(ask "Дополнительный IP: " ""); access="ip:${extra_ip}" ;;
                *) access="ru" ;;
            esac
            cascade_bootstrap_key "$host" "$ssh_port" "$ssh_user" "$pass" || { err "Не удалось скопировать SSH-ключ на ${host}"; return 1; }
            cascade_ssh "$host" "$ssh_port" "$ssh_user" "" "true" || { err "SSH недоступен: ${host}"; return 1; }
            cc=$(cascade_ssh "$host" "$ssh_port" "$ssh_user" "" \
                "curl -fsS --max-time 6 https://ipwho.is/\$(curl -fsS --max-time 6 https://api.ipify.org) 2>/dev/null | python3 -c 'import sys,json;print(json.load(sys.stdin).get(\"country_code\",\"\"))' 2>/dev/null || true" 2>/dev/null | tr -d '[:space:]' || true)
            [[ "$cc" =~ ^[A-Z]{2}$ ]] || cc="EU"
            flag=$(cascade_flag "$cc")
            id=$(cascade_next_id "$cc")
            label="${cc}-${id#${cc,,}}"
            answers_file=$(mktemp /tmp/ludi-eu-answers.XXXXXX)
            cascade_eu_answers "$combo" > "$answers_file"
            if ! cascade_combo_has_xui "$combo"; then
                info "EU ${host} (${flag} ${label}) будет отдельным сервером без каскада (в составе нет 3x-ui)"
                cascade_ensure_eu_install "$host" "$ssh_port" "$ssh_user" "$combo" "$answers_file" || { rm -f "$answers_file"; return 1; }
                echo "${id}|${cc}|${label}|${host}|${combo}|${LUDI_ENTRY_ID}" >> "$CASCADE_STANDALONE_CONF"
                rm -f "$answers_file"
                info "Отдельный сервер добавлен. Каскадные выходы не изменены."
                return 0
            fi
            cascade_ensure_eu_install "$host" "$ssh_port" "$ssh_user" "$combo" "$answers_file" || { rm -f "$answers_file"; return 1; }
            rm -f "$answers_file"
            cascade_ssh "$host" "$ssh_port" "$ssh_user" "" "test -f /etc/x-ui/x-ui.db" || { err "3x-ui не найден на ${host}"; return 1; }
            protocols=$(ask "Протоколы для этого выхода (all или список через запятую: reality,hy2,xhttp,vlessws,trojan,vmess,ss,tuic) [all]: " "all")
            node_ans=$(ask "Добавить EU в мастер-панель как узел (обновления/рестарт/статистика)? [y/N]: " "n")
            svc_info=$(cascade_eu_add_service_inbound "$host" "$ssh_port" "$ssh_user" "$(get_ip)" "ludi-cascade-${LUDI_ENTRY_ID}") || { err "Не удалось создать служебный inbound на ${host}"; return 1; }
            svc_port="${svc_info%%|*}"; svc_uuid="${svc_info##*|}"
            panel_port=$(cascade_ssh "$host" "$ssh_port" "$ssh_user" "" "sqlite3 /etc/x-ui/x-ui.db \"SELECT value FROM settings WHERE key='webPort' LIMIT 1;\" 2>/dev/null | tr -dc '0-9'" 2>/dev/null || true)
            cascade_eu_set_panel_access "$host" "$ssh_port" "$ssh_user" "$(get_ip)" "$access" "$panel_port"
            node_id="-"
            if [[ "${node_ans,,}" =~ ^(y|yes|д|да)$ ]]; then
                node_id=$(cascade_node_add "$host" "$ssh_port" "$ssh_user" "$label" "$cc" "$panel_port") || node_id="-"
            fi
            echo "${id}|${cc}|${label}|${host}|${ssh_user}|${ssh_port}|${svc_port}|vless|${svc_uuid}|$(cascade_combo_label "$combo")|${panel_port}|1|${LUDI_ENTRY_ID}|${protocols}|${access}|${node_id}" >> "$CASCADE_EXITS_CONF"
            info "Выход ${flag} ${label} (${host}) добавлен, служебный порт ${svc_port}"
            cascade_rebuild_master || return 1
            ;;
        remove)
            local eid="$1" line="" confirm
            [[ -z "$eid" ]] && { err "Укажите id выхода (см. ludi --cascade list)"; return 1; }
            line=$(grep -E "^${eid}\|" "$CASCADE_EXITS_CONF" 2>/dev/null | head -1 || true)
            [[ -z "$line" ]] && { err "Выход ${eid} не найден"; return 1; }
            confirm=$(ask "Удалить выход ${eid}? [y/N]: " "n")
            [[ "${confirm,,}" =~ ^(y|yes|д|да)$ ]] || { info "Отменено"; return 0; }
            local host ssh_port ssh_user svc_port entry_id node_id
            IFS='|' read -r _id _cc _label host ssh_user ssh_port svc_port _sp _sec _combo _pp _en entry_id _protos _access node_id <<< "$line"
            cascade_ufw_remove_exit "$eid"
            grep -vE "^${eid}\|" "$CASCADE_EXITS_CONF" > "${CASCADE_EXITS_CONF}.tmp" 2>/dev/null || true
            mv -f "${CASCADE_EXITS_CONF}.tmp" "$CASCADE_EXITS_CONF" 2>/dev/null || true
            confirm=$(ask "Удалить служебный inbound на EU ${host}? [Y/n]: " "y")
            if [[ "${confirm,,}" =~ ^(y|yes|д|да|)$ ]]; then
                cascade_eu_del_service_inbound "$host" "$ssh_port" "$ssh_user" "$svc_port" "ludi-cascade-${entry_id:-${LUDI_ENTRY_ID}}" "$(get_ip)" || true
            fi
            cascade_node_del "${node_id:--}" || true
            info "Выход ${eid} удалён"
            cascade_rebuild_master || return 1
            ;;
        sync)
            info "Синхронизация выходов по SSH..."
            cascade_rebuild_master
            ;;
        restrict)
            local line host ssh_port ssh_user panel_port access
            while IFS='|' read -r _id _cc _label host ssh_user ssh_port _svc _sp _sec _combo panel_port _en _entry _protos access; do
                [[ -z "$host" ]] && continue
                cascade_ssh "$host" "$ssh_port" "$ssh_user" "" "true" >/dev/null 2>&1 || { warn "SSH недоступен: ${host}"; continue; }
                cascade_eu_set_panel_access "$host" "$ssh_port" "$ssh_user" "$(get_ip)" "${access:-ru}" "$panel_port"
                info "Правила доступа (${access:-ru}) обновлены: ${host}"
            done < "$CASCADE_EXITS_CONF"
            ;;
        *)
            err "Неизвестная каскадная команда: ${cmd}"
            echo "Доступно: add, remove, sync, list, restrict, add-entry"
            return 1 ;;
    esac
}

# ── Telegram-бот 3x-ui (включение по желанию) ──────────────────────────────
# Настройки хранятся в /etc/x-ui/x-ui.db (tgBotEnable/tgBotToken/tgBotChatId);
# при старте x-ui сам поднимает бота, если tgBotEnable=true.
configure_tg_bot() {
    local ans="${1:-}" token="" admin_id="" bot_name=""
    if [[ "$ans" == "off" || "$ans" == "disable" ]]; then
        systemctl stop x-ui >/dev/null 2>&1 || true
        sqlite3 "$XUI_DB" "INSERT INTO settings (key,value) SELECT 'tgBotEnable','false' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='tgBotEnable'); UPDATE settings SET value='false' WHERE key='tgBotEnable';" >>"$LOG" 2>&1 || true
        systemctl start x-ui >/dev/null 2>&1 || true
        info "Telegram-бот 3x-ui отключён"
        return 0
    fi
    if [[ -z "$ans" ]]; then
        ans=$(ask "Включить Telegram-бот 3x-ui (уведомления/управление)? [y/N]: " "n")
    fi
    if [[ ! "${ans,,}" =~ ^(y|yes|д|да)$ ]]; then
        return 0
    fi
    printf 'Токен бота от @BotFather (ввод скрыт): ' >&2
    read -rs token || token=""
    echo "" >&2
    admin_id=$(ask "Админский Telegram ID (можно несколько через запятую): " "")
    if [[ ! "$token" =~ ^[0-9]+:[A-Za-z0-9_-]+$ ]]; then
        err "Некорректный токен бота (ожидается <id>:<secret>)"
        return 1
    fi
    if [[ ! "$admin_id" =~ ^[0-9]+(,[0-9]+)*$ ]]; then
        err "Некорректный Telegram ID (нужны цифры, несколько через запятую)"
        return 1
    fi
    bot_name=$(curl -fsS --max-time 8 "https://api.telegram.org/bot${token}/getMe" 2>/dev/null \
        | python3 -c 'import sys,json; print(json.load(sys.stdin).get("result",{}).get("username",""))' 2>/dev/null || true)
    [[ -n "$bot_name" ]] && info "Бот проверен: @${bot_name}" || warn "Не удалось проверить токен через Telegram API — сохраняю как есть"

    systemctl stop x-ui >/dev/null 2>&1 || true
    sleep 1
    local sql_token sql_chat
    sql_token=${token//\'/\'\'}
    sql_chat=${admin_id//\'/\'\'}
    sqlite3 "$XUI_DB" "CREATE TABLE IF NOT EXISTS settings (id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT NOT NULL, value TEXT);
        INSERT INTO settings (key,value) SELECT 'tgBotEnable','true' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='tgBotEnable');
        UPDATE settings SET value='true' WHERE key='tgBotEnable';
        INSERT INTO settings (key,value) SELECT 'tgBotToken','${sql_token}' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='tgBotToken');
        UPDATE settings SET value='${sql_token}' WHERE key='tgBotToken';
        INSERT INTO settings (key,value) SELECT 'tgBotChatId','${sql_chat}' WHERE NOT EXISTS(SELECT 1 FROM settings WHERE key='tgBotChatId');
        UPDATE settings SET value='${sql_chat}' WHERE key='tgBotChatId';" >>"$LOG" 2>&1 || { err "Не удалось записать настройки бота"; return 1; }
    systemctl start x-ui >/dev/null 2>&1 || true
    sleep 2
    info "Telegram-бот 3x-ui включён (админ ID: ${admin_id})"
    echo "  ${Y}Откройте чат с @${bot_name:-ваш_бот} и отправьте /start${NC}"
    return 0
}

# ── Main ───────────────────────────────────────────────────────────────────
main() {
    case "${1:-}" in
        --show|--summary|show|info|--info)
            show_saved_summary
            exit $?
            ;;
        --help|-h|help)
            show_help
            exit 0
            ;;
        --cascade|cascade)
            cascade_cli "${@:2}"
            exit $?
            ;;
        --tg-bot|tg-bot)
            check_root
            configure_tg_bot "${2:-}"
            exit $?
            ;;
        --uninstall|uninstall)
            : ;;
    esac
    if [[ "${1:-}" == "--uninstall" || "${1:-}" == "uninstall" ]]; then
        check_root
        uninstall_mtproto_meko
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
        rm -f /tmp/ludi_* "$LOG" >/dev/null 2>&1 || true
        rm -f "$LUDI_BIN" "$LUDI_SH" >/dev/null 2>&1 || true
        rm -rf "$LUDI_STATE_DIR" >/dev/null 2>&1 || true
        echo "Удаление завершено (LUDI: 3x-ui / olcRTC / MTProto MEKO / Telemt Panel)."
        exit 0
    fi
    show_start
    check_root
    info "IP сервера: $(get_ip)"
    real_ip=$(get_ip)
    choose_install_mode
    reserve_port_plan

    if [[ "$INSTALL_3XUI" -eq 1 && "$INSTALL_CASCADE" -ne 1 ]]; then
    # Роль панели: спрашиваем сразу, до установки (влияет на создание API-токена ниже)
    local role_in
    role_in=$(ask "Эта панель будет основной (master) или узлом (node) другой панели? [master]: " "master")
    role_in=$(echo "$role_in" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')
    case "$role_in" in
        node|nodes|n|1|узел|Узел) PANEL_ROLE="node" ;;
        *) PANEL_ROLE="master" ;;
    esac
    info "Роль панели: ${PANEL_ROLE}"
    else
        PANEL_ROLE="master"
        info "Роль панели не запрашивается (устанавливается только olcRTC)"
    fi

    install_base
    if [[ "$INSTALL_3XUI" -eq 1 ]]; then
        install_3xui || exit 1
        setup_panel
        configure_nginx
        setup_ssl
        if [[ "$INSTALL_CASCADE" -eq 1 ]]; then
            cascade_load_entry
            configure_routing_block_ads
            cascade_rebuild_master
        else
            configure_protocols
            configure_routing_block_ads
            configure_subscription
        fi
        install_fail2ban
        configure_panel_role
        configure_tg_bot "${LUDI_TG_BOT_ANSWER:-}"
    fi
    if [[ "$INSTALL_OLCRTC" -eq 1 && "$INSTALL_CASCADE" -ne 1 ]]; then
        install_olcrtc || exit 1
    fi
    save_installer() {
        # Save the script source to a stable path so `ludi --show/--uninstall` works.
        local src=""
        if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" && "${BASH_SOURCE[0]}" != "bash" ]]; then
            src="${BASH_SOURCE[0]}"
        elif [[ -f "$0" && "$0" == *.sh ]]; then
            src="$0"
        fi
        if [[ -n "$src" ]]; then
            cp -f "$src" "$LUDI_SH" 2>/dev/null || true
        else
            # When run via `bash -c "$(curl ...)"`, $0 is not a script file; download canonical script.
            curl -sSfL "$LUDI_REPO_URL" -o "$LUDI_SH" 2>/dev/null || true
        fi
        chmod +x "$LUDI_SH" 2>/dev/null || true
        cat > "$LUDI_BIN" <<'CMD'
#!/usr/bin/env bash
exec bash /usr/local/bin/ludi.sh "$@"
CMD
        chmod +x "$LUDI_BIN" 2>/dev/null || true
    }
    save_installer
    write_nginx_config
    if [[ "$INSTALL_MTPROTO" -eq 1 && "$INSTALL_CASCADE" -ne 1 ]]; then
        install_mtproto_meko || true
        install_telemt_panel || true
    fi
    # Весь итоговый вывод (3x-ui, olcRTC, MTProto, Telemt Panel) — одним блоком в конце
    # и сохраняется в /etc/ludi/final-summary.txt для `ludi --show`.
    write_state_env
    show_final_summary
    echo -e "${C}Нажмите Enter для выхода...${NC}"
    read -r || true
}
main "$@"

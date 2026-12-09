#!/bin/bash
clear

# ==========================================
# 0. Функция установки зависимостей
# ==========================================
install_deps() {
    local pm="$1"
    echo "[INFO] Проверка и установка пакетов через $pm..."
    
    if command -v wg &> /dev/null && command -v jq &> /dev/null && command -v curl &> /dev/null; then
        echo "[INFO] Все утилиты (wg, jq, curl) уже установлены. Пропускаем установку."
        return 0
    fi

    case "$pm" in
        "apt") sudo apt-get update -y && sudo apt-get install -y wireguard-tools jq curl ;;
        "pacman") sudo pacman -Sy --noconfirm wireguard-tools jq curl ;;
        "dnf") sudo dnf install -y wireguard-tools jq curl ;;
        "yum") sudo yum install -y wireguard-tools jq curl ;;
        "zypper") sudo zypper install -y wireguard-tools jq curl ;;
        "apk") sudo apk add wireguard-tools jq curl ;;
        *) echo "[ERROR] Неизвестный пакетный менеджер: $pm"; return 1 ;;
    esac
    
    if [ $? -ne 0 ]; then
        echo "[ERROR] Не удалось установить зависимости."
        return 1
    fi
    echo "[INFO] Установка завершена."
    return 0
}

# ==========================================
# 0.1. Загрузка сигнатур из файла
# ==========================================
declare -A SIGNATURES

load_signatures() {
    if [ -f "signatures.txt" ]; then
        while IFS='|' read -r name sig; do
            # Пропускаем пустые строки и комментарии
            [[ -z "$name" || "$name" == \#* ]] && continue
            SIGNATURES["$name"]="$sig"
        done < signatures.txt
    else
        echo "[ERROR] Файл signatures.txt не найден! Создайте его в папке со скриптом."
        exit 1
    fi
}

load_signatures

# ==========================================
# 1. Выбор пакетного менеджера
# ==========================================
echo "======================================"
echo "   WARP Config Generator"
echo "======================================"
DETECTED_PM=""
if command -v apt-get &>/dev/null; then DETECTED_PM="apt"
elif command -v pacman &>/dev/null; then DETECTED_PM="pacman"
elif command -v dnf &>/dev/null; then DETECTED_PM="dnf"
elif command -v yum &>/dev/null; then DETECTED_PM="yum"
elif command -v zypper &>/dev/null; then DETECTED_PM="zypper"
elif command -v apk &>/dev/null; then DETECTED_PM="apk"
fi

echo "Обнаружен пакетный менеджер: ${DETECTED_PM:-Неизвестен}"
echo "1) Использовать автоопределение (${DETECTED_PM:-нет})"
echo "2) Выбрать вручную"
echo "3) Пропустить установку"

PS3="Ваш выбор (1-3): "
select env_mode in "Автоопределение" "Выбрать вручную" "Пропустить установку"; do
    if [ -n "$env_mode" ]; then
        case $env_mode in
            "Автоопределение")
                if [ -z "$DETECTED_PM" ]; then echo "[ERROR] Автоопределение не удалось."; continue; fi
                PM="$DETECTED_PM"; break ;;
            "Выбрать вручную")
                echo ""
                echo "--- Выберите пакетный менеджер ---"
                echo "apt    - Debian, Ubuntu, Kali, Mint"
                echo "pacman - Arch Linux, Manjaro"
                echo "dnf    - Fedora, RHEL 8+, CentOS Stream"
                echo "yum    - RHEL 7, CentOS 7"
                echo "zypper - openSUSE, SUSE"
                echo "apk    - Alpine Linux"
                echo "----------------------------------"
                PS3="Выберите пакетный менеджер (1-6): "
                select manual_pm in "apt" "pacman" "dnf" "yum" "zypper" "apk"; do
                    if [ -n "$manual_pm" ]; then PM="$manual_pm"; break; else echo "Неверный выбор."; fi
                done
                break ;;
            "Пропустить установку") PM="none"; break ;;
        esac
    else
        echo "Неверный выбор. Введите число от 1 до 3."
    fi
done

if [ "$PM" != "none" ] && [ -n "$PM" ]; then 
    install_deps "$PM" || exit 1
else 
    echo "[INFO] Установка пропущена."
fi

# ==========================================
# 2. Выбор IP (Хоста) и Порта
# ==========================================
echo ""
echo "======================================"
echo "   Выбор Endpoint (сервера)"
echo "======================================"

PORTS=("500" "2408" "934" "4500" "1701" "7152" "7281" "891")

get_random_elem() {
    local arr=("$@")
    local rand_idx=$((RANDOM % ${#arr[@]}))
    echo "${arr[$rand_idx]}"
}

echo "1) По умолчанию (162.159.192.1:500) — максимальная совместимость"
echo "2) Случайный IP и Порт"
echo "3) Выбрать вручную"

PS3="Ваш выбор (1-3): "
select combo_mode in "По умолчанию" "Случайный IP и Порт" "Выбрать вручную"; do
    if [ -n "$combo_mode" ]; then
        case $combo_mode in
            "По умолчанию")
                HOST="162.159.192.1"; PORT="500"
                echo "[INFO] Выбран Endpoint по умолчанию: $HOST:$PORT"
                break ;;
            "Случайный IP и Порт")
                RECOMMENDED_HOSTS=("engage.cloudflareclient.com" "162.159.192.1" "162.159.192.3" "162.159.192.4" "162.159.192.7" "162.159.195.1" "162.159.193.1")
                HOST=$(get_random_elem "${RECOMMENDED_HOSTS[@]}")
                PORT=$(get_random_elem "${PORTS[@]}")
                echo "[INFO] Выбран случайный IP: $HOST, порт: $PORT"
                break ;;
            "Выбрать вручную")
                echo ""
                echo "--- Выберите IP ---"
                echo "1) engage.cloudflareclient.com"
                echo "2) 162.159.192.1"
                echo "3) 162.159.192.3"
                echo "4) 162.159.192.4"
                echo "5) 162.159.192.7"
                echo "6) 162.159.195.1"
                echo "7) 162.159.193.1"
                echo "8) 188.114.96.1 [WARN]"
                echo "9) 188.114.97.1 [WARN]"
                echo "10) 188.114.98.1 [WARN]"
                echo "11) 188.114.99.1 [WARN]"
                
                PS3="Выберите IP (1-11): "
                select selected_host in "engage.cloudflareclient.com" "162.159.192.1" "162.159.192.3" "162.159.192.4" "162.159.192.7" "162.159.195.1" "162.159.193.1" "188.114.96.1" "188.114.97.1" "188.114.98.1" "188.114.99.1"; do
                    if [ -n "$selected_host" ]; then
                        HOST="$selected_host"
                        if [[ "$HOST" == 188.114* ]]; then echo "[WARN] Альтернативный IP, может не работать."; fi
                        break
                    else echo "Неверный выбор."; fi
                done

                echo ""
                echo "--- Выберите порт ---"
                echo "Доступные порты: ${PORTS[*]}"
                PS3="Выберите порт (1-${#PORTS[@]}) или введите свой: "
                select selected_port in "${PORTS[@]}"; do
                    if [ -n "$selected_port" ]; then PORT="$selected_port"; break
                    else
                        read -p "Введите свой порт (1-65535): " custom_port
                        if [[ "$custom_port" =~ ^[0-9]+$ ]] && [ "$custom_port" -ge 1 ] && [ "$custom_port" -le 65535 ]; then
                            PORT="$custom_port"; break
                        else echo "[ERROR] Неверный формат."; fi
                    fi
                done
                echo "[INFO] Выбран IP: $HOST, порт: $PORT"
                break ;;
        esac
    else
        echo "Неверный выбор. Введите число от 1 до 3."
    fi
done

ENDPOINT="${HOST}:${PORT}"

# ==========================================
# 3. Выбор профиля обфускации (с сигнатурами из файла)
# ==========================================
echo ""
echo "======================================"
echo "   Выбор профиля обфускации"
echo "======================================"

echo "1) Оригинальный (агрессивный) — Jc=120, Jmin=23, Jmax=911, QUIC I1"
echo "2) Сбалансированный — Jc=15, Jmin=40, Jmax=200, WARPm1 I1"
echo "3) Мобильный (лёгкий) — Jc=5, Jmin=40, Jmax=100, SIP I1"
echo "4) Случайные значения — рандом (Jc, Jmin, Jmax) и случайная сигнатура"
echo "5) Настроить вручную (с выбором I1 из доступных)"

PS3="Ваш выбор (1-5): "
select profile in "Оригинальный" "Сбалансированный" "Мобильный" "Случайный" "Вручную"; do
    if [ -n "$profile" ]; then
        case $profile in
            "Оригинальный")
                JC=120; JMIN=23; JMAX=911
                I1_SIGNATURE="${SIGNATURES["QUIC"]}"
                if [ -z "$I1_SIGNATURE" ]; then echo "[ERROR] Сигнатура QUIC не найдена в signatures.txt"; exit 1; fi
                break ;;
            "Сбалансированный")
                JC=15; JMIN=40; JMAX=200
                I1_SIGNATURE="${SIGNATURES["WARPm1"]}"
                if [ -z "$I1_SIGNATURE" ]; then echo "[ERROR] Сигнатура WARPm1 не найдена в signatures.txt"; exit 1; fi
                break ;;
            "Мобильный")
                JC=5; JMIN=40; JMAX=100
                I1_SIGNATURE="${SIGNATURES["SIP"]}"
                if [ -z "$I1_SIGNATURE" ]; then echo "[ERROR] Сигнатура SIP не найдена в signatures.txt"; exit 1; fi
                break ;;
            "Случайный")
                JC=$((RANDOM % 9 + 4))
                JMIN=$((RANDOM % 21 + 20))
                JMAX=$((RANDOM % 101 + 100))
                
                # Случайный выбор сигнатуры из загруженных
                KEYS=("${!SIGNATURES[@]}")
                RAND_KEY=${KEYS[$RANDOM % ${#KEYS[@]}]}
                I1_SIGNATURE="${SIGNATURES[$RAND_KEY]}"
                
                echo "[INFO] Сгенерированы случайные параметры: Jc=$JC, Jmin=$JMIN, Jmax=$JMAX, I1=$RAND_KEY"
                break ;;
            "Вручную")
                read -p "Введите Jc (среднее 15): " input_jc; JC=${input_jc:-15}
                read -p "Введите Jmin (среднее 40): " JMIN=${input_jmin:-40}
                read -p "Введите Jmax (среднее 200): " JMAX=${input_jmax:-200}
                
                echo ""
                echo "Доступные сигнатуры I1:"
                # Выводим ключи ассоциативного массива
                for key in "${!SIGNATURES[@]}"; do
                    echo " - $key"
                done
                
                read -p "Введите имя сигнатуры (например, QUIC, WARPm1, WARPv2, SIP, DNS): " sig_name
                if [ -n "${SIGNATURES[$sig_name]}" ]; then
                    I1_SIGNATURE="${SIGNATURES[$sig_name]}"
                else
                    echo "[ERROR] Сигнатура '$sig_name' не найдена. Используем QUIC."
                    I1_SIGNATURE="${SIGNATURES["QUIC"]}"
                fi
                break ;;
        esac
    else
        echo "Неверный выбор. Введите число от 1 до 5."
    fi
done

# Фиксированные параметры
S1=0; S2=0; H1=1; H2=2; H3=3; H4=4; MTU=1280

# ==========================================
# 4. Генерация
# ==========================================
if ! command -v wg &> /dev/null || ! command -v jq &> /dev/null || ! command -v curl &> /dev/null; then
    echo "[ERROR] Отсутствуют утилиты (wg, jq, curl)."
    exit 1
fi

priv="${1:-$(wg genkey | tr -d '\n')}"
pub="${2:-$(printf "%s" "${priv}" | wg pubkey | tr -d '\n')}"
api="https://api.cloudflareclient.com/v0a2158"

ins() { curl -s -H 'User-Agent: okhttp/3.12.1' -H 'Content-Type: application/json' -X "$1" "${api}/$2" "${@:3}"; }
sec() { ins "$1" "$2" -H "Authorization: Bearer $3" "${@:4}"; }

echo "[INFO] Регистрация в Cloudflare WARP..."
response=$(ins POST "reg" -d "{\"install_id\":\"\",\"tos\":\"$(date -u +%FT%TZ)\",\"key\":\"${pub}\",\"fcm_token\":\"\",\"type\":\"ios\",\"locale\":\"en_US\"}")

clear
id=$(echo "$response" | jq -r '.result.id')
token=$(echo "$response" | jq -r '.result.token')

if [ "$id" = "null" ] || [ -z "$id" ] || [ "$token" = "null" ] || [ -z "$token" ]; then
  echo "[ERROR] Registration failed:"
  echo "$response" | jq .
  exit 1
fi

response=$(sec PATCH "reg/${id}" "$token" -d '{"warp_enabled":true}')
peer_pub=$(echo "$response" | jq -r '.result.config.peers[0].public_key')
client_ipv4=$(echo "$response" | jq -r '.result.config.interface.addresses.v4')
client_ipv6=$(echo "$response" | jq -r '.result.config.interface.addresses.v6')

conf=$(cat <<-EOM
[Interface]
PrivateKey = ${priv}
Address = ${client_ipv4}, ${client_ipv6}
DNS = 1.1.1.1, 1.0.0.1, 2606:4700:4700::1111, 2606:4700:4700::1001
MTU = ${MTU}
S1 = ${S1}
S2 = ${S2}
Jc = ${JC}
Jmin = ${JMIN}
Jmax = ${JMAX}
H1 = ${H1}
H2 = ${H2}
H3 = ${H3}
H4 = ${H4}
I1 = ${I1_SIGNATURE}

[Peer]
PublicKey = ${peer_pub}
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = ${ENDPOINT}
EOM
)

I1_VAL=$(echo "${conf}" | grep '^I1 = ' | sed 's/I1 = //')

AWG_JSON=$(jq -n \
    --arg pr "$priv" --arg i1 "$I1_VAL" --arg v4 "$client_ipv4" --arg v6 "$client_ipv6" \
    --arg pp "$peer_pub" --arg cf "$conf" --arg jc "$JC" --arg jmin "$JMIN" --arg jmax "$JMAX" \
    --arg s1 "$S1" --arg s2 "$S2" --arg h1 "$H1" --arg h2 "$H2" --arg h3 "$H3" --arg h4 "$H4" \
    --arg mtu "$MTU" --arg ep "$ENDPOINT" --arg port "$PORT" \
    '{H1: $h1, H2: $h2, H3: $h3, H4: $h4, I1: $i1, Jc: $jc, Jmax: $jmax, Jmin: $jmin, S1: $s1, S2: $s2, allowed_ips: ["0.0.0.0/0", "::/0"], client_ip: ($v4 + ", " + $v6), client_priv_key: $pr, config: ($cf | gsub("\n"; "\r\n")), hostName: $ep, mtu: ($mtu | tonumber), port: ($port | tonumber), server_pub_key: $pp}')

AMNEZIA_JSON=$(jq -n \
    --arg last "$AWG_JSON" \
    --arg name "Cloudflare WARP" \
    --arg host "$HOST" \
    --arg port "$PORT" \
    '{containers: [{container: "amnezia-awg", awg: {isThirdPartyConfig: true, last_config: $last, port: $port, transport_proto: "udp"}}], defaultContainer: "amnezia-awg", description: $name, hostName: $host}')

VPN_KEY="vpn://$(echo -n "$AMNEZIA_JSON" | base64 -w 0)"

echo -e "\n########## СТРОКА ДЛЯ AMNEZIAVPN ##########"
echo "$VPN_KEY"
echo "########### КОНЕЦ СТРОКИ ДЛЯ AMNEZIAVPN ###########"

echo -e "\n\n\n########## НАЧАЛО КОНФИГА ##########"
echo "${conf}"
echo "########### КОНЕЦ КОНФИГА ###########"

echo "${conf}" > warp.conf
echo -e "\n[INFO] Конфиг сохранён в файл warp.conf"
echo "[INFO] Использован Endpoint: ${ENDPOINT}"
echo "[INFO] Параметры: Jc=${JC}, Jmin=${JMIN}, Jmax=${JMAX}, I1=${I1_SIGNATURE:0:10}..."

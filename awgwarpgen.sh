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
        "apt")
            sudo apt-get update -y || { echo "[ERROR] Не удалось обновить списки apt."; return 1; }
            sudo apt-get install -y wireguard-tools jq curl || { echo "[ERROR] Не удалось установить пакеты через apt."; return 1; }
            ;;
        "pacman")
            sudo pacman -Sy --noconfirm wireguard-tools jq curl || { echo "[ERROR] Не удалось установить через pacman."; return 1; }
            ;;
        "dnf")
            sudo dnf install -y wireguard-tools jq curl || { echo "[ERROR] Не удалось установить через dnf."; return 1; }
            ;;
        "yum")
            sudo yum install -y wireguard-tools jq curl || { echo "[ERROR] Не удалось установить через yum."; return 1; }
            ;;
        "zypper")
            sudo zypper install -y wireguard-tools jq curl || { echo "[ERROR] Не удалось установить через zypper."; return 1; }
            ;;
        "apk")
            sudo apk add wireguard-tools jq curl || { echo "[ERROR] Не удалось установить через apk."; return 1; }
            ;;
        *)
            echo "[ERROR] Неизвестный пакетный менеджер: $pm"
            return 1
            ;;
    esac
    
    echo "[INFO] Установка завершена."
    return 0
}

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
echo "   Выбор IP (сервера) и Порта"
echo "======================================"

# РЕКОМЕНДУЕМЫЕ IP (используются для случайного выбора)
RECOMMENDED_HOSTS=(
    "engage.cloudflareclient.com"
    "162.159.192.1"
    "162.159.192.3"
    "162.159.192.4"
    "162.159.192.7"
    "162.159.195.1"
    "162.159.193.1"
)

# АЛЬТЕРНАТИВНЫЕ IP (для ручного выбора, могут не работать)
ALTERNATIVE_HOSTS=(
    "188.114.96.1"
    "188.114.97.1"
    "188.114.98.1"
    "188.114.99.1"
)

# Список рекомендуемых портов
PORTS=(
    "934"
    "2408"
    "500"
    "7152"
    "1018"
    "891"
    "7281"
)

# Функция для выбора случайного элемента
get_random_elem() {
    local arr=("$@")
    local rand_idx=$((RANDOM % ${#arr[@]}))
    echo "${arr[$rand_idx]}"
}

echo "1) Случайный IP и Порт (только рекомендуемые IP, без 188.114)"
echo "2) Выбрать IP вручную и случайный порт"
echo "3) Случайный IP и выбрать порт вручную"
echo "4) Выбрать и IP, и Порт вручную"

PS3="Ваш выбор (1-4): "
select combo_mode in "Случайный IP и Порт" "Выбрать IP вручную" "Выбрать Порт вручную" "Выбрать оба вручную"; do
    if [ -n "$combo_mode" ]; then
        case $combo_mode in
            "Случайный IP и Порт")
                HOST=$(get_random_elem "${RECOMMENDED_HOSTS[@]}")
                PORT=$(get_random_elem "${PORTS[@]}")
                echo "[INFO] Выбран случайный рекомендуемый IP: $HOST, порт: $PORT"
                break ;;
            "Выбрать IP вручную")
                echo ""
                echo "--- Доступные IP ---"
                echo "Рекомендуемые (1-${#RECOMMENDED_HOSTS[@]}):"
                for i in "${!RECOMMENDED_HOSTS[@]}"; do
                    echo "  $((i+1))) ${RECOMMENDED_HOSTS[$i]}"
                done
                echo "Альтернативные (могут не работать) ($(( ${#RECOMMENDED_HOSTS[@]} + 1 ))-$(( ${#RECOMMENDED_HOSTS[@]} + ${#ALTERNATIVE_HOSTS[@]} ))):"
                for i in "${!ALTERNATIVE_HOSTS[@]}"; do
                    echo "  $(( ${#RECOMMENDED_HOSTS[@]} + i + 1 ))) ${ALTERNATIVE_HOSTS[$i]} [WARN]"
                done

                PS3="Выберите IP (1-$(( ${#RECOMMENDED_HOSTS[@]} + ${#ALTERNATIVE_HOSTS[@]} ))): "
                ALL_HOSTS=("${RECOMMENDED_HOSTS[@]}" "${ALTERNATIVE_HOSTS[@]}")
                select selected_host in "${ALL_HOSTS[@]}"; do
                    if [ -n "$selected_host" ]; then 
                        HOST="$selected_host"
                        if [[ " ${ALTERNATIVE_HOSTS[*]} " =~ " ${HOST} " ]]; then
                            echo "[WARN] Выбран альтернативный IP ($HOST). Он может не работать в вашей сети."
                        fi
                        break
                    else 
                        echo "Неверный выбор." 
                    fi
                done
                PORT=$(get_random_elem "${PORTS[@]}")
                echo "[INFO] Выбран IP: $HOST, случайный порт: $PORT"
                break ;;
            "Выбрать Порт вручную")
                HOST=$(get_random_elem "${RECOMMENDED_HOSTS[@]}")
                echo ""
                echo "--- Доступные порты ---"
                PS3="Выберите порт (1-${#PORTS[@]}): "
                select selected_port in "${PORTS[@]}"; do
                    if [ -n "$selected_port" ]; then PORT="$selected_port"; break; else echo "Неверный выбор."; fi
                done
                echo "[INFO] Выбран случайный IP: $HOST, порт: $PORT"
                break ;;
            "Выбрать оба вручную")
                echo ""
                echo "--- Доступные IP ---"
                echo "Рекомендуемые (1-${#RECOMMENDED_HOSTS[@]}):"
                for i in "${!RECOMMENDED_HOSTS[@]}"; do
                    echo "  $((i+1))) ${RECOMMENDED_HOSTS[$i]}"
                done
                echo "Альтернативные (могут не работать) ($(( ${#RECOMMENDED_HOSTS[@]} + 1 ))-$(( ${#RECOMMENDED_HOSTS[@]} + ${#ALTERNATIVE_HOSTS[@]} ))):"
                for i in "${!ALTERNATIVE_HOSTS[@]}"; do
                    echo "  $(( ${#RECOMMENDED_HOSTS[@]} + i + 1 ))) ${ALTERNATIVE_HOSTS[$i]} [WARN]"
                done

                PS3="Выберите IP (1-$(( ${#RECOMMENDED_HOSTS[@]} + ${#ALTERNATIVE_HOSTS[@]} ))): "
                ALL_HOSTS=("${RECOMMENDED_HOSTS[@]}" "${ALTERNATIVE_HOSTS[@]}")
                select selected_host in "${ALL_HOSTS[@]}"; do
                    if [ -n "$selected_host" ]; then 
                        HOST="$selected_host"
                        if [[ " ${ALTERNATIVE_HOSTS[*]} " =~ " ${HOST} " ]]; then
                            echo "[WARN] Выбран альтернативный IP ($HOST). Он может не работать в вашей сети."
                        fi
                        break
                    else 
                        echo "Неверный выбор." 
                    fi
                done

                echo ""
                echo "--- Доступные порты ---"
                echo "Рекомендации: 934, 2408, 500, 7152, 1018, 891, 7281"
                PS3="Выберите порт (1-${#PORTS[@]}) или введите свой: "
                select selected_port in "${PORTS[@]}"; do
                    if [ -n "$selected_port" ]; then 
                        PORT="$selected_port"
                        break
                    else
                        read -p "Введите свой порт (1-65535): " custom_port
                        if [[ "$custom_port" =~ ^[0-9]+$ ]] && [ "$custom_port" -ge 1 ] && [ "$custom_port" -le 65535 ]; then
                            PORT="$custom_port"
                            echo "[WARN] Вы используете кастомный порт $PORT. Убедитесь, что он открыт."
                            break
                        else
                            echo "[ERROR] Неверный формат. Введите число от 1 до 65535."
                        fi
                    fi
                done
                echo "[INFO] Выбран IP: $HOST, порт: $PORT"
                break ;;
        esac
    else
        echo "Неверный выбор. Введите число от 1 до 4."
    fi
done

ENDPOINT="${HOST}:${PORT}"

# ==========================================
# 3. Пояснения параметров
# ==========================================
echo ""
echo "======================================"
echo "   Пояснения по параметрам"
echo "======================================"
echo "Jc    - Количество 'мусорных' пакетов (среднее 15)."
echo "Jmin  - Мин. размер 'мусора' (40 байт)."
echo "Jmax  - Макс. размер 'мусора' (200 байт)."
echo "S1/S2 - Префиксы для пакетов рукопожатия."
echo "H1-H4 - Динамические заголовки (маскировка WireGuard)."
echo "MTU   - Максимальный размер пакета (1280)."
echo "I1    - Первый маскировочный пакет (QUIC/DNS/DTLS/Рандом)."
echo "======================================"
echo ""

# ==========================================
# 4. Настройка параметров
# ==========================================
PS3="Использовать параметры по умолчанию или настроить вручную? (1-2): "
select mode in "По умолчанию (рекомендуется)" "Настроить вручную"; do
    if [ -n "$mode" ]; then
        case $mode in
            "По умолчанию (рекомендуется)")
                JC=15; JMIN=40; JMAX=200; S1=0; S2=0; H1=1; H2=2; H3=3; H4=4; MTU=1280
                I1_SIGNATURE="<b 0xc2000000011419fa4bb3599f336777de79f81ca9a8d80d91eeec000044c635cef024a885dcb66d1420a91a8c427e87d6cf8e08b563932f449412cddf77d3e2594ea1c7a183c238a89e9adb7ffa57c133e55c59bec101634db90afb83f75b19fe703179e26a31902324c73f82d9354e1ed8da39af610afcb27e6590a44341a0828e5a3d2f0e0f7b0945d7bf3402feea0ee6332e19bdf48ffc387a97227aa97b205a485d282cd66d1c384bafd63dc42f822c4df2109db5b5646c458236ddcc01ae1c493482128bc0830c9e1233f0027a0d262f92b49d9d8abd9a9e0341f6e1214761043c021d7aa8c464b9d865f5fbe234e49626e00712031703a3e23ef82975f014ee1e1dc428521dc23ce7c6c13663b19906240b3efe403cf30559d798871557e4e60e86c29ea4504ed4d9bb8b549d0e8acd6c334c39bb8fb42ede68fb2aadf00cfc8bcc12df03602bbd4fe701d64a39f7ced112951a83b1dbbe6cd696dd3f15985c1b9fef72fa8d0319708b633cc4681910843ce753fac596ed9945d8b839aeff8d3bf0449197bd0bb22ab8efd5d63eb4a95db8d3ffc796ed5bcf2f4a136a8a36c7a0c65270d511aebac733e61d414050088a1c3d868fb52bc7e57d3d9fd132d78b740a6ecdc6c24936e92c28672dbe00928d89b891865f885aeb4c4996d50c2bbbb7a99ab5de02ac89b3308e57bcecf13f2da0333d1420e18b66b4c23d625d836b538fc0c221d6bd7f566a31fa292b85be96041d8e0bfe655d5dc1afed23eb8f2b3446561bbee7644325cc98d31cea38b865bdcc507e48c6ebdc7553be7bd6ab963d5a14615c4b81da7081c127c791224853e2d19bafdc0d9f3f3a6de898d14abb0e2bc849917e0a599ed4a541268ad0e60ea4d147dc33d17fa82f22aa505ccb53803a31d10a7ca2fea0b290a52ee92c7bf4aab7cea4e3c07b1989364eed87a3c6ba65188cd349d37ce4eefde9ec43bab4b4dc79e03469c2ad6b902e28e0bbbbf696781ad4edf424ffb35ce0236d373629008f142d04b5e08a124237e03e3149f4cdde92d7fae581a1ac332e26b2c9c1a6bdec5b3a9c7a2a870f7a0c25fc6ce245e029b686e346c6d862ad8df6d9b62474fbc31dbb914711f78074d4441f4e6e9edca3c52315a5c0653856e23f681558d669f4a4e6915bcf42b56ce36cb7dd3983b0b1d6fdf0f8efddb68e7ca0ae9dd4570fe6978fbb524109f6ec957ca61f1767ef74eb803b0f16abd0087cf2d01bc1db1c01d97ac81b3196c934586963fe7cf2d310e0739621e8bd00dc23fded18576d8c8f285d7bb5f43b547af3c76235de8b6f757f817683b2151600b11721219212bf27558edd439e73fce951f61d582320e5f4d6c315c71129b719277fc144bbe8ded25ab6d29b6e189c9bd9b16538faf60cc2aab3c3bb81fc2213657f2dd0ceb9b3b871e1423d8d3e8cc008721ef03b28e0ee7bb66b8f2a2ac01ef88df1f21ed49bf1ce435df31ac34485936172567488812429c269b49ee9e3d99652b51a7a614b7c460bf0d2d64d8349ded7345bedab1ea0a766a8470b1242f38d09f7855a32db39516c2bd4bcc538c52fa3a90c8714d4b006a15d9c7a7d04919a1cab48da7cce0d5de1f9e5f8936cffe469132991c6eb84c5191d1bcf69f70c58d9a7b66846440a9f0eef25ee6ab62715b50ca7bef0bc3013d4b62e1639b5028bdf757454356e9326a4c76dabfb497d451a3a1d2dbd46ec283d255799f72dfe878ae25892e25a2542d3ca9018394d8ca35b53ccd94947a8>"
                break ;;
            "Настроить вручную")
                read -p "Введите Jc (среднее 15): " input_jc; JC=${input_jc:-15}
                read -p "Введите Jmin (среднее 40): " input_jmin; JMIN=${input_jmin:-40}
                read -p "Введите Jmax (среднее 200): " input_jmax; JMAX=${input_jmax:-200}
                read -p "Введите S1 (по умолчанию 0): " input_s1; S1=${input_s1:-0}
                read -p "Введите S2 (по умолчанию 0): " input_s2; S2=${input_s2:-0}
                read -p "Введите H1 (по умолчанию 1): " input_h1; H1=${input_h1:-1}
                read -p "Введите H2 (по умолчанию 2): " input_h2; H2=${input_h2:-2}
                read -p "Введите H3 (по умолчанию 3): " input_h3; H3=${input_h3:-3}
                read -p "Введите H4 (по умолчанию 4): " input_h4; H4=${input_h4:-4}
                read -p "Введите MTU (по умолчанию 1280): " input_mtu; MTU=${input_mtu:-1280}

                echo ""
                echo "Выберите сигнатуру I1:"
                PS3="Тип сигнатуры (1-4): "
                select sig_type in "QUIC (по умолчанию)" "DNS (форма ответа)" "DTLS (1.2 ClientHello)" "Случайные байты (<r 128>)"; do
                    if [ -n "$sig_type" ]; then
                        case $sig_type in
                            "QUIC (по умолчанию)")
                                I1_SIGNATURE="<b 0xc2000000011419fa4bb3599f336777de79f81ca9a8d80d91eeec000044c635cef024a885dcb66d1420a91a8c427e87d6cf8e08b563932f449412cddf77d3e2594ea1c7a183c238a89e9adb7ffa57c133e55c59bec101634db90afb83f75b19fe703179e26a31902324c73f82d9354e1ed8da39af610afcb27e6590a44341a0828e5a3d2f0e0f7b0945d7bf3402feea0ee6332e19bdf48ffc387a97227aa97b205a485d282cd66d1c384bafd63dc42f822c4df2109db5b5646c458236ddcc01ae1c493482128bc0830c9e1233f0027a0d262f92b49d9d8abd9a9e0341f6e1214761043c021d7aa8c464b9d865f5fbe234e49626e00712031703a3e23ef82975f014ee1e1dc428521dc23ce7c6c13663b19906240b3efe403cf30559d798871557e4e60e86c29ea4504ed4d9bb8b549d0e8acd6c334c39bb8fb42ede68fb2aadf00cfc8bcc12df03602bbd4fe701d64a39f7ced112951a83b1dbbe6cd696dd3f15985c1b9fef72fa8d0319708b633cc4681910843ce753fac596ed9945d8b839aeff8d3bf0449197bd0bb22ab8efd5d63eb4a95db8d3ffc796ed5bcf2f4a136a8a36c7a0c65270d511aebac733e61d414050088a1c3d868fb52bc7e57d3d9fd132d78b740a6ecdc6c24936e92c28672dbe00928d89b891865f885aeb4c4996d50c2bbbb7a99ab5de02ac89b3308e57bcecf13f2da0333d1420e18b66b4c23d625d836b538fc0c221d6bd7f566a31fa292b85be96041d8e0bfe655d5dc1afed23eb8f2b3446561bbee7644325cc98d31cea38b865bdcc507e48c6ebdc7553be7bd6ab963d5a14615c4b81da7081c127c791224853e2d19bafdc0d9f3f3a6de898d14abb0e2bc849917e0a599ed4a541268ad0e60ea4d147dc33d17fa82f22aa505ccb53803a31d10a7ca2fea0b290a52ee92c7bf4aab7cea4e3c07b1989364eed87a3c6ba65188cd349d37ce4eefde9ec43bab4b4dc79e03469c2ad6b902e28e0bbbbf696781ad4edf424ffb35ce0236d373629008f142d04b5e08a124237e03e3149f4cdde92d7fae581a1ac332e26b2c9c1a6bdec5b3a9c7a2a870f7a0c25fc6ce245e029b686e346c6d862ad8df6d9b62474fbc31dbb914711f78074d4441f4e6e9edca3c52315a5c0653856e23f681558d669f4a4e6915bcf42b56ce36cb7dd3983b0b1d6fdf0f8efddb68e7ca0ae9dd4570fe6978fbb524109f6ec957ca61f1767ef74eb803b0f16abd0087cf2d01bc1db1c01d97ac81b3196c934586963fe7cf2d310e0739621e8bd00dc23fded18576d8c8f285d7bb5f43b547af3c76235de8b6f757f817683b2151600b11721219212bf27558edd439e73fce951f61d582320e5f4d6c315c71129b719277fc144bbe8ded25ab6d29b6e189c9bd9b16538faf60cc2aab3c3bb81fc2213657f2dd0ceb9b3b871e1423d8d3e8cc008721ef03b28e0ee7bb66b8f2a2ac01ef88df1f21ed49bf1ce435df31ac34485936172567488812429c269b49ee9e3d99652b51a7a614b7c460bf0d2d64d8349ded7345bedab1ea0a766a8470b1242f38d09f7855a32db39516c2bd4bcc538c52fa3a90c8714d4b006a15d9c7a7d04919a1cab48da7cce0d5de1f9e5f8936cffe469132991c6eb84c5191d1bcf69f70c58d9a7b66846440a9f0eef25ee6ab62715b50ca7bef0bc3013d4b62e1639b5028bdf757454356e9326a4c76dabfb497d451a3a1d2dbd46ec283d255799f72dfe878ae25892e25a2542d3ca9018394d8ca35b53ccd94947a8>"
                                break ;;
                            "DNS (форма ответа)")
                                I1_SIGNATURE="<r 2><b 0x858000010002000000001c><rc 28><b 0x0463646e730669636c6f756403636f6d0000010001c00c000100010000003c00043c263e6bc00c000100010000003c000475bb065f>"
                                break ;;
                            "DTLS (1.2 ClientHello)")
                                I1_SIGNATURE="<b 0x16fefd000000000000000000><b 0x01000000000000000000000000000000>"
                                break ;;
                            "Случайные байты (<r 128>)")
                                I1_SIGNATURE="<r 128>"
                                break ;;
                        esac
                    else
                        echo "Неверный выбор. Введите число от 1 до 4."
                    fi
                done
                break ;;
        esac
    else
        echo "Неверный выбор. Введите 1 или 2."
    fi
done

# ==========================================
# 5. Основная логика генерации
# ==========================================
if ! command -v wg &> /dev/null || ! command -v jq &> /dev/null || ! command -v curl &> /dev/null; then
    echo "[ERROR] Отсутствуют утилиты (wg, jq, curl)."
    exit 1
fi

priv="${1:-$(wg genkey | tr -d '\n')}"
pub="${2:-$(printf "%s" "${priv}" | wg pubkey | tr -d '\n')}"
api="https://api.cloudflareclient.com/v0i1909051800"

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

# --- Формирование внутреннего JSON (AWG) ---
AWG_JSON=$(jq -n \
    --arg pr "$priv" --arg i1 "$I1_VAL" --arg v4 "$client_ipv4" --arg v6 "$client_ipv6" \
    --arg pp "$peer_pub" --arg cf "$conf" --arg jc "$JC" --arg jmin "$JMIN" --arg jmax "$JMAX" \
    --arg s1 "$S1" --arg s2 "$S2" --arg h1 "$H1" --arg h2 "$H2" --arg h3 "$H3" --arg h4 "$H4" \
    --arg mtu "$MTU" --arg ep "$ENDPOINT" --arg port "$PORT" \
    '{H1: $h1, H2: $h2, H3: $h3, H4: $h4, I1: $i1, Jc: $jc, Jmax: $jmax, Jmin: $jmin, S1: $s1, S2: $s2, allowed_ips: ["0.0.0.0/0", "::/0"], client_ip: ($v4 + ", " + $v6), client_priv_key: $pr, config: ($cf | gsub("\n"; "\r\n")), hostName: $ep, mtu: ($mtu | tonumber), port: ($port | tonumber), server_pub_key: $pp}')

# --- Формирование внешнего JSON (Amnezia) ---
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

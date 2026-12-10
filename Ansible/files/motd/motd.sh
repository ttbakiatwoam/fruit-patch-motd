#!/bin/bash
# Fruit Patch - Unified ARM64/AMD64 MOTD

# Demo mode uses fictional data for documentation and screenshots.
demo=false

if [[ "${1:-}" == "--demo" ]]; then
    demo=true
    machine="${2:-fuji}"

    if [[ ! "$machine" =~ ^[a-zA-Z0-9-]+$ ]]; then
        echo "Invalid demo hostname" >&2
        exit 1
    fi

    me="demo"
else
    machine=$(hostname -s)
    me=$(id -un)
fi
artwork_dir="$(dirname "${BASH_SOURCE[0]}")/artwork"

reset=$'\033[0m'
green=$'\033[32m'
cyan=$'\033[36m'
yellow=$'\033[33m'

# Select an artwork and color profile independently of the hostname.
theme="$machine"

if ! $demo; then
    theme="${FRUIT_PATCH_THEME:-$machine}"
fi

if [[ ! "$theme" =~ ^[a-zA-Z0-9-]+$ ]]; then
    theme="$machine"
fi

case "$theme" in
    apple|fuji|gala)
        border=$'\033[31m'
        fruit=$'\033[31m'
        group="Apples" ;;
    tomato|roma|brandywine)
        border=$'\033[35m'
        fruit=$'\033[31m'
        group="Tomatoes" ;;
    orange|navel|tangerine)
        border=$'\033[33m'
        fruit=$'\033[38;5;208m'
        group="Oranges" ;;
    drupe|peach|plum)
        border=$'\033[34m'
        group="Drupes"
        case "$machine" in
            drupe) fruit=$'\033[38;5;179m' ;;
            peach) fruit=$'\033[38;5;216m' ;;
            plum)  fruit=$'\033[38;5;135m' ;;
        esac ;;
    pomegranate)
        border=$'\033[38;5;161m'
        fruit=$border
        group="AI Infrastructure" ;;
    diogenes)
        border=$'\033[38;5;178m'
        fruit=$border
        group="AI Infrastructure" ;;
    *)
        border=$'\033[36m'
        fruit=$border
        group="Infrastructure" ;;
esac

case "$machine" in
    apple|tomato|orange|drupe)
        role="Control Plane" ;;
    diogenes|pomegranate)
        role="AI Compute" ;;
    *)
        role="Worker" ;;
esac

# Optional overrides for custom infrastructure profiles.
ai_profile=false

if [[ "$group" == "AI Infrastructure" ]]; then
    ai_profile=true
fi

if ! $demo; then
    group="${FRUIT_PATCH_GROUP:-$group}"
    role="${FRUIT_PATCH_ROLE:-$role}"
    ai_profile="${FRUIT_PATCH_AI:-$ai_profile}"
fi

horizontal() {
    local line
    printf -v line '%78s' ''
    printf '%s%s%s%s%s\n' \
        "$border" "$1" "${line// /━}" "$2" "$reset"
}

blank() {
    printf '%s┃%s%78s%s┃%s\n' \
        "$border" "$reset" '' "$border" "$reset"
}

center() {
    local value="${1:0:78}"
    local color="${2:-$reset}"
    local left=$(( (78 - ${#value}) / 2 ))
    local right=$((78 - left - ${#value}))

    printf '%s┃%s%*s%s%s%s%*s%s┃%s\n' \
        "$border" "$reset" "$left" '' \
        "$color" "$value" "$reset" \
        "$right" '' "$border" "$reset"
}

statline() {
    local label="$1"
    local value="${2:0:60}"

    printf '%s┃%s  %s%-15s%s %-60s%s┃%s\n' \
        "$border" "$reset" "$yellow" "$label" \
        "$reset" "$value" "$border" "$reset"
}

temperature() {
    local zone type value

    for zone in /sys/class/thermal/thermal_zone*; do
        [[ -r "$zone/temp" && -r "$zone/type" ]] || continue
        read -r type < "$zone/type"

        case "$type" in
            cpu*|soc*|x86_pkg_temp)
                read -r value < "$zone/temp"
                awk -v t="$value" \
                    'BEGIN {printf "%.1f C", t/1000}'
                return ;;
        esac
    done

    if command -v vcgencmd >/dev/null; then
        vcgencmd measure_temp 2>/dev/null |
            sed "s/temp=//;s/'C/ C/"
    elif command -v sensors >/dev/null; then
        sensors 2>/dev/null |
            awk '/Package id 0:|Tctl:/ {print $4; exit}'
    else
        printf 'Unavailable'
    fi
}

if $demo; then
    ip_address="192.0.2.10"
else
ip_address=$(ip -4 route get 1.1.1.1 2>/dev/null |
    awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' |
    head -1)

memory=$(free -m | awk '
    NR==2 {
        printf "Total: %sMB, Used: %sMB, Available: %sMB",
        $2,$3,$7
    }')

storage=$(df -h "$HOME" | awk '
    NR==2 {
        printf "Total: %s, Used: %s, Free: %s (%s used)",
        $2,$3,$4,$5
    }')

last_login=$(last -w "$me" --time-format iso 2>/dev/null |
    awk 'NF && $1 != "wtmp" {n++; if(n==2) {print; exit}}')

os_name=$(awk -F= '/^PRETTY_NAME=/ {
    gsub(/"/,"",$2); print $2
}' /etc/os-release)

fi

# Header
# Compact side-by-side header
horizontal '┏' '┓'

art=()
title=()

if [[ -r "$artwork_dir/$theme.txt" ]]; then
    mapfile -t art < "$artwork_dir/$theme.txt"
fi

if command -v figlet >/dev/null; then
    mapfile -t title < <(
        figlet -f small -w 54 "${machine^^}"
    )
else
    title=("${machine^^}")
fi

title+=("")
title+=("FRUIT PATCH / ${group^^}")
title+=("${role^^}")

rows=${#art[@]}
(( ${#title[@]} > rows )) && rows=${#title[@]}

for ((i=0; i<rows; i++)); do
    art_color="$fruit"

    case "$theme" in
        diogenes|drupe|pomegranate) ;;
        *)
            (( i < 2 )) && art_color="$green"
            ;;
    esac

    printf '%s┃%s  %s%-20.20s%s  %s%-54.54s%s%s┃%s\n' \
        "$border" "$reset" \
        "$art_color" "${art[i]:-}" "$reset" \
        "$border" "${title[i]:-}" "$reset" \
        "$border" "$reset"
done

center "Welcome back, $me to $machine" "$cyan"
center "$(date '+%A, %d %B %Y, %T')" "$cyan"

# System statistics
# Compact two-column statistics

pair() {
    local label1="$1" value1="$2"
    local label2="$3" value2="$4"
    local color1="${5:-$reset}"
    local color2="${6:-$reset}"

    printf '%s┃%s %s%-12.12s%s %s%-24.24s%s  %s%-10.10s%s %s%-27.27s%s┃%s\n' \
        "$border" "$reset" \
        "$yellow" "$label1" "$reset" \
        "$color1" "$value1" "$reset" \
        "$yellow" "$label2" "$reset" \
        "$color2" "$value2" "$border" "$reset"
}

red=$'\033[91m'

if $demo; then
    updates="12"
    security="3"
    upgrade="26.04.1 LTS"
    esm="Disabled"
    reboot="REQUIRED"
    reboot_color="$red"
    uptime_short="24d 8h 15m"
    memory_short="1842/7802 MB (23%)"
    disk_short="12G/116G (10%)"
    login_date="2026-12-10 08:30"
    login_ip="192.0.2.20"
    arch="ARM64"
    k3s_version="v1.36.3+k3s1"
    cpu_temp="35.2 C"

    case "$machine" in
        drupe|peach|plum|diogenes|pomegranate)
            arch="AMD64" ;;
    esac

    if [[ "$ai_profile" == "true" ]]; then
        memory_short="16384/65536 MB (25%)"
        k3s_version="Not installed"
    fi
else
# Cached Ubuntu update information
update_cache=/var/lib/update-notifier/updates-available
release_cache=/var/lib/ubuntu-release-upgrader/release-upgrade-available

updates="Unknown"
security="Unknown"
upgrade="Unknown"
esm="Unknown"

if [[ -r "$update_cache" ]]; then
    updates=$(awk '/updates? can be applied/ {
        print $1; exit
    }' "$update_cache")

    security=$(awk '/standard security updates?/ {
        print $1; exit
    }' "$update_cache")

    if grep -qi 'ESM.*not enabled\|Expanded Security Maintenance.*not enabled' "$update_cache"; then
        esm="Disabled"
    elif grep -qi 'Expanded Security Maintenance.*is enabled' "$update_cache"; then
        esm="Enabled"
    fi
fi

if [[ -r "$release_cache" ]]; then
    upgrade=$(sed -n "s/.*New release '\([^']*\)'.*/\1/p" \
        "$release_cache" | head -1)
fi

# Reboot status
reboot="Not required"
reboot_color="$green"

if [[ -f /var/run/reboot-required ]]; then
    reboot="REQUIRED"
    reboot_color="$red"
fi

# Compact uptime
uptime_short=$(awk '{
    s=int($1)
    printf "%dd %dh %dm", s/86400, (s%86400)/3600, (s%3600)/60
}' /proc/uptime)

# Compact memory and storage
memory_short=$(free -m | awk 'NR==2 {
    printf "%s/%s MB (%d%%)", $3,$2,100*$3/$2
}')

disk_short=$(df -h "$HOME" | awk 'NR==2 {
    printf "%s/%s (%s)", $3,$2,$5
}')

# Previous login
login_date="Unknown"
login_ip="Unknown"

read -r login_ip login_timestamp < <(
    last -w "$me" --time-format iso 2>/dev/null |
    awk '$1==u && $4 ~ /T/ {
        n++; if(n==2) {print $3,$4; exit}
    }' u="$me"
)

if [[ -n "$login_timestamp" ]]; then
    login_date=$(date -d "$login_timestamp" \
        '+%Y-%m-%d %H:%M' 2>/dev/null)
fi

# Compact architecture
case "$(uname -m)" in
    aarch64) arch="ARM64" ;;
    x86_64)  arch="AMD64" ;;
    *)       arch="$(uname -m)" ;;
esac

# Kubernetes version
k3s_version="Not installed"

if command -v k3s >/dev/null; then
    k3s_version=$(k3s --version 2>/dev/null |
        awk 'NR==1 {print $3}')
fi

    cpu_temp=$(temperature)
fi

# System information
blank

pair "IP Address:" "${ip_address:-Unknown}" \
     "Arch:" "$arch"

pair "Last Login:" "${login_date:-Unknown}" \
     "From:" "${login_ip:-Unknown}"

pair "Uptime:" "$uptime_short" \
     "CPU Temp:" "$cpu_temp"

pair "Memory:" "$memory_short" \
     "Disk:" "$disk_short"

pair "Updates:" "${updates:-Unknown}" \
     "Security:" "${security:-Unknown}" \
     "$yellow" "$yellow"

pair "OS Upgrade:" "${upgrade:-None cached}" \
     "ESM Apps:" "$esm"

pair "Kubernetes:" "$k3s_version" \
     "Reboot:" "$reboot" \
     "$reset" "$reboot_color"

# AI infrastructure statistics
if $demo; then
    if [[ "$ai_profile" == "true" ]]; then
        pair "GPU:" "NVIDIA RTX 4090" "GPU Temp:" "52 C"
        pair "GPU Load:" "34%" "VRAM:" "8/24 GB"
        pair "AI Service:" "llama-server" "Status:" "Active" "$reset" "$green"
    fi
else
# AI infrastructure statistics
if [[ "$ai_profile" == "true" ]]; then
    if command -v nvidia-smi >/dev/null; then
        gpu_name=$(nvidia-smi --query-gpu=name \
            --format=csv,noheader 2>/dev/null | head -1)

        gpu_temp=$(nvidia-smi --query-gpu=temperature.gpu \
            --format=csv,noheader 2>/dev/null | head -1)

        gpu_load=$(nvidia-smi --query-gpu=utilization.gpu \
            --format=csv,noheader 2>/dev/null | head -1)

        vram=$(nvidia-smi --query-gpu=memory.used,memory.total \
            --format=csv,noheader 2>/dev/null | head -1)

        pair "GPU:" "${gpu_name:-Unknown}" \
             "GPU Temp:" "${gpu_temp:-Unknown} C"

        pair "GPU Load:" "${gpu_load:-Unknown}" \
             "VRAM:" "${vram:-Unknown}"
    fi

    for service in llama-server ollama hermes-gateway; do
        if systemctl is-active --quiet "$service" 2>/dev/null ||
           systemctl --user is-active --quiet "$service" 2>/dev/null; then
            pair "AI Service:" "$service" \
                 "Status:" "Active" "$reset" "$green"
        fi
    done
fi

fi

horizontal '┗' '┛'
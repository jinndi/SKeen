#!/bin/sh
# shellcheck disable=SC3043
#
# https://github.com/jinndi/SKeen
#
# Copyright (c) 2026 Jinndi <alncores@gmail.ru>
#
# Released under the MIT License, see the accompanying file LICENSE
# or https://opensource.org/licenses/MIT

# exit on error or unset variable
# set -e -u

PATH="/opt/sbin:/opt/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

ACTION="${1:-}"
CALLER="${2:-}"
TRACE_MODE=""

[ -z "$CALLER" ] && CALLER="cli"
[ -z "$ACTION" ] && CALLER="menu"

readonly DEPENDENCIES="lua luasocket skeen-api iptables ip-full ipset conntrack curl tar jsonfilter logger flock"

readonly ENTWARE_DIR="/opt"
readonly WORK_DIR="${ENTWARE_DIR}/etc/skeen"
readonly TMP_DIR="${ENTWARE_DIR}/tmp"
readonly RUN_DIR="/tmp/.skeen"
readonly NETFILTER_DIR="${ENTWARE_DIR}/etc/ndm/netfilter.d"
readonly MODULES_OS_DIR="/lib/modules"
readonly MODULES_ENTWARE_DIR="${ENTWARE_DIR}/lib/modules"
readonly CURL_RESOLVE_FIX="--resolve release-assets.githubusercontent.com:443:185.199.108.133"
readonly REPO_REFS_BASE_URL="https://raw.githubusercontent.com/jinndi/SKeen/refs/heads"

readonly SKEEN_NAME="SKeen"
readonly SKEEN_VERSION="6.1.2"
readonly SKEEN_PROC="skeen"
readonly SKEEN_SCRIPT="${ENTWARE_DIR}/bin/${SKEEN_PROC}"
readonly SKEEN_RUN_SCRIPT="${RUN_DIR}/${SKEEN_PROC}.sh"
readonly SKEEN_API_URL="https://github.com/jinndi/SKeen/releases/latest"
readonly SKEEN_CONFIG="${WORK_DIR}/${SKEEN_PROC}.json"
readonly SKEEN_RUN_CONFIG="${RUN_DIR}/${SKEEN_PROC}.json"
readonly SKEEN_AUTOSTART_SCRIPT="${ENTWARE_DIR}/etc/init.d/S99SKeen"
readonly SKEEN_SCRIPT_URL="--SKEEN_API_URL_DOWNLOAD_SKEEN--"
readonly SKEEN_CONFIG_DOC_URL="--CONFIGURATION_DOCUMENTATION_URL--"

readonly SERVICE_API_PROC="skeen-api"
readonly SERVICE_API_SCRIPT="${ENTWARE_DIR}/bin/${SERVICE_API_PROC}"

readonly SINGBOX_NAME="Sing-box"
readonly SINGBOX_PID_FILE="/tmp/run/skeen.pid"
readonly SINGBOX_RUN_VERSION="${RUN_DIR}/version"
readonly SINGBOX_BIN_PATH="${ENTWARE_DIR}/bin/skeen-box"
readonly SINGBOX_CONFIG_PATH="${WORK_DIR}/config.json"
readonly SINGBOX_CONFIG_DIR_PATH="${WORK_DIR}/config"
readonly SINGBOX_CONFIG_MERGED_PATH="${WORK_DIR}/.config_merged.json"
readonly SINGBOX_CONFIG_EXT_PATH="${WORK_DIR}/config_ext.json"
readonly SINGBOX_CONFIG_EXT_DIR_PATH="${WORK_DIR}/config_ext"
readonly SINGBOX_CONFIG_EXT_MERGED_PATH="${WORK_DIR}/.config_merged_ext.json"
readonly SINGBOX_REPO="SagerNet/sing-box"
readonly FORK_SKB_REPO="jinndi/skeen-box"
readonly FORK_LX_REPO="Leadaxe/sing-box-lx"
readonly FORK_PDK_REPO="podkop-net/podkop-engine"
readonly FORK_TCH_REPO="Dushnilin/tachyon-core"

readonly FIREWALL_RUNTIME_CONFIG="${RUN_DIR}/runtime.conf"
readonly FIREWALL_HOOK_FILE="${NETFILTER_DIR}/${SKEEN_PROC}_firewall.sh"
readonly WAIT_ROUTE_FILE="/tmp/${SKEEN_PROC}_wait_route"
readonly NET_EXCLUDE_SET="skeen_exclude_net"
readonly PORT_EXCLUDE_SET="skeen_exclude_port"
readonly FAKEIP_DEFAULT_RANGE4="198.18.0.0/15"
readonly FAKEIP_DEFAULT_RANGE6="2001:2::/64"
readonly FAKEIP_INTERCEPT_SET="skeen_fakeip_net"
readonly FAKEIP_INTERCEPT_FILE="${WORK_DIR}/pure_cidr.list"
readonly FAKEIP_CLIENTS_MAC_SET="skeen_fakeip_mac"
readonly CHAIN_PREROUTING="skeen"
readonly CHAIN_OUTPUT="skeen_mask"
readonly CHAIN_PREROUTING_OUTPUT="skeen_out"
readonly CHAIN_DIRECT="skeen_direct"
readonly CHAIN_DIVERT="skeen_divert"
readonly CHAIN_TUN="skeen_tun"
readonly CHAIN_DNS_REDIRECT="skeen_dns"
readonly CHAIN_KEENDNS="skeen_keendns"
readonly TABLE_MARK="0x12"
readonly TABLE_RULE_ID="12"
readonly TABLE_RULE_PRIORITY="1"
readonly KILLSWITCH_TABLE_ID="13"
readonly KILLSWITCH_DIRECT_MARK="0x20000000"
readonly KILLSWITCH_DIRECT_PRIORITY="2"
readonly KILLSWITCH_RULE_PRIORITY="3"
readonly DNS_PORT=53

# IETF/IANA IPv4 Special-Purpose Address Registry
# https://www.iana.org/assignments/iana-ipv4-special-registry/
readonly RESERVED_IPV4="
0.0.0.0/8          # 'This host on this network' (RFC 1122)
10.0.0.0/8         # Private-Use (RFC 1918)
100.64.0.0/10      # Shared Address Space (RFC 6598)
127.0.0.0/8        # Loopback (RFC 1122)
169.254.0.0/16     # Link Local (RFC 3927)
172.16.0.0/12      # Private-Use (RFC 1918)
192.0.0.0/24       # IETF Protocol Assignments (RFC 6890)
192.0.2.0/24       # Documentation (TEST-NET-1) (RFC 5737)
192.31.196.0/24    # AS112-v4 (RFC7535)
192.52.193.0/24    # AMT (RFC7450)
192.88.99.0/24     # 6to4 Relay Anycast (RFC 3068, deprecated)
192.168.0.0/16     # Private-Use (RFC 1918)
198.18.0.0/15      # Benchmarking (RFC 2544)
198.51.100.0/24    # Documentation (TEST-NET-2) (RFC 5737)
203.0.113.0/24     # Documentation (TEST-NET-3) (RFC 5737)
224.0.0.0/4        # Multicast (RFC 5771)
240.0.0.0/4        # Reserved for Future Use (RFC 1112)
255.255.255.255/32 # Direct Delegation AS112 Service (RFC7534)
"

# IETF/IANA IPv6 Special-Purpose Address Registry
# https://www.iana.org/assignments/iana-ipv6-special-registry/
readonly RESERVED_IPV6="
::/128             # Unspecified Address (RFC 4291)
::1/128            # Loopback Address (RFC 4291)
::/96              # Zero-prefix / IPv4-compatible (RFC 4291, best practice)
::ffff:0:0/96      # IPv4-mapped Address (RFC 4291)
64:ff9b::/96       # IPv4-IPv6 Translation (RFC 6052) – (for NAT64)
64:ff9b:1::/48     # IPv4-IPv6 Translation (RFC 8215)
100::/64           # Discard-Only Address Block (RFC 6666)
100:0:0:1::/64     # Dummy IPv6 Prefix (RFC 9780)
2001::/23          # IETF Protocol Assignments (RFC 2928)
2001::/32          # TEREDO (RFC 4380) – (tunnel)
2001:2::/48        # Benchmarking (RFC 5180)
2001:20::/28       # ORCHIDv2 (RFC 7343)
2001:db8::/32      # Documentation (RFC 3849)
2002::/16          # 6to4 (RFC 3056, deprecated)
3fff::/20          # Documentation (RFC 9637)
fc00::/7           # Unique Local Addresses (RFC 4193)
fe80::/10          # Link-Local Unicast (RFC 4291)
ff00::/8           # Multicast (RFC 4291)
"

# Keep persistent state under Entware. Match STATE_DIR in skeen-api.lua.
readonly STATE_DIR="${ENTWARE_DIR}/var/lib/skeen"
readonly DASH_UPDATE_DIR="${STATE_DIR}/updates"
readonly BACKUP_DIR="${STATE_DIR}/backups"
readonly BACKUP_LIMIT=5

readonly DELIMETER="------------------------------------------------"

is_tty() {
  [ "${FORCE_COLOR:-0}" = "1" ] || [ -t 1 ] || [ -t 2 ]; ret=$?
  is_tty() { return "$ret"; }
  return "$ret"
}

color() {
  local code="${1:-}" text="${2:-}"
  if is_tty; then printf '\033[%sm%s\033[0m\n' "$code" "$text"; else printf '%s\n' "$text"; fi
}

cyan()      { color 36 "$1"; }
cyan_bold() { color '1;38;5;30' "$1"; }
red()       { color 31 "$1"; }
green()     { color 32 "$1"; }
yellow()    { color 33 "$1"; }

echomsg()  { cyan "[INFO] $1"; }
echook()   { green "[OK] $1"; }
echowarn() { yellow "[WARN] $1"; }
echoerr()  { red "[ERROR] $1"; }
exiterr()  { red "[FATAL] $1"; exit 1; }

trace_cmd() {
  local fn="${1:-}" t0 t1 cs rc=0
  [ -n "$fn" ] || return 0

  if [ -z "${TRACE_MODE:-}" ]; then
    TRACE_MODE=0
    if [ "$(jsonfilter -i "$(get_skeen_config_path)" -e '@.firewall.trace' 2>/dev/null)" = "1" ]; then
      TRACE_MODE=1
    fi
  fi

  [ "$TRACE_MODE" = "1" ] || { "$@" ; return $?; }

  read -r t0 _ </proc/uptime 2>/dev/null || t0=""
  "$@" || rc=$?
  read -r t1 _ </proc/uptime 2>/dev/null || t1=""

  case "$t0:$t1" in
    *.[0-9][0-9]:*.[0-9][0-9])
      cs=$(( (${t1%.*} - ${t0%.*}) * 100 + 1${t1#*.} - 1${t0#*.} ))
      printf '[TRACE] %s: %d ms (rc=%d)\n' "$fn" "$((cs * 10))" "$rc" >&2
      ;;
  esac
  return "$rc"
}

check_tty() { is_tty || { echoerr "--COMMAND_SUPPORTS_ONLY_TTY--"; exit 1; }; }

log_message() { logger -p "$1" -t "$SKEEN_NAME" "$2"; }
logger_notice()  { log_message notice "$1"; }
logger_warning() { log_message warning "$1"; }
logger_error()   { log_message error "$1"; }

log_firewall_update() {
  local type="${1:-unknown}" table="${2:-unknown}"
  local msg="--LOGGER_P_NOTICE_T_SKEEN_NAME_UPDATING_RULES--"
  [ "${3:-1}" != "0" ] || msg="--FIREWALL_RULES_VERIFIED--"
  [ "${firewall_attempt:-}" != "2" ] || msg="$msg (attempt=2)"
  [ "$CALLER" = "netfilter" ] && logger_notice "$msg" || true
}

log_firewall_error() {
  local msg="--FAILED_TO_APPLY_FIREWALL_RULES--"
  [ -z "${1:-}" ] || msg="[$1] $msg"
  if [ "$CALLER" = "netfilter" ] && [ "${firewall_attempt:-}" = "1" ]; then
    logger_warning "$msg"; return 0
  fi
  echoerr "$msg"; [ "$CALLER" = "netfilter" ] && logger_error "$msg"
}

if is_tty; then
  cleanup() { { stty sane </dev/tty; } 2>/dev/null || true; }
  trap cleanup EXIT; trap 'exit 143' TERM
  trap 'printf "\n"; exit 130' INT
fi

import_runtime_config() {
  # shellcheck disable=SC1090
  [ -f "$FIREWALL_RUNTIME_CONFIG" ] && . "$FIREWALL_RUNTIME_CONFIG"
}

create_run_dir() { if [ ! -d "$RUN_DIR" ]; then mkdir -p "$RUN_DIR" && chmod 700 "$RUN_DIR"; fi }

create_skeen_config() {
  if [ "$1" = "force" ]; then
    rm -f "$SKEEN_CONFIG" "$SKEEN_RUN_CONFIG"
  elif [ -f "$SKEEN_CONFIG" ]; then
    echomsg "--CONFIGURATION_FILE_SKEEN_NAME_ALREADY_EX--"
    return
  fi

  echomsg "--CREATING_CONFIGURATION_FILE_SKEEN_NAME--"

  mkdir -p "$(dirname "$SKEEN_CONFIG")"

  cat <<EOF >"$SKEEN_CONFIG"
// $SKEEN_CONFIG_DOC_URL
{
  "auto_start": {
    "enabled": 1
  },
  "policy": {
    "enabled": 0,
    "segment": "br0"
  },
  "network": {
    "ipv6": 1,
    "tuning": 0
  },
  "singbox": {
    "config": {
      "use_dir": 0,
      "url": "",
      "split": 1
    },
    "api": {
      "url": "http://127.0.0.1:9999",
      "secret": ""
    },
    "external": {
      "enabled": ${EXTERNAL_ENABLED:-0},
      "path": "",
      "config": {
        "use_dir": 0,
        "url": "",
        "split": 1
      },
      "api": {
        "url": "",
        "secret": ""
      }
    }
  },
  "firewall": {
    "intercept": {
      "dns": 1,
      "fakeip": {
        "enabled": 0,
        "use_clients": 1,
        "clients": []
      }
    },
    "exclude": {
      "port": ["137:139", 445, 500, 1900, 4500],
      "ipv4_cidr": ["77.88.8.8", "77.88.8.1"],
      "ipv6_cidr": []
    },
    "redirect_dns": {
      "enabled": 0,
      "to_port": "",
      "use_policy": 1
    },
    "proxy": {
      "router": 1,
      "ipv6": 0
    },
    "killswitch": {
      "enabled": 1,
      "disable_on_stop": 0
    },
    "trace": 0
  },
  "services": {
    "api": {
      "auto_start": 1,
      "port": 3000,
      "secret": "",
      "cors_origin": ["*"],
      "dashboard": 1
    },
    "proxy": {
      "enabled": 0,
      "port": "",
      "user": "",
      "pass": ""
    }
  },
  "update": {
    "singbox": {
      "enabled": 1,
      "beta": ${BETA_ENABLED:-0},
      "channel": "${FORK_CHANNEL:-official}"
    },
    "skeen": {
      "enabled": 1,
      "api": 1
    }
  }
}
EOF

  cp -fp "$SKEEN_CONFIG" "$SKEEN_RUN_CONFIG" >/dev/null 2>&1

  [ ! -f "$SKEEN_AUTOSTART_SCRIPT" ] && create_autostart_script >/dev/null 2>&1

  echook "--CONFIGURATION_FILE_SKEEN_NAME_CREATED_SU--"
}

get_skeen_config_path() {
  if [ "${update_disk_config:-0}" != 1 ] && [ -f "${SKEEN_RUN_CONFIG:-}" ]; then
    echo "$SKEEN_RUN_CONFIG"
  elif [ -f "${SKEEN_CONFIG:-}" ]; then
    echo "$SKEEN_CONFIG"
  fi
}

json_get_array() {
  local path="${1:-}" mode="${2:-}" cfg out

  cfg="$(get_skeen_config_path)"
  [ -n "$cfg" ] && [ -f "$cfg" ] || return 0
  command -v jsonfilter >/dev/null 2>&1 || return 0

  if [ "$mode" = "raw" ]; then out="$(jsonfilter -i "$cfg" -e "$path" 2>/dev/null)"; else
    out="$(jsonfilter -i "$cfg" -e "${path}[*]" 2>/dev/null)"
    [ -z "$out" ] && out="$(jsonfilter -i "$cfg" -e "$path" 2>/dev/null)"
  fi

  case "$out" in '[ ]'|'[]'|'') return 0 ;; *) printf '%s\n' "$out" ;; esac
}

files_differ() { [ "$(sha256sum "$1" | cut -d ' ' -f 1)" != "$(sha256sum "$2" | cut -d ' ' -f 1)" ]; }

check_and_create_or_sync_skeen_config() {
  [ ! -f "$SKEEN_CONFIG" ] && create_skeen_config

  if [ ! -f "$SKEEN_RUN_CONFIG" ] || files_differ "$SKEEN_CONFIG" "$SKEEN_RUN_CONFIG"; then
    if create_run_dir && cp -fp "$SKEEN_CONFIG" "$SKEEN_RUN_CONFIG"; then
      chmod 700 "$SKEEN_RUN_CONFIG"
    else
      rm -f "$SKEEN_RUN_CONFIG"; exiterr "--FAILED_TO_SYNCHRONIZE_SKEEN_CONFIG_TO_ME--"
    fi
  fi
}

check_and_kill_old_singbox_proc() {
  local sing_pid sing_path kill_old=0

  if [ -f "$SINGBOX_PID_FILE" ]; then
    read -r sing_pid < "$SINGBOX_PID_FILE"
    if [ -n "$sing_pid" ] && [ -d "/proc/$sing_pid" ]; then
      sing_path="$(readlink -f "/proc/$sing_pid/exe" 2>/dev/null)"
    fi
  fi

  case "$sing_path" in "" | "$SINGBOX_BIN") ;; *) kill_old=1 ;; esac

  if [ "$kill_old" = "0" ] && [ -n "$sing_pid" ] && [ -d "/proc/$sing_pid" ]; then
    [ ! -f "$SINGBOX_BIN" ] && kill_old=1
  fi

  if [ "$kill_old" = "1" ] && kill -0 "$sing_pid" 2>/dev/null; then
    echomsg "--TERMINATING_SINGBOX_NAME_PID_SING_PID--"
    kill -9 "$sing_pid"; clean_firewall; rm -f "$SINGBOX_PID_FILE"
  fi

  if [ -f "$SINGBOX_BIN" ] && [ ! -x "$SINGBOX_BIN" ]; then
    chmod +x "$SINGBOX_BIN" 2>/dev/null || true
  fi
}

load_skeen_config_values() {
  local config_path var json_path default filter_args=""

  config_path="$(get_skeen_config_path)"

  while [ "$#" -ge 3 ]; do
    var="${1:-}"; json_path="${2:-}";
    # shellcheck disable=SC2034
    default="${3:-}"; shift 3; eval ": \${$var:=\$default}"
    filter_args="$filter_args -e '$var=$json_path'"
  done

  if [ -n "$config_path" ] && command -v jsonfilter >/dev/null 2>&1 && [ -n "$filter_args" ]; then
    eval "$(eval "jsonfilter -i \"\$config_path\" $filter_args")"
  fi
}

get_auto_start_config() {
  load_skeen_config_values AUTO_START_ENABLED '@.auto_start.enabled' 1
}

get_singbox_config() {
  local mode="${1:-}"

  load_skeen_config_values \
    sing_config_use_dir '@.singbox.config.use_dir' 0 \
    sing_config_url '@.singbox.config.url' '' \
    sing_config_split '@.singbox.config.split' 1 \
    sing_api_url '@.singbox.api.url' 'http://127.0.0.1:9999' \
    sing_api_secret '@.singbox.api.secret' '' \
    SINGBOX_EXTERNAL_ENABLED '@.singbox.external.enabled' 0 \
    sing_external_path '@.singbox.external.path' '/opt/bin/sing-box' \
    sing_external_config_use_dir '@.singbox.external.config.use_dir' '' \
    sing_external_config_url '@.singbox.external.config.url' '' \
    sing_external_config_split '@.singbox.external.config.split' '' \
    sing_external_api_url '@.singbox.external.api.url' '' \
    sing_external_api_secret '@.singbox.external.api.secret' ''

  : "${sing_external_config_use_dir:=$sing_config_use_dir}"
  : "${sing_external_config_url:=$sing_config_url}"
  : "${sing_external_config_split:=$sing_config_split}"
  : "${sing_external_api_url:=$sing_api_url}"
  : "${sing_external_api_secret:=$sing_api_secret}"

  _init_box_target() {
    local use_dir="${1:-0}" dir_path="${2:-}" file_path="${3:-}" src
    if [ "$use_dir" = "1" ]; then
      mkdir -p "$dir_path"
      if [ -z "$(ls -A "$dir_path")" ]; then
        if [ -f "$file_path" ] && [ "$SINGBOX_CONFIG_SPLIT" = "1" ]; then
          split_singbox_config "$file_path" "$dir_path" || echo '{}' > "$dir_path/config.json"
        else
          echo '{}' > "$dir_path/config.json"
        fi
      fi

      if [ "$SINGBOX_EXTERNAL_ENABLED" = "1" ]; then
        SINGBOX_CONFIG="$SINGBOX_CONFIG_EXT_MERGED_PATH"
      else
        SINGBOX_CONFIG="$SINGBOX_CONFIG_MERGED_PATH"
      fi
      SINGBOX_CONFIG_DIR="$dir_path"
    else
      if [ ! -f "$file_path" ]; then
        if [ -d "$dir_path" ] && [ -n "$(ls -A "$dir_path")" ]; then
          "$SINGBOX_BIN" merge "$file_path" -C "$dir_path" >/dev/null 2>&1 || echo '{}' > "$file_path"
        elif src="${SINGBOX_CONFIG_PATH}"; [ -f "$src" ] || { src="${SINGBOX_CONFIG_EXT_PATH}"; [ -f "$src" ]; }; then
          cp -f "$src" "$file_path"
        else
          echo '{}' > "$file_path"
        fi
      fi
      SINGBOX_CONFIG="$file_path"
    fi
  }

  SINGBOX_CONFIG_DIR=""

  if [ "$SINGBOX_EXTERNAL_ENABLED" = "1" ]; then
    [ -f "$sing_external_path" ] || sing_external_path="$(command -v "$sing_external_path")"
    SINGBOX_BIN="$sing_external_path"
    SINGBOX_CONFIG_URL="$sing_external_config_url"
    SINGBOX_CONFIG_SPLIT="$sing_external_config_split"
    _init_box_target "$sing_external_config_use_dir" "$SINGBOX_CONFIG_EXT_DIR_PATH" "$SINGBOX_CONFIG_EXT_PATH"
    export BOX_API_URL="$sing_external_api_url"
    export BOX_API_SECRET="$sing_external_api_secret"
  else
    SINGBOX_BIN="$SINGBOX_BIN_PATH"
    SINGBOX_CONFIG_URL="$sing_config_url"
    SINGBOX_CONFIG_SPLIT="$sing_config_split"
    _init_box_target "$sing_config_use_dir" "$SINGBOX_CONFIG_DIR_PATH" "$SINGBOX_CONFIG_PATH"
    export BOX_API_URL="$sing_api_url"
    export BOX_API_SECRET="$sing_api_secret"
  fi

  if [ "$mode" = "--json" ] && [ -z "$SINGBOX_CONFIG_DIR" ]; then
    printf '{"path":"%s","is_dir":%s}\n' "$SINGBOX_CONFIG" "false"; return 0
  fi

  if [ -n "$SINGBOX_CONFIG_DIR" ]; then
    if [ "$mode" = "--json" ]; then
      printf '{"path":"%s","is_dir":%s}\n' "$SINGBOX_CONFIG_DIR" "true"; return 0
    fi

    if [ ! -f "$SINGBOX_CONFIG" ] ||
      [ -n "$(find "$SINGBOX_CONFIG_DIR" -mindepth 1 -newer "$SINGBOX_CONFIG" -print -quit)" ];
    then
      if ! "$SINGBOX_BIN" merge "$SINGBOX_CONFIG" -C "$SINGBOX_CONFIG_DIR" >/dev/null 2>&1; then
        echoerr "--FAILED_TO_MERGE_SINGBOX_NAME_CONFIGURATI--"
      fi
    fi
  fi

  check_and_kill_old_singbox_proc
}

get_service_api_config() {
  local mode="${1:-}"

  load_skeen_config_values \
    SERVICE_API_AUTO_START '@.services.api.auto_start' 1 \
    SERVICE_API_PORT '@.services.api.port' 3000 \
    SERVICE_API_SECRET '@.services.api.secret' '' \
    SERVICE_API_DASHBOARD '@.services.api.dashboard' 1

  if [ "$mode" = "--json" ]; then
    SERVICE_API_CORS_ORIGIN="$(json_get_array '@.services.api.cors_origin' raw)"
    : "${SERVICE_API_CORS_ORIGIN:='["*"]'}"

    printf '{"port":%s,"secret":"%s","cors_origin":%s,"dashboard":%s}\n' \
      "$SERVICE_API_PORT" "$SERVICE_API_SECRET" "$SERVICE_API_CORS_ORIGIN" "$SERVICE_API_DASHBOARD"
  fi
}

get_service_proxy_config() {
  load_skeen_config_values \
    SERVICE_PROXY_ENABLED '@.services.proxy.enabled' 0 \
    SERVICE_PROXY_PORT '@.services.proxy.port' '' \
    SERVICE_PROXY_USER '@.services.proxy.user' '' \
    SERVICE_PROXY_PASS '@.services.proxy.pass' ''
}

get_firewall_config() {
  load_skeen_config_values \
    POLICY_ENABLED '@.policy.enabled' 0 \
    POLICY_SEGMENT '@.policy.segment' br0 \
    NETWORK_IPV6 '@.network.ipv6' 1 \
    NETWORK_TUNING '@.network.tuning' 0 \
    FIREWALL_INTERCEPT_DNS '@.firewall.intercept.dns' 1 \
    FIREWALL_INTERCEPT_FAKEIP '@.firewall.intercept.fakeip.enabled' 0 \
    FIREWALL_REDIRECT_DNS_ENABLED '@.firewall.redirect_dns.enabled' 0 \
    FIREWALL_REDIRECT_DNS_PORT '@.firewall.redirect_dns.to_port' '' \
    FIREWALL_REDIRECT_DNS_USE_POLICY '@.firewall.redirect_dns.use_policy' 1 \
    FIREWALL_PROXY_ROUTER '@.firewall.proxy.router' 1 \
    FIREWALL_PROXY_IPV6 '@.firewall.proxy.ipv6' 0 \
    FIREWALL_KILLSWITCH '@.firewall.killswitch.enabled' 1 \
    FIREWALL_KILLSWITCH_DISABLE_ON_STOP '@.firewall.killswitch.disable_on_stop' 0
}

get_update_config() {
  load_skeen_config_values \
    UPDATE_SINGBOX_ENABLED '@.update.singbox.enabled' 1 \
    UPDATE_SINGBOX_BETA '@.update.singbox.beta' 0 \
    UPDATE_SINGBOX_CHANNEL '@.update.singbox.channel' '' \
    UPDATE_SKEEN_ENABLED '@.update.skeen.enabled' 1 \
    UPDATE_SKEEN_API '@.update.skeen.api' 0
}

test_port_free() {
  local port="${1:-}" silent="${2:-0}" hex_port msg_err

  _port_in_proc_net() {
    [ -r "$1" ] || return 1
    awk -v t="$2" '$4 == "0A" { n = split($2, a, ":"); if (a[n] == t) f = 1 } END { exit !f }' "$1"
  }

  [ -n "$port" ] || return 0
  hex_port=$(printf '%04X' "$port" 2>/dev/null) || return 0

  if _port_in_proc_net /proc/net/tcp "$hex_port" || _port_in_proc_net /proc/net/tcp6 "$hex_port"; then
    msg_err="--PORT_PORT_IS_IN_USE_FREE_IT_AND_TRY_RUNN--"
    [ "$silent" = "0" ] || { echoerr "$msg_err"; logger_error "$msg_err"; }; return 1
  fi

  return 0
}

run_curl() {
  local proxy_opts=""
  # Referenced by the error-message translations.
  # shellcheck disable=SC2034
  local err_template="--SERVICE_PROXY_IS_ENABLED_BUT--"

  get_service_proxy_config

  if [ -n "$SERVICE_PROXY_ENABLED" ] && [ "$SERVICE_PROXY_ENABLED" = "1" ]; then
    if [ -z "$SERVICE_PROXY_PORT" ]; then
      echoerr "--ERR_TEMPLATE_SERVICE_PROXY_PORT_IS_NOT_S--" && return 1
    elif ! is_running; then
      echoerr "--ERR_TEMPLATE_SINGBOX_NAME_IS_NOT_RUNNING--" && return 1
    elif test_port_free "$SERVICE_PROXY_PORT" 1; then
      echoerr "--ERR_TEMPLATE_NO_PROCESS_IS_LISTENING_ON--" && return 1
    else
      proxy_opts="--socks5-hostname 127.0.0.1:${SERVICE_PROXY_PORT}"
      if [ -n "$SERVICE_PROXY_USER" ] && [ -n "$SERVICE_PROXY_PASS" ]; then
        proxy_opts="$proxy_opts --proxy-user ${SERVICE_PROXY_USER}:${SERVICE_PROXY_PASS}"
      fi
    fi
  fi

  # shellcheck disable=SC2086
  curl -fL --connect-timeout 5 --speed-limit 1000 --speed-time 15 $proxy_opts "$@"
}

download_release_asset() {
  local repo="${1:-}" tag="${2:-}" asset="${3:-}"
  shift 3
  # shellcheck disable=SC2086
  run_curl --proto '=https' --proto-redir '=https' "$@" $CURL_RESOLVE_FIX \
    "https://github.com/$repo/releases/download/$tag/$asset"
}

singbox_binary_metadata() {
  local metadata
  metadata=$(LC_ALL=C stat -L "$SINGBOX_BIN" 2>/dev/null) || return 1
  printf '%s\n' "$metadata" | awk '
    /^ *Size:/ { size = $2 }
    /^ *Device:/ {
      device = $2
      for (i = 3; i < NF; i++) if ($i == "Inode:") inode = $(i + 1)
    }
    /^ *Modify:/ { sub(/^[^:]*:[[:space:]]*/, ""); mtime = $0 }
    /^ *Change:/ { sub(/^[^:]*:[[:space:]]*/, ""); ctime = $0 }
    END {
      if (size !~ /^[0-9]+$/ || inode !~ /^[0-9]+$/ || device == "" || mtime == "" || ctime == "") exit 1
      printf "%s|%s|%s:%s:%s\n", size, mtime, device, inode, ctime
    }'
}

get_current_version() {
  local proc="${1:-}"

  case "$proc" in
  "sing")
    if [ -f "$SINGBOX_BIN" ]; then
      local c_path="" c_size="" c_mtime="" c_identity="" c_hash="" c_ver=""
      local file_metadata hash_output binary_hash ver raw_output

      if [ -f "$SINGBOX_RUN_VERSION" ]; then
        IFS='|' read -r c_path c_size c_mtime c_identity c_hash c_ver < "$SINGBOX_RUN_VERSION" 2>/dev/null
      fi

      file_metadata="$(singbox_binary_metadata)" || file_metadata=""

      if [ -n "$file_metadata" ] && [ "$c_path" = "$SINGBOX_BIN" ] &&
        [ "$c_size|$c_mtime|$c_identity" = "$file_metadata" ]; then
        echo "$c_ver"
        return 0
      fi

      hash_output="$(sha256sum "$SINGBOX_BIN" 2>/dev/null)"
      binary_hash="${hash_output%% *}"

      if [ -n "$binary_hash" ] && [ "$c_hash" = "$binary_hash" ]; then
        if [ -n "$file_metadata" ] && create_run_dir; then
          echo "${SINGBOX_BIN}|${file_metadata}|${binary_hash}|${c_ver}" > "$SINGBOX_RUN_VERSION"
        fi
        echo "$c_ver"
        return 0
      fi

      raw_output="$("$SINGBOX_BIN" version 2>/dev/null)"
      # shellcheck disable=SC2086
      set -- $raw_output
      ver="${3:-unknown}"; [ "$ver" = unknown ] && ver="${2:-unknown}"

      if [ -n "$file_metadata" ] && [ -n "$binary_hash" ] && create_run_dir; then
        echo "${SINGBOX_BIN}|${file_metadata}|${binary_hash}|${ver}" > "$SINGBOX_RUN_VERSION"
      fi
      echo "$ver"
    fi
    ;;
  "skeen") echo "$SKEEN_VERSION" ;;
  "skeen-api") [ -f "$SERVICE_API_SCRIPT" ] && "$SERVICE_API_SCRIPT" -v ;;
  esac
}

get_latest_version() {
  local api_url="${1:-}" sing_beta="${2:-}" latest_release tag

  if [ "$sing_beta" = "1" ]; then
    latest_release="$(run_curl -s --max-time 10 "$api_url")"
    tag="$(echo "$latest_release" | grep -oE '<title>[^<]+' | grep -oE 'v?[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.-]+)?' | head -n 1 | sed 's/^v//')"
  else
    latest_release="$(run_curl -sI --max-time 10 -H "Cache-Control: no-cache" "${api_url}?$(date +%s)")"
    tag="$(echo "$latest_release" | grep -i "^location:" | sed -E 's/.*tag\/(.*)/\1/' | tr -d '\r' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.-]+)?')"
  fi

  [ -z "$tag" ] && return 1

  echo "$tag"
}

show_header() {
  cyan "
░█▀▀▀█ ░█ ▄▀ █▀▀ █▀▀ █▀▀▄
─▀▀▀▄▄ ░█▀▄  █▀▀ █▀▀ █  █
░█▄▄▄█ ░█ ░█ ▀▀▀ ▀▀▀ ▀  ▀"
}

check_free_space() {
  local required_mb="${1:-120}" path="${2:-$ENTWARE_DIR}" free_mb free_mb_display

  free_mb="$(df -Pm "$path" 2>/dev/null | awk 'NR == 2 {print $4}')"
  # Referenced by the free-space message translations.
  # shellcheck disable=SC2034
  free_mb_display="${free_mb:-0}"

  case "$free_mb" in ''|*[!0-9]*) echowarn "--UNABLE_TO_DETERMINE_FREE_SPACE_ON_PATH_F--"; return 0 ;; esac

  if [ "$free_mb" -lt "$required_mb" ]; then
    exiterr "--INSUFFICIENT_FREE_SPACE_ON_PATH_REQUIRED--"
  fi

  return 0
}

get_os_release() {
  if [ "$(command -v opkg 2>/dev/null || true)" != "/opt/bin/opkg" ]; then
    exiterr "--UNSUPPORTED_THE_SYSTEM_OS--"
  else
    PKG_OS="openwrt"
    PKG_SUFFIX=".ipk"
  fi
}

ask_install_singbox() {
  local opt channel auto_opt="${AUTO:-}" auto_fork=""

  case "$auto_opt" in
    "") : ;; [1-4]) : ;; 4-[1-9]|4-1[0-2]) auto_fork=${auto_opt#4-}; auto_opt=4 ;;
    *) exiterr "--AUTO_VALUE_OUT_OF_ALLOWED_VALUES--" ;;
  esac

  while :; do
    if [ -n "$auto_opt" ]; then
      opt="$auto_opt"; auto_opt=""
    else
      check_tty; show_header; printf "\n"

      cyan "--SINGBOX_NAME_INSTALLATION_OPTIONS--"
      # shellcheck disable=SC3045
      printf "--SINGBOX_INSTALLATION_OPTIONS_LIST--"

      while :; do
        # shellcheck disable=SC3045
        printf "--SELECT_AN_OPTION_1_4--" >/dev/tty
        read -r opt </dev/tty

        opt=${opt:-1}
        case "$opt" in
          1|2|3|4) break ;;
          *) echoerr "--ENTER_1_2_3_OR_4--"; printf "\n" ;;
        esac
      done
    fi

    if [ "$opt" = "4" ]; then
      if [ -n "$auto_fork" ]; then
        opt="$auto_fork"; auto_fork=""
      else
        printf '\n'; cyan "--FORK_CHANNEL_OPTIONS_HEADER--"; echo
        # shellcheck disable=SC2034
        local gh="https://github.com/"
        # shellcheck disable=SC2034
        local experimental_fork="--FORK_EXPERIMENTAL_DESCRIPTION--"
        # shellcheck disable=SC3045
        printf "--FORK_CHANNEL_OPTIONS--"
        while :; do
          # shellcheck disable=SC3045
          printf "--SELECT_A_FORK_OPTION_0_12--" >/dev/tty
          read -r opt </dev/tty
          case "${opt:-}" in [0-9]|1[0-2]) break ;; *) echoerr "--ENTER_0_TO_12--" ;; esac
        done
      fi
      if [ "$opt" = "0" ]; then continue; fi
      case "$opt" in
        1|2) channel="skb" ;; 3|4) channel="skb-upx" ;;
        5|6) channel="lx"  ;; 7|8) channel="lx-upx" ;;
        9)   channel="pdk" ;; 10)  channel="pdk-full" ;;
        11|12) channel="tch-light" ;;
      esac
      case "$opt" in 2|4|6|8|12) BETA_ENABLED=1 ;; esac
      FORK_CHANNEL="$channel"
    else
      case "$opt" in 1) : ;; 2) BETA_ENABLED=1 ;; 3) EXTERNAL_ENABLED=1 ;; esac
      FORK_CHANNEL="official"
    fi
    break
  done

  echomsg "--SELECTED_CHANNEL_INSTALLATION_OPTION_FOR--"
}

get_architecture() {
  local opkg_arch cpu_info

  opkg_arch=$(opkg print-architecture 2>/dev/null | tr '[:upper:]' '[:lower:]')

  case "$opkg_arch" in
    *aarch64* | *arm64*) ARCH="aarch64" ;;
    *mipsel* | *mipsle*) ARCH="mipsel" ;;
    *mips*) ARCH="mips" ;;
    *) ARCH="" ;;
  esac

  [ -z "$ARCH" ] && exiterr "--UNSUPPORTED_CPU_ARCHITECTURE--"

  cpu_info=$(tr '[:upper:]' '[:lower:]' </proc/cpuinfo | tr -d '[:space:]')

  case "$ARCH" in
    aarch64)
      case "$cpu_info" in
        *0xd03*) PKG_ARCH="${ARCH}_cortex-a53" ;;
        *0xd08*) PKG_ARCH="${ARCH}_cortex-a72" ;;
        *0xd0b*) PKG_ARCH="${ARCH}_cortex-a76" ;;
        *)       PKG_ARCH="${ARCH}_generic" ;; # fallback ...
      esac
      ;;
    mipsel)
      case "$cpu_info" in
        *74k*) PKG_ARCH="${ARCH}_74kc" ;;
        *24kf* | *fpu:yes* | *fpuexception:yes*) PKG_ARCH="${ARCH}_24kc_24kf" ;;
        *24k* | *34k* | *1004k* | *interaptiv*) PKG_ARCH="${ARCH}_24kc" ;;
        *) PKG_ARCH="${ARCH}_mips32" ;; # fallback ...
      esac
      ;;
    mips)
      case "$cpu_info" in
        *24k*) PKG_ARCH="${ARCH}_24kc" ;;
        *4kec*) PKG_ARCH="${ARCH}_4kec" ;;
        *) PKG_ARCH="${ARCH}_mips32" ;; # fallback ...
      esac
      ;;
  esac

  local arch_display
  # Referenced by the detected-architecture translation.
  # shellcheck disable=SC2034
  arch_display="$(green "$PKG_ARCH")"
  echomsg "--DETECTED_CPU_ARCHITECTURE--"
}

wait_input() {
  local oldstty
  oldstty=$(stty -g </dev/tty)
  stty -icanon -echo min 1 time 0 </dev/tty
  dd bs=1 count=1 </dev/tty 2>/dev/null
  stty "$oldstty" </dev/tty
  echo >/dev/tty
}

install_dependency() {
  pkg_name="${1:-lua}"

  if {
    if [ "$pkg_name" = "$SERVICE_API_PROC" ]; then
      if [ ! -f "$SERVICE_API_SCRIPT" ]; then
        local url="${REPO_REFS_BASE_URL}/static/${SERVICE_API_PROC}"
        run_curl -s --max-time 10 -o "$SERVICE_API_SCRIPT" "$url" && chmod +x "$SERVICE_API_SCRIPT"
      fi
    else
      opkg install "$pkg_name" >/dev/null 2>&1
    fi
  }; then
    echook "--INSTALLED--"
  else
    echoerr "--INSTALLATION_FAILED--"
  fi
}

install_dependencies() {
  echomsg "--CHECKING_DEPENDENCIES--"

  opkg update >/dev/null 2>&1 || true

  for pkg_name in $DEPENDENCIES; do
    printf "[%s] " "$pkg_name"
    install_dependency "$pkg_name"
  done

  echook "--DEPENDENCY_CHECK_COMPLETED--"
}

select_singbox_channel() {
  channel="${FORK_CHANNEL:-official}"; variant="official"; repo="$SINGBOX_REPO"; required_mb=120
  case "$channel" in
    skb|skb-upx) repo="$FORK_SKB_REPO"; variant="skb"; required_mb=80 ;;
    lx|lx-upx) repo="$FORK_LX_REPO"; variant="lx" ;;
    pdk|pdk-full) repo="$FORK_PDK_REPO"; variant="pdk"; required_mb=55 ;;
    tch-light) repo="$FORK_TCH_REPO"; variant="tch"; required_mb=25 ;;
    *) channel="official" ;;
  esac
}

select_singbox_asset() {
  local version="$1" suffix
  case "$variant:$PKG_ARCH" in
    official:*) PKG_FORMAT="ipk"; PKG_NAME="sing-box_${version}_${PKG_OS}_${PKG_ARCH}${PKG_SUFFIX}" ;;
    skb:aarch64_*) PKG_FORMAT="binary"; suffix="arm64_naive"; PKG_NAME="sing-box_${version}_linux_${suffix}" ;;
    skb:mipsel_*) PKG_FORMAT="binary"; suffix="mipsle_naive"; PKG_NAME="sing-box_${version}_linux_${suffix}" ;;
    skb:mips_*) PKG_FORMAT="binary"; suffix="mips"; PKG_NAME="sing-box_${version}_linux_${suffix}" ;;
    lx:aarch64_*) PKG_FORMAT="tar.gz"; suffix="linux-arm64"; PKG_NAME="sing-box-${version}-${suffix}.tar.gz" ;;
    lx:mipsel_*) PKG_FORMAT="tar.gz"; suffix="linux-mipsle-softfloat"; PKG_NAME="sing-box-${version}-${suffix}.tar.gz" ;;
    lx:mips_*) PKG_FORMAT="tar.gz"; suffix="linux-mips-softfloat"; PKG_NAME="sing-box-${version}-${suffix}.tar.gz" ;;
    pdk:*) PKG_FORMAT="ipk"; suffix="${PKG_OS}_${PKG_ARCH}"; PKG_NAME="podkop-engine_${version}_${suffix}${PKG_SUFFIX}" ;;
    tch:*) PKG_FORMAT="tar.gz"; PKG_NAME="tachyon-core-${ARCH}-v${version}_light.${PKG_FORMAT}" ;;
    *) echoerr "--UNSUPPORTED_CPU_ARCHITECTURE--"; return 1 ;;
  esac

  case "$channel:$PKG_ARCH" in
    skb-upx:*) PKG_NAME="${PKG_NAME}_upx"; required_mb=40 ;;
    pdk-full:*) PKG_NAME="podkop-engine-full_${version}_${suffix}${PKG_SUFFIX}"; required_mb=70 ;;
    lx-upx:aarch64_*|lx-upx:mipsel_*) PKG_NAME="${PKG_NAME%.tar.gz}.upx.tar.gz"; required_mb=40 ;;
  esac
}

free_space_mb() {
  df -Pm "$1" 2>/dev/null | awk 'NR == 2 && $4 ~ /^[0-9]+$/ {print $4}'
}

select_singbox_work_dir() {
  local tmp_free_mb; tmp_free_mb="$(free_space_mb /tmp)"

  if [ "${tmp_free_mb:-0}" -ge "$1" ]; then
    printf '%s\n' /tmp
  else
    printf '%s\n' "$TMP_DIR"
  fi
}

download_singbox() {
  local beta="${1:-}" version="${2:-$latest_version}" mode="${3:-}"
  local channel variant repo api_url dl_pkg_path="" dl_active=0
  local required_mb reserve_mb=2 opt_free_mb old_binary_kb=0 old_binary_mb path free_mb

  cleanup_download() { if [ "${dl_active:-0}" = "1" ] && [ -n "${dl_pkg_path:-}" ]; then rm -f "$dl_pkg_path"; fi }
  on_download_interrupt() { cleanup_download; trap - INT TERM HUP; exit 130; }

  select_singbox_channel

  api_url="https://github.com/${repo}/releases/latest"
  [ "$beta" = "1" ] && api_url="https://github.com/${repo}/releases.atom"

  if [ -z "$version" ]; then
    echomsg "--FETCHING_THE_LATEST_VERSION--"
    version="$(get_latest_version "$api_url" "$beta")"
    [ -z "$version" ] && echoerr "--FAILED_TO_FETCH_VERSION--" && exit 1
    reserve_mb=20
    echook "--LATEST_VERSION_IS_VERSION--"
  fi

  select_singbox_asset "$version" || return 1

  PKG_TMP_DIR="$(select_singbox_work_dir "$required_mb")"
  opt_free_mb="$(free_space_mb "$ENTWARE_DIR")"
  if [ -f "$SINGBOX_BIN_PATH" ]; then
    old_binary_kb="$(du -k "$SINGBOX_BIN_PATH" 2>/dev/null | awk 'NR == 1 {print $1}')"
    case "$old_binary_kb" in ''|*[!0-9]*) old_binary_kb=0 ;; esac
  fi

  case "$opt_free_mb" in
  ''|*[!0-9]*) ;; *) old_binary_mb=$(((old_binary_kb + 1023) / 1024))
  free_mb="$((opt_free_mb + old_binary_mb + reserve_mb))"
  if [ "$free_mb" -lt "$required_mb" ]; then
    path="$ENTWARE_DIR"; echoerr "--INSUFFICIENT_FREE_SPACE_ON_PATH_REQUIRED--"
    [ -n "$latest_version" ] && return 1; exit 1
  fi ;; esac

  mkdir -p "$PKG_TMP_DIR" || return 1
  if [ "$mode" = update ]; then
    cli_payload_dir="$(mktemp -d "$PKG_TMP_DIR/.skeen-update.XXXXXX")" || return 1
    PKG_TMP_DIR="$cli_payload_dir"
  fi
  dl_pkg_path="${PKG_TMP_DIR}/${PKG_NAME}"; dl_active=1

  echomsg "--DOWNLOADING_PKG_NAME--"
  trap on_download_interrupt INT TERM HUP

  if download_release_asset "$repo" "v$version" "$PKG_NAME" --max-time 1800 -o "$dl_pkg_path"; then
    dl_active=0; trap - INT TERM HUP
    echook "--DOWNLOADED_PKG_NAME_SUCCESSFULLY--"
    return 0
  fi

  trap - INT TERM HUP; cleanup_download; dl_active=0
  echoerr "--FAILED_TO_DOWNLOAD_PKG_NAME--"
  [ -n "$latest_version" ] && return 1; exit 1
}

prepare_singbox_binary() {
  local pkg_path="${1:-}" format="${2:-}" work_dir="${3:-}" candidate="${4:-}"
  local unpack_dir="" binary_path=""

  case "$format" in
    binary) cp "$pkg_path" "$candidate" ;;
    ipk)
      # Extract only the package payload and binary, without applying archive metadata.
      { tar -xOzf "$pkg_path" ./data.tar.gz 2>/dev/null ||
        tar -xOzf "$pkg_path" data.tar.gz; } > "$work_dir/data.tar.gz" || return 1
      { tar -xOzf "$work_dir/data.tar.gz" ./usr/bin/sing-box 2>/dev/null ||
        tar -xOzf "$work_dir/data.tar.gz" usr/bin/sing-box; } > "$candidate"
      ;;
    tar.gz)
      unpack_dir="$(mktemp -d "$work_dir/unpack.XXXXXX")" || return 1
      if ! tar -xzf "$pkg_path" -C "$unpack_dir"; then
        rm -rf "$unpack_dir"
        return 1
      fi
      binary_path="$(find "$unpack_dir" -type f -size +5M -print 2>/dev/null | sed -n '1p')"
      if [ -z "$binary_path" ] || ! mv -f "$binary_path" "$candidate"; then
        rm -rf "$unpack_dir"
        return 1
      fi
      rm -rf "$unpack_dir"
      ;;
    *) return 1 ;;
  esac

  [ -f "$candidate" ]
}

install_singbox() {
  local tmp_unpack_dir="" binary_path=""
  local base_tmp_dir="${PKG_TMP_DIR:-$TMP_DIR}"
  local pkg_path="${base_tmp_dir}/${PKG_NAME}"

  cleanup_install() { [ -n "$tmp_unpack_dir" ] && rm -rf "$tmp_unpack_dir"; rm -f "$pkg_path"; }
  on_interrupt() { cleanup_install; trap - INT TERM HUP; exit 130; }
  finish_install() { cleanup_install; trap - INT TERM HUP; }
  trap on_interrupt INT TERM HUP

  tmp_unpack_dir="$(mktemp -d "${base_tmp_dir}/sing-box-unpack.XXXXXX")" || {
    echoerr "--FAILED_TO_CREATE_TEMPORARY_DIRECTORY_FOR--"; finish_install; return 1
  }
  binary_path="$tmp_unpack_dir/candidate"
  echomsg "--EXTRACTING_PKG_NAME--"
  if ! prepare_singbox_binary "$pkg_path" "${PKG_FORMAT:-}" "$tmp_unpack_dir" "$binary_path"; then
    echoerr "--EXTRACTION_ERROR_FOR_PKG_NAME--"; finish_install; return 1
  fi

  if [ ! -f "$binary_path" ]; then
    echoerr "--BINARY_FILE_SING_BOX_NOT_FOUND_INSIDE_TH--"; finish_install; return 1
  fi
  echook "--EXTRACTION_COMPLETED--"

  echomsg "--INSTALLING_SINGBOX_NAME_TO_SINGBOX_BIN_P--"
  rm -f "$SINGBOX_BIN_PATH"; mv -f "$binary_path" "$SINGBOX_BIN_PATH"
  chmod 755 "$SINGBOX_BIN_PATH"; rm -f "$SINGBOX_RUN_VERSION"

  echook "--SINGBOX_NAME_SUCCESSFULLY_INSTALLED--"; finish_install; return 0
}

download_singbox_config() {
  local beta="${1:-}" action="${2:-}"

  get_singbox_config
  local backup_config="${SINGBOX_CONFIG}.bak"

  if [ "$action" != "force" ] && [ -f "$SINGBOX_CONFIG" ] && [ "$(wc -c < "$SINGBOX_CONFIG")" -gt 3 ]; then
    echomsg "--CONFIGURATION_SINGBOX_NAME_FOUND_SKIPPIN--"
    return
  fi

  echomsg "--DOWNLOADING_SINGBOX_NAME_CONFIGURATION--"

  mkdir -p "$(dirname "$SINGBOX_CONFIG")"

  [ -f "$SINGBOX_CONFIG" ] && mv -f "$SINGBOX_CONFIG" "$backup_config"

  local beta_part config_name

  beta_part="$([ "$beta" = "1" ] && echo "_beta" || echo "")"
  config_name="config${beta_part}.json"

  if ! run_curl --max-time 10 -o "$SINGBOX_CONFIG" "${REPO_REFS_BASE_URL}/main/configs/${config_name}"; then
    [ -f "$backup_config" ] && mv -f "$backup_config" "$SINGBOX_CONFIG"
    echoerr "--FAILED_TO_DOWNLOAD_SINGBOX_NAME_CONFIGUR--"
    return 1
  fi

  rm -f "$backup_config"

  echook "--SINGBOX_NAME_CONFIGURATION_DOWNLOADED_SU--"
}

download_initial_ruleset() {
  local ruleset_url="https://github.com/jinndi/singbox_ruleset/raw/refs/heads/main/ruleset.tar.gz"
  local ruleset_path="${WORK_DIR}/ruleset"
  local tar_file="${ruleset_path}.tar.gz"
  local bak_path="${ruleset_path}_bak"

  mkdir -p "$WORK_DIR"

  if [ -d "$ruleset_path" ]; then
    rm -rf "$bak_path"; mv -f "$ruleset_path" "$bak_path"
  fi

  echomsg "--DOWNLOADING_INITIAL_RULESET--"

  if ! run_curl --max-time 120 -o "$tar_file" "$ruleset_url"; then
    rm -f "$tar_file"; rm -rf "$ruleset_path"
    [ -d "$bak_path" ] && mv -f "$bak_path" "$ruleset_path"
    echoerr "--FAILED_TO_DOWNLOAD_INITIAL_RULESET--"; return 1
  fi

  if ! tar -tzf "$tar_file" >/dev/null 2>&1 || ! tar -xzf "$tar_file" -C "$WORK_DIR" >/dev/null 2>&1; then
    rm -f "$tar_file"; rm -rf "$ruleset_path"
    [ -d "$bak_path" ] && mv -f "$bak_path" "$ruleset_path"
    echoerr "--FAILED_TO_EXTRACT_RULESET_ARCHIVE_OR_IT--"; return 1
  fi

  rm -f "$tar_file"; rm -rf "$bak_path"
  echook "--INITIAL_RULESET_DOWNLOADED_SUCCESSFULLY--"
}

create_autostart_script() {
  echomsg "--CREATE_SKEEN_NAME_AUTOSTART_SCRIPT--"

  [ -f "$SKEEN_AUTOSTART_SCRIPT" ] && rm -f "$SKEEN_AUTOSTART_SCRIPT"

  mkdir -p "$(dirname "$SKEEN_AUTOSTART_SCRIPT")"

  {
    echo "#!/bin/sh"
    echo "PATH=$PATH"
    echo "$SKEEN_PROC start init"
  } >"$SKEEN_AUTOSTART_SCRIPT"

  chmod 755 "$SKEEN_AUTOSTART_SCRIPT"
  chmod +x "$SKEEN_AUTOSTART_SCRIPT"

  echook "--AUTOSTART_SCRIPT_CREATED_SUCCESSFULLY--"
}

create_skeen_group() {
  local name="$SKEEN_PROC" gf="${ENTWARE_DIR}/etc/group" out
  local err_msg="--NO_FREE_GID_AVAILABLE--"

  set --
  [ -r "$gf" ] && set -- "$@" "$gf"
  [ -r /etc/group ] && set -- "$@" /etc/group
  [ "$#" -gt 0 ] || exiterr "$err_msg"

  out=$(awk -F: -v g="$name" '
    $1 == g { f = 1 }
    $3 ~ /^[0-9]+$/ { u[$3 + 0] = 1 }
    END { if (f) { print "EXISTS"; exit }; for (i = 1000; i <= 65535; i++) if (!(i in u)) { print i; exit }; exit 1 }
  ' "$@" 2>/dev/null) || exiterr "$err_msg"

  [ "$out" = "EXISTS" ] && return 0

  echomsg "--CREATING_GROUP_NAME_WITH_GID_GID_NUM--"
  addgroup -g "$out" "$name" >/dev/null 2>&1 || exiterr "--FAILED_TO_CREATE_GROUP_NAME--"
  echook "--GROUP_NAME_CREATED_SUCCESSFULLY--"
  return 2
}

download_skeen_script() {
  local backup_script="${SKEEN_SCRIPT}.bak"
  local script_url="$SKEEN_SCRIPT_URL $CURL_RESOLVE_FIX"
  local current_script="${0:-}"
  local install_script_tmp="${SKEEN_SCRIPT}.tmp.$$"

  if [ -f "$current_script" ] && [ -r "$current_script" ] && [ "$current_script" != "$SKEEN_SCRIPT" ]; then
    echomsg "--INSTALLING_CURRENT_SKEEN_SCRIPT_AT_SKEEN_S--"
    if cp "$current_script" "$install_script_tmp" && chmod 755 "$install_script_tmp" && mv -f "$install_script_tmp" "$SKEEN_SCRIPT"; then
      echook "--CURRENT_SKEEN_SCRIPT_INSTALLED_SUCCESSFULL--"
      return 0
    fi
    rm -f "$install_script_tmp"
  fi

  echomsg "--DOWNLOADING_SKEEN_NAME_SCRIPT_AT_SKEEN_S--"

  [ -f "$SKEEN_SCRIPT" ] && mv -f "$SKEEN_SCRIPT" "$backup_script"

  # shellcheck disable=SC2086
  if ! run_curl --max-time 120 -o "$SKEEN_SCRIPT" $script_url; then
    [ -f "$backup_script" ] && mv -f "$backup_script" "$SKEEN_SCRIPT"
    echoerr "--FAILED_TO_DOWNLOAD_SKEEN_NAME_SCRIPT--"
    exit 1
  fi

  chmod 755 "$SKEEN_SCRIPT"; chmod +x "$SKEEN_SCRIPT"

  [ -f "$backup_script" ] && rm -f "$backup_script"

  echook "--SKEEN_NAME_SCRIPT_DOWNLOADED_SUCCESSFULL--"
  return 0
}

press_any_key_to_menu() {
  local exit_code="${1:-0}" action="${2:-}"

  if [ "$CALLER" = "init" ] || [ "$CALLER" = "netfilter" ]; then
    exit 0
  elif [ "$CALLER" != "menu" ]; then
    exit "$exit_code"
  fi

  echo "$DELIMETER"

  # shellcheck disable=SC3045
  printf "--PRESS_ANY_KEY_TO_OPEN_MENU--" >/dev/tty
  wait_input

  if [ "$action" = "reload" ]; then
    exec sh "$SKEEN_SCRIPT"
  else
    show_menu
  fi
}

is_running() {
  [ -s "$SINGBOX_PID_FILE" ] || return 1
  start-stop-daemon -K -t -p "$SINGBOX_PID_FILE" >/dev/null 2>&1
}

install() {
  AUTO="${AUTO:-}"; BETA_ENABLED=0; EXTERNAL_ENABLED=0

  get_os_release
  ask_install_singbox
  if [ "$EXTERNAL_ENABLED" != "1" ]; then
    get_architecture
    download_singbox "$BETA_ENABLED"
    install_singbox
  fi
  install_dependencies
  create_skeen_config
  download_singbox_config "$BETA_ENABLED"
  download_initial_ruleset
  create_autostart_script
  create_skeen_group
  download_skeen_script

  if [ "$EXTERNAL_ENABLED" != "1" ]; then
    "$SINGBOX_BIN_PATH" version
  fi

  echomsg "--STARTING_SKEEN_API--"

  [ -f "$SERVICE_API_SCRIPT" ] && "$SERVICE_API_SCRIPT" start; get_api_links

  echook "--INSTALLATION_COMPLETED--"

  if [ -z "$AUTO" ]; then press_any_key_to_menu; fi
}

uninstall() {
  echomsg "--UNINSTALLING_SKEEN_NAME--"

  is_running && stop; clean_killswitch

  echomsg "--REMOVING_AUTO_START_SCRIPT--"
  rm -f "$SKEEN_AUTOSTART_SCRIPT"

  echomsg "--REMOVING_FIREWALL_HOOK_SCRIPT--"
  rm -f "$FIREWALL_HOOK_FILE"

  echomsg "--REMOVING_SKEEN_NAME_SCRIPT--"
  rm -f "$SKEEN_SCRIPT"

  echomsg "--REMOVING_SKEEN_NAME_CACHES--"
  rm -rf "$RUN_DIR"; rm -rf "$DASH_UPDATE_DIR"

  echomsg "--DELETE_GROUP_SKEEN_PROC--"
  delgroup "$SKEEN_PROC"

  if [ -f "$SINGBOX_BIN_PATH" ]; then
    while :; do
      # Translation placeholders supply the format specifiers at build time.
      # shellcheck disable=SC3045,SC2182
      printf "--DELETE_S_Y_N--" "$SINGBOX_NAME" >/dev/tty
      read -r opt </dev/tty
      opt=${opt:-n}
      case $opt in
      y | Y) echomsg "--REMOVING_SINGBOX_NAME_BINARY--"; rm -f "$SINGBOX_BIN_PATH"; break ;;
      n | N) echomsg "--FILE_SINGBOX_BIN_PATH_KEPT--"; break ;;
      *) echoerr "--PLEASE_ENTER_Y_YES_OR_N_NO--" ;;
      esac
    done
  fi

  if [ -f "$SERVICE_API_SCRIPT" ] && "$SERVICE_API_SCRIPT" stop; then
    echomsg "--REMOVING_SKEEN_NAME_API_SCRIPT--"; rm -f "$SERVICE_API_SCRIPT"
  fi

  if [ -n "$(backup_inventory)" ]; then
    while :; do
      printf '%s ' "--UNINSTALL_DELETE_BACKUPS--" >/dev/tty
      read -r opt </dev/tty || break
      case "$opt" in
        y|Y)
          echomsg "--UNINSTALL_REMOVING_BACKUPS--"
          rm -rf "$BACKUP_DIR" && rmdir "$STATE_DIR" 2>/dev/null
          break
          ;;
        n|N|'') break ;;
        *) echoerr "--PLEASE_ENTER_Y_YES_OR_N_NO--" ;;
      esac
    done
  fi

  if [ -d "$WORK_DIR" ]; then
    echowarn "--CONFIGURATION_DIRECTORY_WORK_DIR_IS_RETA--"
    echowarn "--IF_YOU_WANT_TO_REMOVE_IT_MANUALLY_RUN_RM--"
  fi
  echook "--SKEEN_NAME_HAS_BEEN_UNINSTALLED_SUCCESSF--"
  echo "$DELIMETER"
  cyan "--FOR_REINSTALLATION_USE--"
  green "--CURL_LS_HTTPS_GITHUB_COM_JINNDI_SKEEN_RE--"
  exit 0
}

accept_uninstall() {
  local max_attempts=3
  local attempt=0
  local option

  while [ $attempt -lt $max_attempts ]; do
    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--UNINSTALL_S_Y_N--" "$SKEEN_NAME" >/dev/tty
    read -r option </dev/tty

    [ -z "$option" ] && option="n"

    case "$option" in
    y | Y) uninstall ;;
    n | N) break ;;
    *)
      echoerr "--INVALID_OPTION--"
      attempt=$((attempt + 1))
      ;;
    esac
  done

  show_menu
}

has_dns_servers() {
  if jsonfilter -i "$SINGBOX_CONFIG" -e '@.dns.servers[0]' >/dev/null 2>&1; then
    return 0
  fi

  return 1
}

get_fakeip_ranges() {
  local v4 v6

  eval "$(jsonfilter -i "$SINGBOX_CONFIG" -e v4='@.dns.servers[@.type="fakeip"].inet4_range' \
      -e v6='@.dns.servers[@.type="fakeip"].inet6_range' 2>/dev/null)"

  v4="${v4%% *}"; v6="${v6%% *}"

  [ -n "$v4" ] || [ -n "$v6" ] || return 1

  pick_fakeip_range() {
    local family="${1:-}" range="${2:-}" default_range="${3:-}"
    local msg_warn="--INVALID_IPV_RANGE_SPECIFIED_FOR_FAKEIP--"
    [ -z "$range" ] && range="$default_range"
    if ! "is_valid_ipv$family" "$range"; then
      echowarn "$msg_warn" >&2; logger_warning "$msg_warn"
      printf '%s' "$default_range"
    fi
    printf '%s' "$range"
  }

  SKEEN_FAKEIP_RANGE4="$(pick_fakeip_range 4 "$v4" "$FAKEIP_DEFAULT_RANGE4")"
  if [ "$FIREWALL_PROXY_IPV6" = "1" ]; then
    SKEEN_FAKEIP_RANGE6="$(pick_fakeip_range 6 "$v6" "$FAKEIP_DEFAULT_RANGE6")"
  fi
  return 0
}

load_module() {
  local module="${1:-}"
  local modname="${module%.ko}"

  [ -d "/sys/module/$modname" ] && return 0

  local path_os="${MODULES_OS_DIR}/${KERNEL_OS_V}/${module}"
  local path_entware="${MODULES_ENTWARE_DIR}/${module}"
  local target_path=""

  if [ -f "$path_os" ]; then
    target_path="$path_os"

    if [ ! -f "$path_entware" ]; then
      mkdir -p "$MODULES_ENTWARE_DIR"
      cp "$path_os" "$path_entware" 2>/dev/null
    fi
  elif [ -f "$path_entware" ]; then
    target_path="$path_entware"
  fi

  if [ -n "$target_path" ]; then
    if insmod "$target_path" >/dev/null 2>&1; then
      return 0
    fi
  elif [ "$module" = "xt_owner.ko" ]; then
    return 0
  fi

  echoerr "--MODULE_MODULE_NOT_FOUND_OR_FAILED_TO_LOA--"
  return 1
}

loading_modules() {
  local modules="${1:-xt_TPROXY.ko xt_socket.ko xt_owner.ko xt_comment.ko ip_set_bitmap_port.ko}"
  local err_msg="--PLEASE_INSTALL_ROUTER_COMPONENT_KERNEL_M--"

  KERNEL_OS_V="$(uname -r)"

  for module in $modules; do
    if ! load_module "$module"; then
      echoerr "$err_msg"; logger_error "$err_msg"
      return 1
    fi
  done
  return 0
}

no_isp_ipv6() {
  local r dev="" src="" next="" tok
  r=$(ip -6 route get 2606:4700:4700::1111 2>/dev/null) || return 0
  case "$r" in unreachable*|prohibit*|blackhole*|throw*|local*|*" error "*|"") return 0 ;; esac
  for tok in $r; do
    [ "$next" = "dev" ] && { dev="$tok"; next=""; }
    [ "$next" = "src" ] && { src="$tok"; next=""; }
    case "$tok" in dev|src) next="$tok" ;; esac
  done
  src="${src%%%*}"
  [ -n "$dev" ] && [ "$dev" != "lo" ] && [ -n "$src" ] || return 0
  case "$src" in [23][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]:*) return 1 ;; *) return 0 ;; esac
}

wait_for_hotspot_prerouting_mangl_chain() {
  local chain="_NDM_HOTSPOT_PREROUTING_MANGL" attempt=1 max_attempts=30

  if iptables -w -t mangle -S "$chain" >/dev/null 2>&1; then
    return 0
  fi

  while [ "$attempt" -le "$max_attempts" ]; do
    logger_notice "--WAITING_FOR_HOTSPOT_CHAIN_ATTEMPT_OF_MAX--"

    if iptables -w -t mangle -S "$chain" >/dev/null 2>&1; then
      logger_notice "--CHAIN_CHAIN_FOUND--"
      return 0
    fi

    [ "$attempt" -eq "$max_attempts" ] && break
    sleep 1
    attempt=$((attempt + 1))
  done

  local err_msg="--CHAIN_CHAIN_DID_NOT_APPEAR_WITHIN_30_CHE--"
  logger_error "$err_msg"; exiterr "$err_msg"
}

get_mark_policy() {
  local mark="" seg="${1:-}" rules

  [ -n "$seg" ] || { [ "$POLICY_ENABLED" = "1" ] && seg="$POLICY_SEGMENT"; }
  if [ -n "$seg" ]; then
    seg="$(printf '%s' "$seg" | tr '[:upper:]' '[:lower:]')"
    case "$seg" in
      br[0-9]|br[0-9][0-9])
        rules="$(iptables -t mangle -L -v -n)" || return 1
        mark=$(printf '%s\n' "$rules" | awk -v iface="$seg" '$6 == iface && /MARK set/ && !seen[$NF]++ {print $NF}')
        ;;
      *)
        local err_msg="--SEGMENT_NAME_MUST_START_WITH_BR_FOLLOWED--"
        logger_error "$err_msg"; echowarn "$err_msg" >&2;
      ;;
    esac
  fi

  echo "$mark"
}

get_policy_route_table() {
  local rule_snapshot="$1" p_mark="${2:-}"
  if [ -z "$p_mark" ]; then echo "main"; else
    printf '%s\n' "$rule_snapshot" | awk -v mark="$p_mark" '
      { for (i = 2; i < NF; i++) {
        if ($i == "fwmark" && $(i + 1) == mark) matched = NR
        if ($i == "lookup" && matched == NR) { print $(i + 1); exit }}}'
  fi
}

sync_killswitch_direct_rules() {
  local ipv="${1:-}" rule_snapshot="${2:-}" segment="${3:-}" policy_table="${4:-}"
  local rules mark iface table ready=0
  local direct_mark="$KILLSWITCH_DIRECT_MARK/$KILLSWITCH_DIRECT_MARK"

  rules="$(printf '%s\n' "$rule_snapshot" |
    awk -v p="$KILLSWITCH_DIRECT_PRIORITY:" '$1 != p { next }
      NF == 9 && $2 == "from" && $3 == "all" {
        f["fwmark"] = f["iif"] = f["lookup"] = ""
        for (i = 4; i < NF; i += 2) f[$i] = $(i + 1)
        if (f["fwmark"] && f["iif"] && f["lookup"]) {
          print f["fwmark"], f["iif"], f["lookup"]; next
        }
      } { print "foreign" }')" || return 1

  while read -r mark iface table; do
    case "$mark" in '') continue ;; "$direct_mark") ;;
      *) [ -z "$segment" ] && continue; echoerr "--KILLSWITCH_RULE_PRIORITY_IN_USE--"; return 1 ;;
    esac

    if [ "$ready" = 0 ] && [ "$iface" = "$segment" ] && [ "$table" = "$policy_table" ]; then
      ready=1; continue
    fi
    ip -"$ipv" rule del pref "$KILLSWITCH_DIRECT_PRIORITY" iif "$iface" fwmark "$mark" lookup "$table" || return 1
  done <<EOF
$rules
EOF

  [ -n "$segment" ] || return 0
  [ "$ready" = 1 ] || ip -"$ipv" rule add pref "$KILLSWITCH_DIRECT_PRIORITY" iif "$segment" \
    fwmark "$direct_mark" lookup "$policy_table" || return 1
  return 0
}

sync_killswitch_block_rules() {
  local ipv="$1" rule_snapshot="$2" segment="${3:-}" rules iface ready=0 owned=0

  rules="$(printf '%s\n' "$rule_snapshot" | awk -v p="$KILLSWITCH_RULE_PRIORITY:" -v t="$KILLSWITCH_TABLE_ID" '
    $1 == p {
      if ($2 == "from" && $3 == "all" && $4 == "iif" && $5 ~ /^br[0-9][0-9]?$/ &&
        ((NF == 7 && $6 == "lookup" && $7 == t) ||
          (NF == 8 && $6 == "[detached]" && $7 == "lookup" && $8 == t))) print $5
      else print "foreign"
    }')" || return 1

  if [ -n "$segment" ]; then
    for iface in $rules; do
      if [ "$iface" = "foreign" ]; then echoerr "--KILLSWITCH_RULE_PRIORITY_IN_USE--"; return 1; fi
      [ "$iface" != "$segment" ] || ready=1
    done
    # Protect the new bridge before removing rules for previous bridges.
    [ "$ready" = 1 ] || ip -"$ipv" rule add pref "$KILLSWITCH_RULE_PRIORITY" iif "$segment" \
      lookup "$KILLSWITCH_TABLE_ID" || return 1
  fi

  for iface in $rules; do
    case "$iface" in foreign|"$segment") continue ;; esac
    ip -"$ipv" rule del pref "$KILLSWITCH_RULE_PRIORITY" iif "$iface" lookup "$KILLSWITCH_TABLE_ID" || return 1
    owned=1
  done

  [ -n "$segment" ] || [ "$owned" = 0 ] || ip -"$ipv" route flush table "$KILLSWITCH_TABLE_ID" >/dev/null 2>&1
}

show_killswitch_routes() {
  local ipv="$1" table="$2" routes; shift 2
  if routes="$(LC_ALL=C ip -"$ipv" route show table "$table" "$@" 2>&1)"; then
    printf '%s\n' "$routes"
  else
    case "$routes" in
      "Error: ipv$ipv: FIB table does not exist."*) return 0 ;;
      *) printf '%s\n' "$routes" >&2; return 1 ;;
    esac
  fi
}

sync_killswitch_lan_routes() {
  local ipv="$1" segment="$2" routes ks_routes route

  # Only connected prefixes of the protected LAN may bypass the blackhole.
  routes="$(show_killswitch_routes "$ipv" main)" || return 1
  routes="$(printf '%s\n' "$routes" | awk -v segment="$segment" '
    $1 ~ /\/[0-9]+$/ && $1 !~ /\/0+$/ && $2 == "dev" && $3 == segment {
      kernel = 0
      for (i = 4; i <= NF; i++) {
        if ($i == "via" || $i == "nexthop") next
        if ($i == "proto" && $(i + 1) == "kernel") kernel = 1
      }
      if (kernel) print
    }')" || return 1
  ks_routes="$(show_killswitch_routes "$ipv" "$KILLSWITCH_TABLE_ID")" || return 1

  # Remove stale copied bridge routes, keeping the blackhole default in place.
  while IFS= read -r route; do
    case "$route" in
      *" dev br"*)
        # shellcheck disable=SC2086
        set -- $route
        ip -"$ipv" route del "$@" table "$KILLSWITCH_TABLE_ID" >/dev/null 2>&1 || return 1
        ;;
    esac
  done <<EOF
$ks_routes
EOF

  if [ "$ipv" = "6" ] && [ -n "$routes" ]; then
    # The blank separator divides retained table routes from new LAN routes.
    routes="$(printf '%s\n\n%s\n' "$ks_routes" "$routes" |
      awk '!NF { lan = 1; next }
        !lan && index($0, " dev br") { next }
        {
          m = 0
          for (i = 1; i < NF; i++)
            if ($i == "metric") { m = $(i + 1) + 0; break }
          if (lan) {
            while (($1 SUBSEP m) in used) m++
            print $1, "dev", $3, "metric", m
          }
          used[$1, (lan && m == 0 ? 1024 : m)] = 1
        }')" || return 1
  fi

  while IFS= read -r route; do
    [ -n "$route" ] || continue
    # shellcheck disable=SC2086
    set -- $route

    if [ "$ipv" = "6" ]; then
      ip -6 route add "$@" table "$KILLSWITCH_TABLE_ID" || return 1
    else
      ip -4 route replace "$@" table "$KILLSWITCH_TABLE_ID" || return 1
    fi
  done <<EOF
$routes
EOF
}

setup_killswitch() {
  local segment="${SKEEN_POLICY_SEGMENT:-}" ipv families="$IPV_LIST"
  local rule_snapshot policy_table block_type

  if [ "$NETWORK_IPV6" = "1" ]; then
    case " $families " in *' 6 '*) ;; *) families="$families 6" ;; esac
  fi

  for ipv in $families; do
    rule_snapshot="$(ip -"$ipv" rule show)" || return 1
    policy_table=""
    case " $IPV_LIST " in
      *" $ipv "*)
        policy_table="$(get_policy_route_table "$rule_snapshot" "$SKEEN_MARK_POLICY")"
        case "$policy_table" in main) ;;
          ''|*[!0-9]*)
            local msg_err="--FAILED_TO_DETECT_POLICY_ROUTING_TABLE--"
            echoerr "$msg_err"; logger_error "$msg_err"; return 1 ;;
          "$KILLSWITCH_TABLE_ID") echoerr "--KILLSWITCH_TABLE_CONFLICT--"; return 1 ;;
        esac
        ;;
    esac

    # Reject unproxied IPv6 promptly; install the route before its rule.
    block_type=blackhole
    if [ "$ipv" = "6" ] && [ -z "$policy_table" ]; then block_type=unreachable; fi
    ip -"$ipv" route replace "$block_type" default table "$KILLSWITCH_TABLE_ID" || return 1
    sync_killswitch_block_rules "$ipv" "$rule_snapshot" "$segment" || return 1
    # An active stack without TPROXY must not keep any direct exceptions.
    [ -n "$policy_table" ] || sync_killswitch_direct_rules "$ipv" "$rule_snapshot" || return 1

    sync_killswitch_lan_routes "$ipv" "$segment" || return 1
    [ -z "$policy_table" ] || sync_killswitch_direct_rules "$ipv" "$rule_snapshot" "$segment" "$policy_table" || return 1
  done

  return 0
}

# Kept separate from clean_routing(): firewall rebuilds/restarts must not
# remove the fail-closed policy rule while interception chains are recreated.
clean_killswitch() {
  local ipv rule_snapshot

  [ "$#" -gt 0 ] || set -- 4 6
  for ipv in "$@"; do
    rule_snapshot="$(ip -"$ipv" rule show 2>/dev/null)" || continue
    sync_killswitch_direct_rules "$ipv" "$rule_snapshot" || return 1
    sync_killswitch_block_rules "$ipv" "$rule_snapshot" || return 1
  done

  return 0
}

# Return 2 when the default route is not ready yet.
check_and_set_route_rules() {
  check_default_route() {
    local target mark_arg default_v6 route_out

    case "$IP_VERSION" in 4) target="1.1.1.1" ;;
      6) default_v6="$(ip -6 route show default 2>/dev/null)"
         [ -z "$default_v6" ] && return 0
         target="2606:4700:4700::1111" ;; esac

    if [ "$SKEEN_KILLSWITCH_ENABLED" != "1" ] && [ -n "$SKEEN_MARK_POLICY" ]; then
      mark_arg="mark $SKEEN_MARK_POLICY"
    fi
    # shellcheck disable=SC2086
    route_out="$(ip -"$IP_VERSION" route get "$target" $mark_arg 2>/dev/null)" || return 1
    case "$route_out" in *" via "*|*" dev "*|via\ *|dev\ *) return 0 ;; *) return 1 ;; esac
  }

  if ! check_default_route; then
    [ -f "$WAIT_ROUTE_FILE" ] || touch "$WAIT_ROUTE_FILE"

    local msg="--CHECK_YOUR_INTERNET_CONNECTION--"
    # Referenced by the segment-specific error translation.
    # shellcheck disable=SC2034
    local policy_segment_display="${SKEEN_POLICY_SEGMENT:-unknown}"
    if [ "$SKEEN_KILLSWITCH_ENABLED" != "1" ] && [ -n "$SKEEN_MARK_POLICY" ]; then
      msg="--MSG_FOR_SEGMENT_SKEEN_POLICY_SEGMENT--"
    fi

    echoerr "$msg"; return 2
  fi

  [ "$SKEEN_FIREWALL_MODE" = "tproxy" ] || return 0

  ip -"$IP_VERSION" rule del pref "$TABLE_RULE_PRIORITY" fwmark "$TABLE_MARK" lookup "$TABLE_RULE_ID" >/dev/null 2>&1 || true
  ip -"$IP_VERSION" rule add pref "$TABLE_RULE_PRIORITY" fwmark "$TABLE_MARK" lookup "$TABLE_RULE_ID" || {
    msg="--FAILED_TO_ADD_IP_RULE_FOR_FAMILY_IP_VERS--"
    echoerr "$msg"; logger_error "$msg"; return 1
  }
  ip -"$IP_VERSION" route replace local default dev lo table "$TABLE_RULE_ID" || {
    msg="--FAILED_TO_REPLACE_LOCAL_ROUTE_IN_TABLE_T--"
    echoerr "$msg"; logger_error "$msg"; return 1
  }
}

is_valid_ipv4() {
  local addr="${1:-}" ip cidr o1 o2 o3 o4 old_ifs

  [ -n "$addr" ] || return 1

  ip="${addr%%/*}"; cidr="${addr#*/}"

  old_ifs="$IFS"; IFS=.
  # shellcheck disable=SC2086
  set -- $ip; IFS="$old_ifs"

  [ "$#" -eq 4 ] || return 1
  o1="$1"; o2="$2"; o3="$3"; o4="$4"

  for o in "$o1" "$o2" "$o3" "$o4"; do
    case "$o" in '' | *[!0-9]*) return 1 ;; esac
    [ "$o" -le 255 ] 2>/dev/null || return 1
  done

  if [ "$ip" != "$addr" ]; then
    case "$cidr" in [0-9] | [1-2][0-9] | 3[0-2]) ;; *) return 1 ;; esac
  fi

  return 0
}

is_valid_ipv6() {
  local addr="${1:-}" ip cidr compressed=0 count=0 seg old_ifs
  [ -n "$addr" ] || return 1

  ip="${addr%%/*}"; cidr="${addr#*/}"

  if [ "$ip" != "$addr" ]; then
    case "$cidr" in 0 | [1-9] | [1-9][0-9] | 1[01][0-9] | 12[0-8]) ;; *) return 1 ;; esac
  fi

  case "$ip" in
    '' | *[!0-9a-fA-F:]* | *:::* | :[!:]* | *[!:]: | :) return 1 ;;
    *::*) compressed=1; case "${ip#*::}" in *::*) return 1 ;; esac ;;
  esac

  old_ifs="$IFS"; IFS=:
  # shellcheck disable=SC2086# shellcheck disable=SC2086
  set -- $ip; IFS="$old_ifs"

  for seg in "$@"; do [ "${#seg}" -le 4 ] || return 1; [ -n "$seg" ] && count=$((count + 1)); done

  if [ "$compressed" -eq 1 ]; then [ "$count" -le 7 ]; else [ "$count" -eq 8 ]; fi
}

get_validate_ports() {
  local label="${1:-}" input="${2:-}" valid_ports="" invalid_ports=""

  {
    IFS= read -r valid_ports   || valid_ports=""
    IFS= read -r invalid_ports || invalid_ports=""
  } <<EOF
$(printf '%s\n' "$input" | awk '
  {
    gsub(/[,[:space:]]+/, " ")
    for (i=1; i<=NF; i++) {
      t=$i; if (!t) continue
      sep = index(t,"-") ? "-" : (index(t,":") ? ":" : "")
      if (sep) { if (split(t,a,sep)!=2) { bad[++b]=t; continue }; s=a[1]; e=a[2] } else s=e=t
      if (s !~ /^[1-9][0-9]*$/ || e !~ /^[1-9][0-9]*$/ || (s+=0)<1 || (e+=0)>65535 || s>e) { bad[++b]=t; continue }
      k = (s==e ? s : s"-"e)
      if (!seen[k]++) list[++m]=k
    }
  }
  END {
    for (i=2; i<=m; i++) { x=list[i]; j=i-1; while (j && list[j]+0 > x+0) { list[j+1]=list[j]; j-- }; list[j+1]=x }
    for (i=1; i<=m; i++) out = out (out?" ":"") list[i]
    for (i=1; i<=b; i++) err = err (err?" ":"") bad[i]
    printf "%s\n%s\n", out, err
  }
')
EOF

  if [ -n "$invalid_ports" ]; then
    local msg="--INVALID_LABEL_PORT_S_INVALID_PORTS--"; logger_warning "$msg"; echowarn "$msg" >&2
  fi

  printf '%s' "$valid_ports"
}

get_all_wan_ips() {
  local version="${1:-4}" prefix_length=32 interfaces

  case "$version" in 4) ;; 6) prefix_length=128 ;; *) return 1 ;; esac

  interfaces=$(ip -"$version" route show table all 2>/dev/null |
    awk '$1 == "default" { for (i=1; i<=NF; i++) if ($i == "dev") print $(i+1) }' | sort -u)

  [ -n "$interfaces" ] || return 0

  printf '%s\n' "$interfaces" | while read -r dev; do
    [ -n "$dev" ] || continue
    ip -"$version" addr show dev "$dev" scope global 2>/dev/null |
      awk -v pref="$prefix_length" '$1 == "inet" || $1 == "inet6" {
        split($2, a, "/")
        print a[1] "/" pref
      }'
  done | sort -u | tr '\n' ' ' | sed 's/ $//'
}

get_exclude_addresses() {
  local ip_v="${1:-}" reserved_nets user_excludes validator
  local all_list addr invalid_list=""

  case "$ip_v" in
    4)
      reserved_nets="$RESERVED_IPV4"
      user_excludes="$(json_get_array '@.firewall.exclude.ipv4_cidr')"
      validator=is_valid_ipv4 ;;
    6)
      reserved_nets="$RESERVED_IPV6"
      user_excludes="$(json_get_array '@.firewall.exclude.ipv6_cidr')"
      validator=is_valid_ipv6 ;;
  esac

  all_list="$(get_all_wan_ips "$ip_v")"
  all_list="$all_list $(printf '%s\n' "$reserved_nets" | awk '/^[[:space:]]*(#|$)/{next}{printf "%s%s",(n++?" ":""),$1}')"

  for addr in $user_excludes; do
    [ -z "$addr" ] && continue
    if $validator "$addr"; then all_list="$all_list $addr"; else invalid_list="$invalid_list $addr"; fi
  done

  [ -n "$invalid_list" ] && {
    local err_msg="--INVALID_IPV_IP_V_EXCLUDE_INVALID_LIST--"
    echowarn "$err_msg" >&2; logger_warning "$err_msg"
  }

  all_list="${all_list#"${all_list%%[![:space:]]*}"}"
  all_list="${all_list%"${all_list##*[![:space:]]}"}"
  printf '%s\n' "$all_list"
}

add_restore_entry() {
  local mode="${1:-}" chain="${2:-}" line
  shift 2 || return 1; [ -n "$chain" ] || return 1

  case "$mode" in
    append) line="-A $chain $*" ;;
    insert) line="-I $chain 1 $*" ;;
    *)      return 1 ;;
  esac

  RESTORE_BUFFER="${RESTORE_BUFFER}${line}${SKEEN_NL}"

  if [ "$mode" = "append" ] && [ "$chain" = "${counted_chain:-}" ]; then
    rule_count=$((rule_count + 1))
  fi
}

add_restore_rule() { add_restore_entry append "$@"; }

add_restore_insert_rule() { add_restore_entry insert "$@"; }

ensure_restore_rule() {
  local table="${1:-}" mode="${2:-}" chain="${3:-}"; shift 3

  if [ "$check_only" = "1" ]; then
    local rule="-A $chain $*" gid="" group_file
    case "$SKEEN_NL$verify_snapshot$SKEEN_NL" in *"$SKEEN_NL$rule$SKEEN_NL"*) return 0 ;; esac
    # iptables -S can print numeric owners and canonical hexadecimal marks.
    case " $* " in *" --gid-owner $SKEEN_PROC "*)
      for group_file in "$ENTWARE_DIR/etc/group" /etc/group; do
        [ -r "$group_file" ] || continue
        gid="$(awk -F: -v name="$SKEEN_PROC" '$1==name && $3~/^[0-9]+$/ { print $3; exit }' "$group_file")"
        [ -z "$gid" ] || break
      done ;;
    esac
    if printf '%s\n' "$verify_snapshot" | awk -v rule="$rule" -v chain="$chain" -v gid="$gid" -v group="$SKEEN_PROC" '
      function normalize(s,   f,n,i,v) { n=split(s,f," "); s=f[1]; for (i=2; i<=n; i++) {
        v=f[i]; if (f[i-1]=="--gid-owner" && gid!="" && (v==gid || v==(gid "-" gid))) v=group
        if (f[i-1]=="--mark") { v=tolower(v); sub(/\/0xffffffff$/, "", v); sub(/^0x0+/, "0x", v); if (v=="0x") v="0x0" }
        s=s " " v }; return s }
      BEGIN { expected=normalize(rule) }; $1=="-A" && $2==chain && normalize($0)==expected { found=1; exit }
      END { exit !found }'; then return 0; fi
    verify_detail="missing jump in snapshot: $rule"
    return 1
  fi
  if ! "$ipt" -w -t "$table" -C "$chain" "$@" >/dev/null 2>&1; then
    case "$mode" in
      append) add_restore_rule "$chain" "$@" || return 1 ;;
      insert) add_restore_insert_rule "$chain" "$@" || return 1 ;;
      *)      return 1 ;;
    esac
    rules_changed=1
  fi
}

declare_restore_chain() {
  local chain="${1:-}" declaration
  [ -n "$chain" ] || return 1

  declaration=":${chain} - [0:0]"
  case "${SKEEN_NL}${RESTORE_CHAINS_BUFFER:-}${SKEEN_NL}" in
    *"${SKEEN_NL}${declaration}${SKEEN_NL}"*) return 0 ;;
  esac

  RESTORE_CHAINS_BUFFER="${RESTORE_CHAINS_BUFFER}${declaration}${SKEEN_NL}"
  RESTORE_BUFFER="${RESTORE_BUFFER}-F ${chain}${SKEEN_NL}"
}

add_restore_direct_rule() {
  local chain="${1:-}"; shift

  if [ "$SKEEN_KILLSWITCH_ENABLED" = "1" ] && [ "$chain" = "$CHAIN_PREROUTING" ]; then
    add_restore_rule "$chain" "$@" -g "$CHAIN_DIRECT"
  else
    add_restore_rule "$chain" "$@" -j ACCEPT
  fi
}

add_skeen_rules() {
  local chain="${1:-}" type="${2:-}" protocols="${3:-}"

  case "$type" in
  "chain_direct")
    [ "$SKEEN_KILLSWITCH_ENABLED" = "1" ] || return 0
    declare_restore_chain "$CHAIN_DIRECT" || return 1
    add_restore_rule "$CHAIN_DIRECT" -j MARK \
      --set-xmark "$KILLSWITCH_DIRECT_MARK/$KILLSWITCH_DIRECT_MARK" || return 1
    add_restore_rule "$CHAIN_DIRECT" -j CONNMARK \
      --save-mark --nfmask "$KILLSWITCH_DIRECT_MARK" --ctmask "$KILLSWITCH_DIRECT_MARK" || return 1
    add_restore_rule "$CHAIN_DIRECT" -j ACCEPT
    ;;

  "chain_socket")
    declare_restore_chain "$CHAIN_DIVERT" || return 1
    add_restore_rule "$CHAIN_DIVERT" -j MARK --set-mark "$TABLE_MARK" || return 1
    add_restore_rule "$CHAIN_DIVERT" -j ACCEPT
    ;;

  "ctdir_reply") add_restore_direct_rule "$chain" -m conntrack --ctdir REPLY ;;

  "socket")
    case " $protocols " in *" tcp "*)
      add_restore_rule "$chain" -p tcp -m socket --transparent -g "$CHAIN_DIVERT" ;;
    esac
    ;;

  "intercept_dns")
    for proto in $protocols; do
      if [ "$SKEEN_INTERCEPT_DNS_ENABLED" = "1" ]; then
        add_restore_rule "$chain" -p "$proto" --dport "$DNS_PORT" -j TPROXY --on-ip "$PROXY_IP" \
          --on-port "$SKEEN_TPROXY_PORT" --tproxy-mark "$TABLE_MARK"
      else
        add_restore_direct_rule "$chain" -p "$proto" --dport "$DNS_PORT"
      fi
    done
    ;;

  "exclude_set")
    if [ "$SKEEN_EXCLUDE_PORT" = "1" ]; then
      for proto in $protocols; do
        add_restore_direct_rule "$chain" -p "$proto" -m set --match-set "$PORT_EXCLUDE_SET" dst || return 1
      done
    fi

    local fakeip_range="" fakeip_opt=""
    case "$IP_VERSION" in
      4) fakeip_range="${SKEEN_FAKEIP_RANGE4:-}" ;;
      6) fakeip_range="${SKEEN_FAKEIP_RANGE6:-}" ;;
    esac

    if [ -n "$fakeip_range" ]; then fakeip_opt="! -d $fakeip_range"; fi
    # shellcheck disable=SC2086
    add_restore_direct_rule "$chain" $fakeip_opt -m set --match-set "${NET_EXCLUDE_SET}${IP_VERSION}" dst
    ;;

  "intercept_fakeip")
    if [ "$SKEEN_INTERCEPT_FAKEIP" = "1" ]; then
      add_restore_direct_rule "$chain" -m set ! --match-set "$FAKEIP_INTERCEPT_SET${IP_VERSION}" dst
    elif [ "$SKEEN_INTERCEPT_FAKEIP" = "2" ]; then
      add_restore_direct_rule "$chain" -m set --match-set "$FAKEIP_CLIENTS_MAC_SET" src \
        -m set ! --match-set "$FAKEIP_INTERCEPT_SET${IP_VERSION}" dst
    fi
    ;;

  "tproxy")
    for proto in $protocols; do
      conntrack_opt=""
      [ "$proto" = "tcp" ] && conntrack_opt="-m conntrack --ctstate NEW"

      # shellcheck disable=SC2086
      add_restore_rule "$chain" -p "$proto" $conntrack_opt -j TPROXY --on-ip "$PROXY_IP" \
        --on-port "$SKEEN_TPROXY_PORT" --tproxy-mark "$TABLE_MARK" || return 1
    done
    ;;

  "proxy_router_dns")
    for proto in $protocols; do
      add_restore_rule "$chain" -p "$proto" --dport "$DNS_PORT" -j ACCEPT || return 1
    done
    ;;

  "proxy_router_mark")
    for proto in $protocols; do
      add_restore_rule "$chain" -p "$proto" -j MARK --set-mark "$TABLE_MARK" || return 1
    done
    ;;
  esac
}

set_chain_rules() {
  local chain="${1:-}" protocols="${2:-}"
  local proto kind counted_chain="$chain" rule_count=0

  declare_restore_chain "$chain" || return 1

  case "$chain" in
  "$CHAIN_PREROUTING")
    for kind in chain_direct chain_socket ctdir_reply socket intercept_dns \
      exclude_set intercept_fakeip tproxy; do
      add_skeen_rules "$chain" "$kind" "$protocols" || return 1
    done
    ;;

  "$CHAIN_PREROUTING_OUTPUT")
    for kind in socket tproxy; do
      add_skeen_rules "$chain" "$kind" "$protocols" || return 1
    done
    ;;

  "$CHAIN_OUTPUT")
    for kind in ctdir_reply proxy_router_dns exclude_set proxy_router_mark; do
      add_skeen_rules "$chain" "$kind" "$protocols" || return 1
    done
    ;;

  "$CHAIN_DNS_REDIRECT")
    for proto in $protocols; do
      add_restore_rule "$chain" -p "$proto" -i 'br+' \
        -m pkttype --pkt-type unicast --dport "$DNS_PORT" \
        -j REDIRECT --to-ports "$SKEEN_REDIRECT_DNS_PORT" || return 1
    done
    ;;

  "$CHAIN_KEENDNS")
    add_restore_rule "$chain" -j ACCEPT || return 1
    ;;

  "$CHAIN_TUN")
    add_restore_rule "$chain" -i opkgtun+ -j ACCEPT || return 1
    add_restore_rule "$chain" -o opkgtun+ -j ACCEPT || return 1
    ;;
  esac

  add_restore_rule "$chain" -m comment --comment "skeen_ready:$rule_count" -j RETURN
}

set_chain_jumps() {
  local ipt="${1:-}" table="${2:-}" parent="${3:-}" chain="${4:-}" check_only="${5:-0}"

  case "$chain" in
    "$CHAIN_PREROUTING")
      local rule=""
      if [ "$SKEEN_KILLSWITCH_ENABLED" = "1" ]; then
        rule="-i $SKEEN_POLICY_SEGMENT"
      else
        [ -z "$SKEEN_MARK_POLICY" ] || rule="-m connmark --mark $SKEEN_MARK_POLICY"
      fi
      # shellcheck disable=SC2086
      ensure_restore_rule "$table" append "$parent" $rule \
        -m conntrack ! --ctstate INVALID -g "$chain" || return 1
      ;;

    "$CHAIN_PREROUTING_OUTPUT")
      ensure_restore_rule "$table" append "$parent" -i lo \
        -m mark --mark $TABLE_MARK -g "$chain" || return 1
    ;;

    "$CHAIN_OUTPUT")
      ensure_restore_rule "$table" append "$parent" -m owner ! --gid-owner $SKEEN_PROC \
        -m conntrack ! --ctstate INVALID -g "$chain" || return 1
      ;;

    "$CHAIN_TUN")
      ensure_restore_rule "$table" append INPUT  -i 'opkgtun+' -j "$chain" || return 1
      ensure_restore_rule "$table" append OUTPUT -o 'opkgtun+' -j "$chain" || return 1
      ;;

    "$CHAIN_DNS_REDIRECT")
      local mark_option=""
      if [ "$SKEEN_REDIRECT_DNS_USE_POLICY" = "1" ] && [ -n "$SKEEN_MARK_POLICY" ]; then
        mark_option="-m mark --mark $SKEEN_MARK_POLICY"
        # Ignore the direct bit (0x20000000) set in mangle before nat runs.
        if [ "$SKEEN_KILLSWITCH_ENABLED" = "1" ]; then mark_option="$mark_option/0xdfffffff"; fi
      fi
      # shellcheck disable=SC2086
      ensure_restore_rule "$table" insert "$parent" $mark_option -j "$chain" || return 1
      ;;

    "$CHAIN_KEENDNS")
      ensure_restore_rule "$table" insert "$parent" \
        -m mark --mark "$TABLE_MARK" -j "$chain" || return 1
      ;;

    *) return 1 ;;
  esac

  return 0
}

chain_ready() {
  local ipt="${1:-}" table="${2:-}" chain="${3:-}" protocols="${4:-}" diagnose="${5:-0}"
  local rules detail pony=""

  if [ "$diagnose" = "1" ]; then rules="$verify_snapshot"
  else rules="$("$ipt" -w -t "$table" -S "$chain" 2>/dev/null)" || return 1; fi
  detail="$(printf '%s\n' "$rules" | awk -v chain="$chain" '
    $1=="-N" && $2==chain { exists=1 }
    $1=="-A" && $2==chain { c++; m=$(NF-2); gsub(/"/,"",m) }
    END {
      if (c>1 && m==("skeen_ready:" (c-1))) exit 0
      if (!c && !exists) printf "chain missing"
      else printf "rules=%d, last marker field=%s", c, (m=="" ? "(none)" : m)
      exit 1
    }')" || {
    [ "$diagnose" != "1" ] || verify_detail="readiness mismatch in $chain: $detail"
    return 1
  }

  skeen_subchain_rules_count() {
    local target="${1:-}" expected="${2:-}" rules count
    if [ "$diagnose" = "1" ]; then rules="$verify_snapshot"
    else rules="$("$ipt" -w -t "$table" -S "$target" 2>/dev/null)" || return 1; fi
    count="$(printf '%s\n' "$rules" | awk -v p="-A $target " '
      index($0,p)==1 { c++ } END { print c+0 }')" || return 1
    [ "$count" != "$expected" ] || return 0
    [ "$diagnose" != "1" ] || verify_detail="rule count mismatch in $target: expected=$expected actual=$count"
    return 1
  }

  if [ "$table" = "mangle" ] && [ "$chain" = "$CHAIN_PREROUTING" ]; then
    if [ "$SKEEN_KILLSWITCH_ENABLED" = "1" ]; then
      skeen_subchain_rules_count "$CHAIN_DIRECT" 3 || return 1
    fi
    case " $protocols " in *" tcp "*) pony="$CHAIN_DIVERT" ;; esac
  fi

  [ -n "$pony" ] || return 0
  skeen_subchain_rules_count "$pony" 2
}

# Return values: 0 = chain ready, 2 = chain rebuilt, 3 = intentionally skipped, 1 = error.
prepare_chain() {
  local ipt="${1:-}" table="${2:-}" parent="${3:-}" chain="${4:-}" protocols="${5:-}" rc

  if chain_ready "$ipt" "$table" "$chain" "$protocols"; then
    set_chain_jumps "$ipt" "$table" "$parent" "$chain"; return $?
  fi

  set_chain_rules "$chain" "$protocols"
  rc=$?; case "$rc" in 0) rules_changed=1 ;; 2) return 3 ;; *) return 1 ;; esac

  set_chain_jumps "$ipt" "$table" "$parent" "$chain" || return 1; return 2
}

apply_table() (
  local ipt="${1:-}" table="${2:-}" hook_table="${3:-}" restore_cmd protocols="tcp udp"
  local rc=0 chain_rc=0 rules_changed=0 chains="" active_chains="" entry
  local stage=prepare verify_detail="" verify_snapshot

  case "$ipt" in iptables|ip6tables) restore_cmd="${ipt}-restore" ;; *) return 1 ;; esac
  case "$table" in nat|mangle|filter) ;; *) return 0 ;; esac

  case "$table" in
    mangle)
      [ "$SKEEN_FIREWALL_MODE" = "tproxy" ] || return 0
      chains="PREROUTING:$CHAIN_PREROUTING"
      if [ "$SKEEN_PROXY_ROUTER" = "1" ]; then
        chains="$chains PREROUTING:$CHAIN_PREROUTING_OUTPUT OUTPUT:$CHAIN_OUTPUT"
      fi
      [ "$ipt" != "iptables" ] || chains="$chains INPUT:$CHAIN_KEENDNS"
      ;;
    nat)
      [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ] || return 0
      chains="PREROUTING:$CHAIN_DNS_REDIRECT"
      ;;
    filter)
      [ "$SKEEN_TUN_ENABLED:$ipt" = "1:iptables" ] || return 0
      chains=":$CHAIN_TUN"
      ;;
  esac

  SKEEN_NL='
'
  RESTORE_BUFFER=""; RESTORE_CHAINS_BUFFER=""

  # shellcheck disable=SC2329
  prepare_chains() {
    for entry in $chains; do
      chain_rc=0
      prepare_chain "$ipt" "$table" "${entry%%:*}" "${entry#*:}" "$protocols" || chain_rc=$?
      case "$chain_rc" in
        0|2) active_chains="${active_chains:+$active_chains }$entry" ;;
        3) [ "${entry#*:}" = "$CHAIN_KEENDNS" ] && continue; return 1 ;;
        *) return 1 ;;
      esac
    done
  }
  trace_cmd prepare_chains || rc=$?

  # One restore transaction per table: all managed chains and buffered parent rules are submitted together.
  # shellcheck disable=SC2329
  commit_chains() {
    printf '*%s\n%s%sCOMMIT\n' "$table" "$RESTORE_CHAINS_BUFFER" "$RESTORE_BUFFER" |
      "$restore_cmd" --noflush
  }
  if [ "$rc" = "0" ] && [ "$rules_changed" = "1" ]; then
    stage=restore; trace_cmd commit_chains || rc=$?
  fi

  # All managed chains use the same rule-count/readiness verification.
  # shellcheck disable=SC2329
  verify_chain() {
    chain_ready "$ipt" "$table" "$2" "$protocols" 1 &&
      set_chain_jumps "$ipt" "$table" "$1" "$2" 1
  }

  # shellcheck disable=SC2329
  verify_chains() {
    verify_snapshot="$("$ipt" -w -t "$table" -S 2>&1)" || {
      verify_detail="cannot read table snapshot${verify_snapshot:+: $verify_snapshot}"
      return 1
    }
    for entry in $active_chains; do
      verify_chain "${entry%%:*}" "${entry#*:}" || return 1
    done
    if [ "$rules_changed" = "1" ] || [ "${firewall_attempt:-}" = "2" ]; then
      log_firewall_update "$ipt" "$hook_table" "$rules_changed"
    fi
    return 0
  }

  if [ "$rc" = "0" ]; then stage=verify; trace_cmd verify_chains && return 0; fi

  log_firewall_error "$SKEEN_FIREWALL_MODE/$table/$ipt $stage${firewall_attempt:+ attempt=$firewall_attempt}${verify_detail:+: $verify_detail}"
  return 1
)

release_version_ge5() {
  local major
  major="$(ndmc -c "show version" | awk '/release:/ {print $2}' | cut -d'.' -f1)"

  if [ "$major" -lt 5 ]; then
    echoerr "--RELEASE_VERSION_KEENETICOS_IS_LOWER_THAN--" && return 1
  fi
}

tun_create() {
  local opkgtun_ip="${1:-}"
  local opkgtun_desc="${2:-}"
  local opkgtun_name="OpkgTun0"
  local inface_list opkgtun_ids opkgtun_name_lower

  if [ -z "$opkgtun_ip" ] || [ -z "$opkgtun_desc" ]; then
    echomsg "--USE_THE_FOLLOWING_FORMAT_TO_CREATE_AN_OP--"
    echomsg "--SKEEN_TUN_CREATE_IPV4_NAME--"
    return
  fi

  case "$opkgtun_desc" in
  [!A-Za-z0-9_-]*)
    exiterr "--INVALID_NAME_ALLOWED_CHARACTERS_A_Z_A_Z--"
    ;;
  esac

  if ! is_valid_ipv4 "$opkgtun_ip"; then
    echoerr "--INVALID_IPV4_ADDRESS_SPECIFIED--"
    return
  fi
  opkgtun_ip="${opkgtun_ip%%/*}"

  inface_list="$(ndmc -c show interface)"

  if echo "$inface_list" |
    grep -q "^[[:space:]]*description:[[:space:]]*$opkgtun_desc$"; then
    echoerr "--INTERFACE_NAMED_OPKGTUN_DESC_ALREADY_EXI--"
    return
  fi

  if echo "$inface_list" |
    awk -v ip="$opkgtun_ip" '/^[[:space:]]*address:/ {
        sub(/.*: */, "", $0)
        if ($0 == ip) found=1
    }
    END { exit !found }'; then
    exiterr "--IP_ADDRESS_OPKGTUN_IP_IS_ALREADY_IN_USE--"
  fi

  opkgtun_ids="$(echo "$inface_list" |
    grep 'id:[[:space:]]*OpkgTun' |
    awk -F'OpkgTun' '{print $2}')"

  if [ -n "$opkgtun_ids" ]; then
    local i=0
    while printf '%s\n' "$opkgtun_ids" | grep -qx "$i"; do
      i=$((i + 1))
    done
    opkgtun_name="OpkgTun${i}"
  fi

  opkgtun_name_lower=$(echo "$opkgtun_name" | tr '[:upper:]' '[:lower:]')

  tun_delete_msg() {
    tun_delete "$opkgtun_desc"
    exiterr "--FAILED_TO_SET_1_THE_INTERFACE--"
  }

  ndmc -c interface "$opkgtun_name" || { echoerr "--FAILED_TO_CREATE_THE_INTERFACE--" && return; }
  ndmc -c interface "$opkgtun_name" description "$opkgtun_desc" || tun_delete_msg "description"
  ndmc -c interface "$opkgtun_name" ip address "${opkgtun_ip}/32" || tun_delete_msg "ip address"
  ndmc -c interface "$opkgtun_name" ip tcp adjust-mss pmtu || tun_delete_msg "ip tcp adjust-mss pmtu"
  ndmc -c ip route default "$opkgtun_ip" "$opkgtun_name" || tun_delete_msg "ip route default"
  ndmc -c interface "$opkgtun_name" ip global auto || tun_delete_msg "ip global auto"
  ndmc -c interface "$opkgtun_name" up && ndmc -c system configuration save

  echook "--OPKGTUN_INTERFACE_NAMED_OPKGTUN_DESC_WAS--"
  local opkgtun_name_display interface_name_display
  # Referenced by the interface-instructions translation.
  # shellcheck disable=SC2034
  opkgtun_name_display="$(green "\"$opkgtun_name_lower\"")"
  # Referenced by the interface-instructions translation.
  # shellcheck disable=SC2034
  interface_name_display="$(yellow "\"interface_name\"")"
  echo "--OPKGTUN_INTERFACE_NAME_INSTRUCTIONS--"
}

tun_delete() {
  local opkgtun_desc="${1:-}"
  local opkgtun_name

  if [ -z "$opkgtun_desc" ]; then
    echoerr "--PLEASE_SPECIFY_THE_NAME_OF_THE_OPKGTUN_I--"
    echomsg "--SKEEN_TUN_DELETE_NAME--"
    return
  fi

  if ndmc -c show interface |
    grep -q "^[[:space:]]*description:[[:space:]]*$opkgtun_desc$"; then
    opkgtun_name=$(ndmc -c show interface | awk -v d="$opkgtun_desc" '
      /^[[:space:]]*interface-name:/ { iface=$0; sub(/.*: */, "", iface) }
      /^[[:space:]]*description:/   { desc=$0; sub(/.*: */, "", desc); if(desc==d){print iface; exit} }')

    case "$opkgtun_name" in
    OpkgTun[0-9]*)
      ndmc -c no interface "$opkgtun_name" || { echoerr "--FAILED_TO_DELETE_THE_INTERFACE--" && return; }
      ndmc -c system configuration save
      echook "--INTERFACE_OPKGTUN_NAME_HAS_BEEN_SUCCESSF--"
      ;;
    *)
      echoerr "--INTERFACE_NAME_OPKGTUN_NAME_NOT_OPKGTUN--"
      echoerr "--YOU_CAN_ONLY_DELETE_AN_OPKGTUN_INTERFACE--"
      ;;
    esac
  else
    echoerr "--INTERFACE_NAMED_OPKGTUN_DESC_DOES_NOT_EX--"
  fi
}

tun_list() {
  local opkgtun_list
  opkgtun_list="$(ndmc -c show interface | awk '/^Interface, name = "OpkgTun/ {p=1} /^Interface, name =/ && !/^Interface, name = "OpkgTun/ {p=0} p')"
  [ -z "$opkgtun_list" ] && echomsg "--NO_OPKGTUN_INTERFACES_FOUND--" || echo "$opkgtun_list"
}

refresh_skeen_run_script() {
  local temp_script
  create_run_dir || return 1
  temp_script="$(mktemp "$RUN_DIR/.skeen-script.XXXXXX")" || return 1
  if cp "$SKEEN_SCRIPT" "$temp_script" && chmod 700 "$temp_script" && mv -fT "$temp_script" "$SKEEN_RUN_SCRIPT"; then
    return 0
  fi
  rm -f "$temp_script"
  return 1
}

log_err_save_runtime_conf() { echoerr "--FAILED_TO_SAVE_RUNTIME_CONFIG_TO_FIREWALL_RUNTIME_CONFIG--"; }

log_err_save_hook_file() { echoerr "--FAILED_TO_SAVE_NETFILTER_HOOK_TO_FIREWALL_HOOK_FILE--"; }

emit_kv() { printf '%s="%s"\n' "$1" "$2"; }

emit_vars() { local name; for name in "$@"; do eval "emit_kv \"\$name\" \"\${$name-}\""; done; }

write_atomic_config() {
  local target="$1" render_fn="$2" tmp_conf
  tmp_conf="${target}.tmp.$$"
  if "$render_fn" > "$tmp_conf" && mv -f "$tmp_conf" "$target"; then return 0; fi
  rm -f "$tmp_conf"; log_err_save_runtime_conf; return 1
}

write_firewall_runtime_config_header() {
  echo "# Runtime config (generated at $(date))"
  emit_kv SKEEN_SCRIPT_VERSION "$SKEEN_VERSION"
}

write_firewall_dns_exports() {
  emit_vars SKEEN_REDIRECT_DNS_ENABLED SKEEN_REDIRECT_DNS_PORT \
    SKEEN_REDIRECT_DNS_USE_POLICY SKEEN_FAKEIP_RANGE4 SKEEN_FAKEIP_RANGE6
}

write_firewall_hook_header() {
  local tp="" x
  for x in ${1:-}; do tp="${tp:+$tp|}$x"; done
  printf '#!/bin/sh\n# %s v%s firewall hook\n' "$SKEEN_NAME" "$SKEEN_VERSION"
  # shellcheck disable=SC2016
  [ -n "$tp" ] && printf 'case "$type" in %s) ;; *) exit 0 ;; esac\n' "$tp" || printf 'exit 0\n'
  if [ -n "${2:-}" ]; then
    # shellcheck disable=SC2016
    printf 'case "$table" in %s) ;; *) exit 0 ;; esac\n' "$2"
  else printf 'exit 0\n'; fi
}

write_firewall_skeen_run_script() {
  local use_ram=1
  if [ ! -f "$SKEEN_RUN_SCRIPT" ] || [ ! -r "$SKEEN_RUN_SCRIPT" ] || [ ! -x "$SKEEN_RUN_SCRIPT" ] ||
    files_differ "$SKEEN_SCRIPT" "$SKEEN_RUN_SCRIPT"; then
    if ! refresh_skeen_run_script; then
      rm -f "$SKEEN_RUN_SCRIPT"
      use_ram=0
    fi
  fi

  printf 'skeen_script="%s"\n' "$SKEEN_SCRIPT"
  if [ "$use_ram" = 1 ]; then
    printf 'if [ -f "%s" ] && [ -r "%s" ] && [ -x "%s" ]; then\n  skeen_script="%s"\nfi\n' \
      "$SKEEN_RUN_SCRIPT" "$SKEEN_RUN_SCRIPT" "$SKEEN_RUN_SCRIPT" "$SKEEN_RUN_SCRIPT"
  fi
  printf '"%s" apply_firewall netfilter "%s"\nexit 0\n' "\$skeen_script" "\$table"
}

ipset_cleanup() {
  for set_name in "$@"; do
    [ -n "$set_name" ] || continue
    ipset destroy "$set_name" 2>/dev/null || ipset flush "$set_name" 2>/dev/null || true
  done
}

prepare_firewall() {
  local complete_msg msg_opkgtun exclude_ports

  echomsg "--PREPARING_A_FIREWALL--"

  complete_msg="--FIREWALL_PREPARATION_IS_COMPLETE--"

  trace_cmd get_singbox_config

  # shellcheck disable=SC2329
  detect_firewall_mode() {
    local line inbound_type port network ifname tproxy_network=""
    SKEEN_TPROXY_PORT=""; SKEEN_TUN_ENABLED=0

    while IFS= read -r line; do
      [ -n "$line" ] || continue

      inbound_type=$(jsonfilter -s "$line" -e '$.type' 2>/dev/null)

      case "$inbound_type" in
        tproxy)
          if [ -z "$SKEEN_TPROXY_PORT" ]; then
            port=$(jsonfilter -s "$line" -e '$.listen_port' 2>/dev/null)
            if [ -n "$port" ]; then
              SKEEN_TPROXY_PORT="$port"
              network=$(jsonfilter -s "$line" -e '$.network' 2>/dev/null)
              tproxy_network="${network:-tcp udp}"
            fi
          fi
          ;;
        tun)
          if [ "$SKEEN_TUN_ENABLED" = "0" ]; then
            ifname=$(jsonfilter -s "$line" -e '$.interface_name' 2>/dev/null)
            # Used by the detected-mode translation.
            # shellcheck disable=SC2034
            case "$ifname" in *opkgtun*) SKEEN_TUN_ENABLED=1; msg_opkgtun=" + tun" ;; esac
          fi
          ;;
      esac
    done <<EOF
$(jsonfilter -i "$SINGBOX_CONFIG" -e '@.inbounds[*]' 2>/dev/null)
EOF

    if [ "$SKEEN_TUN_ENABLED" = "1" ]; then
      for i in /sys/class/net/opkgtun*; do
        [ -r "$i/tx_queue_len" ] || continue
        read -r tx_queue_len < "$i/tx_queue_len" || continue
        [ "$tx_queue_len" = "2000" ] || ip link set dev "${i##*/}" txqueuelen 2000
      done
    fi

    [ -z "$SKEEN_TPROXY_PORT" ] || test_port_free "$SKEEN_TPROXY_PORT" || return 1

    if [ -n "$SKEEN_TPROXY_PORT" ] && [ "$tproxy_network" = "tcp udp" ]; then
      SKEEN_FIREWALL_MODE="tproxy"
    elif [ "$SKEEN_TUN_ENABLED" = "1" ]; then
      SKEEN_FIREWALL_MODE="tun"
    else
      SKEEN_FIREWALL_MODE="none"
    fi

    cyan "--DETECTED_FIREWALL_MODE_SKEEN_FIREWALL_MO--"
    return 0
  }
  trace_cmd detect_firewall_mode

  # shellcheck disable=SC2329
  wait_hotspot_chain() { [ "$SKEEN_FIREWALL_MODE" != "none" ] && wait_for_hotspot_prerouting_mangl_chain; }
  trace_cmd wait_hotspot_chain; trace_cmd get_firewall_config

  case "${NETWORK_IPV6}:${FIREWALL_PROXY_IPV6}" in
    1:1|0:0) ;; 0:1|*:1) FIREWALL_PROXY_IPV6=0; echowarn "--IPV6_PROXY_SKIPPED_STACK_FORCE_DISABLED--" ;;
    0:*) ;; *) trace_cmd no_isp_ipv6 || echowarn "--IPV6_STACK_ACTIVE_PROXY_DISABLED--" ;;
  esac

  # shellcheck disable=SC2329
  detect_dns_mode() {
    SKEEN_INTERCEPT_DNS_ENABLED="0"; SKEEN_REDIRECT_DNS_ENABLED="0"; SKEEN_REDIRECT_DNS_PORT=""
    SKEEN_FAKEIP_RANGE4=""; SKEEN_FAKEIP_RANGE6=""

    if has_dns_servers; then
      local msg_dns_detect="--DETECTED_DNS_CONFIGURATION--"
      if [ "$FIREWALL_REDIRECT_DNS_ENABLED" = "1" ]; then
        if [ -z "$FIREWALL_REDIRECT_DNS_PORT" ]; then
          local msg_err="--DNS_REDIRECT_ENABLED_BUT_PORT_IS_MISSING--"
          echoerr "$msg_err"; logger_error "$msg_err"; return 1
        fi
        test_port_free "$FIREWALL_REDIRECT_DNS_PORT" || return 1
        SKEEN_REDIRECT_DNS_ENABLED="1"
        SKEEN_REDIRECT_DNS_PORT="$FIREWALL_REDIRECT_DNS_PORT"
        SKEEN_REDIRECT_DNS_USE_POLICY="$FIREWALL_REDIRECT_DNS_USE_POLICY"
        [ "$SKEEN_FIREWALL_MODE" = "none" ] && SKEEN_FIREWALL_MODE="dns"
        cyan "$msg_dns_detect redirect"
      fi

      if [ "$FIREWALL_REDIRECT_DNS_ENABLED" = "1" ] && [ "$FIREWALL_INTERCEPT_DNS" = "1" ]; then
        echowarn "--DNS_REDIRECT_INTERCEPT_CONFLICT_USING_RE--"
      elif [ "$FIREWALL_INTERCEPT_DNS" = "1" ]; then
        case "$SKEEN_FIREWALL_MODE" in
        tproxy)
          SKEEN_INTERCEPT_DNS_ENABLED="1"
          cyan "$msg_dns_detect intercept"
        ;;
        *) echowarn "--DNS_INTERCEPT_DOES_NOT_WORK_IN_SKEEN_FIR--" ;;
        esac
      fi

      if [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ] || [ "$SKEEN_INTERCEPT_DNS_ENABLED" = "1" ]; then
        get_fakeip_ranges
      fi
    elif [ "$FIREWALL_REDIRECT_DNS_ENABLED" = "1" ] || [ "$FIREWALL_INTERCEPT_DNS" = "1" ]; then
      echowarn "--DNS_SETTINGS_PROVIDED_IN_SKEEN_NAME_BUT--"
    fi
  }
  trace_cmd detect_dns_mode

  # shellcheck disable=SC2329
  get_iptables_list() {
    local ipt_l=""; ip_l=""

    command -v iptables >/dev/null 2>&1 && ipt_l="iptables" && ip_l="4"

    if [ "$FIREWALL_PROXY_IPV6" = "1" ] && command -v ip6tables >/dev/null 2>&1; then
      ipt_l="${ipt_l:+$ipt_l }ip6tables"
      ip_l="${ip_l:+$ip_l }6"
    fi

    SKEEN_IPTABLES_LIST="$ipt_l" ; IPV_LIST="$ip_l"
  }
  trace_cmd get_iptables_list

  if [ -z "$SKEEN_IPTABLES_LIST" ]; then
    local msg_err="--NO_SUPPORTED_IPTABLES_FOUND--"
    echoerr "$msg_err"; logger_error "$msg_err"; return 1
  fi

  # shellcheck disable=SC2329
  render_firewall_runtime_config_0() {
    write_firewall_runtime_config_header
    emit_vars SKEEN_FIREWALL_MODE SKEEN_IPTABLES_LIST
    [ "$SKEEN_FIREWALL_MODE" = "tun" ] && emit_kv SKEEN_TUN_ENABLED "$SKEEN_TUN_ENABLED"
    if [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ]; then
      loading_modules xt_comment.ko || return 1
      [ "$SKEEN_REDIRECT_DNS_USE_POLICY" = "1" ] && SKEEN_MARK_POLICY="$(get_mark_policy)"
      emit_kv SKEEN_MARK_POLICY "${SKEEN_MARK_POLICY:-}"
      write_firewall_dns_exports
    fi
  }

  # shellcheck disable=SC2329
  write_firewall_hook_0() {
    create_run_dir || return 1
    write_atomic_config "$FIREWALL_RUNTIME_CONFIG" render_firewall_runtime_config_0
    {
      local tables="filter"
      if [ "$SKEEN_FIREWALL_MODE" = "dns" ]; then
        tables="nat"
      elif [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ]; then
        tables="filter|nat"
      fi
      write_firewall_hook_header "$SKEEN_IPTABLES_LIST" "$tables"
      write_firewall_skeen_run_script
    } >"$FIREWALL_HOOK_FILE" || { log_err_save_hook_file; return 1; }
    chmod +x "$FIREWALL_HOOK_FILE"
  }

  SKEEN_KILLSWITCH_ENABLED=0; SKEEN_POLICY_SEGMENT=""; SKEEN_MARK_POLICY=""
  [ "$POLICY_ENABLED" = "1" ] || SKEEN_REDIRECT_DNS_USE_POLICY=0
  local msg_err_seg="--KILLSWITCH_SEGMENT_REQUIRED--"
  local msg_err_ks_clean="--FAILED_TO_CLEAN_KILLSWITCH--"
  case "$SKEEN_FIREWALL_MODE:$FIREWALL_KILLSWITCH" in
    tproxy:1)
      SKEEN_POLICY_SEGMENT="$(printf '%s' "$POLICY_SEGMENT" | tr '[:upper:]' '[:lower:]')"
      case "$SKEEN_POLICY_SEGMENT" in br[0-9]|br[0-9][0-9]) ;;
      *) echoerr "$msg_err_seg"; return 1 ;; esac
      if [ ! -d "/sys/class/net/$SKEEN_POLICY_SEGMENT/bridge" ]; then
        echoerr "$msg_err_seg"; return 1
      fi
      SKEEN_KILLSWITCH_ENABLED=1
      ;;
    *)
      trace_cmd clean_killswitch || { echoerr "$msg_err_ks_clean"; return 1; }
      [ "$FIREWALL_KILLSWITCH" != "1" ] || echowarn "--KILLSWITCH_NOT_SUPPORTED_IN_MODE--"
      ;;
  esac

  case "$SKEEN_FIREWALL_MODE" in tun|dns) trace_cmd write_firewall_hook_0 || return 1 ;; esac

  [ "$SKEEN_FIREWALL_MODE" = "tproxy" ] || { echook "$complete_msg"; return 0; }

  cyan "--CHECKING_AND_LOADING_MODULES--"
  trace_cmd loading_modules || return 1

  if [ "$SKEEN_KILLSWITCH_ENABLED" = "1" ]; then
    local msg_err_policy="--FAILED_TO_DETECT_POLICY_ROUTING_TABLE--"
    SKEEN_MARK_POLICY="$(trace_cmd get_mark_policy "$SKEEN_POLICY_SEGMENT")" || {
      echoerr "$msg_err_policy"; return 1
    }
    case "$SKEEN_MARK_POLICY" in '') ;; 0x*)
      case "${SKEEN_MARK_POLICY#0x}" in
        ''|*[!0-9a-fA-F]*) echoerr "$msg_err_policy"; return 1 ;;
      esac ;; *) echoerr "$msg_err_policy"; return 1 ;;
    esac
    if [ -n "$SKEEN_MARK_POLICY" ] &&
      [ "$((SKEEN_MARK_POLICY & KILLSWITCH_DIRECT_MARK))" != 0 ]; then
      echoerr "--KILLSWITCH_POLICY_MARK_CONFLICT--"; return 1
    fi
    trace_cmd setup_killswitch || { echoerr "--FAILED_TO_SETUP_KILLSWITCH--"; return 1; }
    if [ "$NETWORK_IPV6" != "1" ]; then
      trace_cmd clean_killswitch 6 || { echoerr "$msg_err_ks_clean"; return 1; }
    fi
    cyan "--KILLSWITCH_ENABLED--"
  else
    SKEEN_MARK_POLICY="$(trace_cmd get_mark_policy)"
    if [ "$POLICY_ENABLED" != "1" ]; then
      cyan "--SEGMENT_DISABLED_ON_SKEEN_JSON--"
    elif [ -z "$POLICY_SEGMENT" ]; then
      echowarn "--SEGMENT_NAME_NOT_SET--"
    elif [ -z "$SKEEN_MARK_POLICY" ]; then
      echowarn "--SEGMENT_POLICY_POLICY_SEGMENT_IS_NOT_AVA--"
    else
      cyan "--SEGMENT_POLICY_ROUTING_POLICY_SEGMENT--"
      SKEEN_POLICY_SEGMENT="$POLICY_SEGMENT"
    fi
    [ -n "$SKEEN_MARK_POLICY" ] || echowarn "--FULL_DEVICE_ROUTING_YOU_CAN_CONFIGURE_TH--"
  fi

  SKEEN_PROXY_ROUTER="0"
  [ "$FIREWALL_PROXY_ROUTER" = "1" ] && SKEEN_PROXY_ROUTER="1"

  # shellcheck disable=SC2329
  prepare_port_set() {
    local exclude_ports

    SKEEN_EXCLUDE_PORT="0"
    exclude_ports="$(get_validate_ports "exclude" "$(json_get_array '@.firewall.exclude.port')")"

    setup_port_set() {
      local name_set="${1:-}" ports="${2:-}"
      shift 2

      {
        printf 'create %s bitmap:port range 0-65535\nflush %s\n' "$name_set" "$name_set"
        [ -n "$ports" ] && printf '%s\n' "$ports" | awk -v s="$name_set" '{for(i=1;i<=NF;i++) print "add",s,$i}'
        for p in "$@"; do printf 'del %s %s\n' "$name_set" "$p"; done
      } | ipset restore -!
    }

    if [ -n "$exclude_ports" ]; then
      SKEEN_EXCLUDE_PORT="1"
      setup_port_set "$PORT_EXCLUDE_SET" "$exclude_ports" 80 443
    fi
  }
  trace_cmd prepare_port_set

  # shellcheck disable=SC2329
  prepare_net_ipset() {
    local tool done4=0 done6=0

    setup_net_ipset() {
      local ipver="${1:-}" family="${2:-}"
      local name_set="${NET_EXCLUDE_SET}${ipver}"

      {
        printf 'create %s hash:net family %s\nflush %s\n' "$name_set" "$family" "$name_set"
        get_exclude_addresses "$ipver" | awk -v s="$name_set" '{for(i=1;i<=NF;i++) print "add",s,$i}'
      } | ipset restore -!
    }

    for tool in $SKEEN_IPTABLES_LIST; do
      case "$tool" in *iptables*)
        if [ "$done4" = "0" ]; then setup_net_ipset 4 inet; done4=1; fi ;; esac
      if [ "$FIREWALL_PROXY_IPV6" = "1" ]; then
        case "$tool" in *ip6tables*)
          if [ "$done6" = "0" ]; then setup_net_ipset 6 inet6; done6=1; fi ;; esac
      fi
    done
  }
  trace_cmd prepare_net_ipset

  SKEEN_INTERCEPT_FAKEIP="0"
  # shellcheck disable=SC2329
  prepare_fakeip_ipset() {
    setup_fakeip_ipset() {
      local err_msg="" temp_file rc=0

      if [ ! -f "$FAKEIP_INTERCEPT_FILE" ]; then
        touch "$FAKEIP_INTERCEPT_FILE" || {
          err_msg="--ERROR_CREATING_FILE_FAKEIP_INTERCEPT_FIL--"
          logger_error "$err_msg"; echoerr "$err_msg"; return 1
        }
      fi

      temp_file=$(mktemp) || {
        err_msg="--ERROR_CREATING_TEMPORARY_FILE_FOR_IPSET--"
        logger_error "$err_msg"; echoerr "$err_msg"; return 1
      }

      {
        printf 'create %s4 hash:net family inet maxelem 65536\n' "$FAKEIP_INTERCEPT_SET"
        [ -n "${SKEEN_FAKEIP_RANGE4:-}" ] && printf 'add %s4 %s\n' "$FAKEIP_INTERCEPT_SET" "$SKEEN_FAKEIP_RANGE4"
        if [ "$FIREWALL_PROXY_IPV6" = "1" ]; then
          printf 'create %s6 hash:net family inet6 maxelem 65536\n' "$FAKEIP_INTERCEPT_SET"
          [ -n "${SKEEN_FAKEIP_RANGE6:-}" ] && printf 'add %s6 %s\n' "$FAKEIP_INTERCEPT_SET" "$SKEEN_FAKEIP_RANGE6"
        fi

        if [ -s "$FAKEIP_INTERCEPT_FILE" ]; then
          awk -v S="$FAKEIP_INTERCEPT_SET" -v V6="$FIREWALL_PROXY_IPV6" '
            { sub(/#.*/, ""); gsub(/^[ \t]+|[ \t]+$/, "") }
            $0 == "" { next }
            /:/  { if (V6 == "1") print "add", S "6", $0; next }
                { print "add", S "4", $0 }
          ' "$FAKEIP_INTERCEPT_FILE"
        fi
      } > "$temp_file" || {
        rm -f "$temp_file"
        echoerr "--ERROR_WRITING_TO_TEMPORARY_FILE_FOR_IPSE--"
        return 1
      }

      ipset restore -! < "$temp_file"
      rc=$?; rm -f "$temp_file"; return "$rc"
    }

    setup_fakeip_clients_mac_ipset() {
      local clients_mac="${1:-}" ok_macs="" mac restore_rc=0 err_msg=""

      clients_count=0; invalid_macs=""

      { IFS= read -r ok_macs; IFS= read -r invalid_macs; IFS= read -r clients_count; } <<EOF
      $(printf '%s\n' "$clients_mac" | LC_ALL=C awk '{
        sub(/\r$/,"");sub(/#.*/,"");gsub(/[[:space:]]/,"");if($0=="")next;low=tolower($0)
        if(low~/^[0-9a-f][0-9a-f](:[0-9a-f][0-9a-f]){5}$/){ok=ok?ok" "low:low;n++}else bad=bad?bad", "$0:$0
      }END{printf "%s\n%s\n%d\n",ok,bad,n+0}')
EOF
      : "${clients_count:=0}"

      {
        printf 'create %s hash:mac maxelem 100 -!\nflush %s\n' "$FAKEIP_CLIENTS_MAC_SET" "$FAKEIP_CLIENTS_MAC_SET"
        if [ -n "$ok_macs" ]; then for mac in $ok_macs; do printf 'add %s %s\n' "$FAKEIP_CLIENTS_MAC_SET" "$mac"; done; fi
      } | ipset restore -! >/dev/null 2>&1
      restore_rc=$?

      if [ "$restore_rc" -ne 0 ]; then
        echoerr "--FAILED_TO_RESTORE_FAKEIP_CLIENTS_MAC--"
        ipset_cleanup "$FAKEIP_CLIENTS_MAC_SET"; return 2
      fi

      if [ "$clients_count" -gt 0 ]; then return 0; fi

      ipset_cleanup "$FAKEIP_CLIENTS_MAC_SET"
      return 1
    }

    if [ "$SKEEN_INTERCEPT_DNS_ENABLED" = "1" ] || [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ]; then
      if setup_fakeip_ipset; then
        SKEEN_INTERCEPT_FAKEIP="1"
        local clients_mac use_clients

        load_skeen_config_values use_clients '@.firewall.intercept.fakeip.use_clients' 1
        [ "$use_clients" = "1" ] && clients_mac="$(json_get_array '@.firewall.intercept.fakeip.clients')"

        if [ -n "$clients_mac" ]; then
          local mac_rc=0

          setup_fakeip_clients_mac_ipset "$clients_mac"
          mac_rc=$?

          # shellcheck disable=SC2034
          local clients_mac_count="--FAKEIP_CLIENT_COUNT--"

          case "$mac_rc" in 0) SKEEN_INTERCEPT_FAKEIP="2" ;; 1|2) ;; esac

          [ -n "$invalid_macs" ] && echowarn "--INVALID_MAC_ADDRESS--"
        fi
        cyan "--FAKEIP_INTERCEPTION_ENABLED_CLIENTS_MAC--"
      else
        echoerr "--FAILED_TO_CONFIGURE_FAKEIP_INTERCEPTION--"
      fi
    else
      ipset_cleanup "${FAKEIP_INTERCEPT_SET}4" "${FAKEIP_INTERCEPT_SET}6"
      echowarn "--FAKEIP_INTERCEPT_SINGBOX_DNS_NOT_CONFIGURED--"
    fi
  }
  [ "$FIREWALL_INTERCEPT_FAKEIP" = "1" ] && trace_cmd prepare_fakeip_ipset

  # shellcheck disable=SC2329
  render_firewall_runtime_config() {
    write_firewall_runtime_config_header
    emit_vars SKEEN_FIREWALL_MODE SKEEN_TPROXY_PORT SKEEN_MARK_POLICY SKEEN_IPTABLES_LIST \
      SKEEN_EXCLUDE_PORT SKEEN_INTERCEPT_FAKEIP SKEEN_INTERCEPT_DNS_ENABLED \
      SKEEN_TUN_ENABLED SKEEN_PROXY_ROUTER SKEEN_POLICY_SEGMENT SKEEN_KILLSWITCH_ENABLED
    write_firewall_dns_exports
  }

  # shellcheck disable=SC2329
  write_firewall_hook() {
    create_run_dir || return 1
    write_atomic_config "$FIREWALL_RUNTIME_CONFIG" render_firewall_runtime_config
    {
      local hook_tables="mangle"
      [ "$SKEEN_TUN_ENABLED" = "1" ] && hook_tables="${hook_tables}|filter"
      [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ] && hook_tables="${hook_tables}|nat"
      write_firewall_hook_header "$SKEEN_IPTABLES_LIST" "$hook_tables"
      write_firewall_skeen_run_script
    } >"$FIREWALL_HOOK_FILE" || { log_err_save_hook_file; return 1; }
    chmod +x "$FIREWALL_HOOK_FILE"
  }
  trace_cmd write_firewall_hook

  echook "$complete_msg"
}

apply_firewall() {
  local hook_table="${1:-}" w iptables eth_subnets set_name table
  local tables="" needs_routes=0 apply_failed=0  family_rc family_failed

  if [ "$CALLER" = "netfilter" ]; then import_runtime_config || return 1; fi

  for w in $SKEEN_IPTABLES_LIST; do
    case "$w" in iptables|ip6tables) : ;;
    *)
      local iptables_display="${w:-unknown}"
      local msg_err="--UNKNOWN_IPTABLES_IPTABLES--"
      logger_error "$msg_err"; echoerr "$msg_err"; return 1
    ;;
    esac
  done

  # Build one table list. Every enabled feature is handled by apply_table.
  [ "$SKEEN_FIREWALL_MODE" != "tproxy" ] || tables="mangle"
  [ "$SKEEN_REDIRECT_DNS_ENABLED" != "1" ] || tables="${tables}${tables:+ }nat"
  if [ "$SKEEN_TUN_ENABLED" = "1" ]; then tables="${tables}${tables:+ }filter"; fi

  [ -n "$tables" ] || return 0

  if [ -n "$hook_table" ]; then
    case " $tables " in *" $hook_table "*) tables="$hook_table" ;; *) return 0 ;; esac
  fi
  case " $tables " in *" mangle "*) needs_routes=1 ;; esac

  echomsg "--APPLYING_FIREWALL_RULES--"
  [ -d "$RUN_DIR" ] || create_run_dir || return 1

  for iptables in $SKEEN_IPTABLES_LIST; do
    (
      family_failed=0
      flock -x 8 || exit 1
      case "$iptables" in
        iptables)  IP_VERSION="4"; PROXY_IP="127.0.0.1" ;;
        ip6tables) IP_VERSION="6"; PROXY_IP="::1" ;;
      esac

      if [ "$needs_routes" = "1" ]; then
        trace_cmd check_and_set_route_rules || exit $?
        if [ -f "$WAIT_ROUTE_FILE" ]; then
          eth_subnets="$(get_all_wan_ips "$IP_VERSION")"
          set_name="${NET_EXCLUDE_SET}${IP_VERSION}"
          if [ -n "$eth_subnets" ]; then
            printf '%s\n' "$eth_subnets" | LC_ALL=C awk -v s="$set_name" '{for(i=1;i<=NF;i++)if(!a[$i]++)print "add",s,$i,"-!"}' |
              ipset restore -! >/dev/null 2>&1 || family_failed=1
          fi
        fi
      fi

      for table in $tables; do
        [ "$table" != "filter" ] || [ "$iptables" = "iptables" ] || continue
        trace_cmd apply_table "$iptables" "$table" "$hook_table" || family_failed=1
      done
      exit "$family_failed"
    ) 8>>"$RUN_DIR/firewall-$iptables.lock" || {
      family_rc=$?; case "$family_rc:$apply_failed" in
      2:0) apply_failed=2 ;; 2:*) ;; *) apply_failed=1 ;; esac
    }
  done

  [ "$apply_failed" = "0" ] || return "$apply_failed"
  [ "$needs_routes" = "1" ] && [ -f "$WAIT_ROUTE_FILE" ] && rm -f "$WAIT_ROUTE_FILE"
  echook "--FIREWALL_RULES_APPLIED_SUCCESSFULLY--"
}

netfilter_event() (
  local table="${1:-}" pending_dir pending processing queued rc firewall_attempt

  case "$table" in nat|mangle|filter) ;; *) return 0 ;; esac

  create_run_dir || return 1
  pending_dir="$RUN_DIR/netfilter-pending"
  mkdir -p "$pending_dir" || return 1

  : > "$pending_dir/$table" || return 1

  exec 8>>"$RUN_DIR/netfilter-dispatch.lock" || return 1
  flock -x 8 || return 1

  while :; do
    queued=0

    for pending in "$pending_dir/filter" "$pending_dir/mangle" "$pending_dir/nat"; do
      [ -f "$pending" ] || continue

      table="${pending##*/}"
      processing="$pending_dir/.processing-$table-$$"

      mv -f "$pending" "$processing" || continue
      queued=1

      firewall_attempt=1
      apply_firewall "$table" || { rc=$?
        if [ "$rc" != "2" ]; then firewall_attempt=2;
          apply_firewall "$table" || true
        fi
      }

      rm -f "$processing"
    done

    [ "$queued" = "1" ] || break
  done
)

clean_firewall() {
  if [ -n "$is_check_update" ] && [ "$is_check_update" -eq 1 ]; then
    if [ -x "$SKEEN_RUN_SCRIPT" ]; then
      "$SKEEN_RUN_SCRIPT" clean_firewall update
    else
      "$SKEEN_SCRIPT" clean_firewall update
    fi
    return 0
  fi

  echo "$DELIMETER"
  echomsg "--CLEANING_FIREWALL_RULES--"

  clean_table() {
    local ipt="${1:-}" table="${2:-}" rules commands
    rules="$("$ipt" -w -t "$table" -S 2>/dev/null)" || return 0
    commands="$(printf '%s\n' "$rules" | awk \
      -v t="$table" -v pre="$CHAIN_PREROUTING" -v direct="$CHAIN_DIRECT" -v div="$CHAIN_DIVERT" \
      -v pre_out="$CHAIN_PREROUTING_OUTPUT" -v out="$CHAIN_OUTPUT" -v tun="$CHAIN_TUN" \
      -v dns="$CHAIN_DNS_REDIRECT" -v kdns="$CHAIN_KEENDNS" '
      BEGIN {
        if (t == "filter") {
          parent[tun, "INPUT"] = parent[tun, "OUTPUT"] = managed[tun] = 1
        } else if (t == "nat") {
          parent[dns, "PREROUTING"] = managed[dns] = 1
        } else if (t == "mangle") {
          parent[pre, "PREROUTING"] = parent[div, "PREROUTING"] = managed[pre] = managed[div] = 1
          parent[out, "OUTPUT"] = managed[out] = 1
          parent[kdns, "INPUT"] = managed[kdns] = 1
          parent[pre_out, "PREROUTING"] = managed[pre_out] = 1
          managed[direct] = 1
        }
      }
      $1 == "-N" && ($2 in managed) { chains[++n] = $2 }
      $1 == "-A" && NF >= 4 {
        if (($(NF-1) == "-j" || $(NF-1) == "-g") && (($NF, $2) in parent || ($NF in managed))) {
          sub(/^-A /, "-D "); print; next
        }
      }
      END {
        for (i = 1; i <= n; i++) print "-F", chains[i]
        for (i = 1; i <= n; i++) print "-X", chains[i]
      }')" || return 1
    [ -n "$commands" ] || return 0
    printf '*%s\n%s\nCOMMIT\n' "$table" "$commands" | "${ipt}-restore" --noflush
  }

  # 1. tables cleanup
  clean_tables() {
    local ipt_cmd cleanup_failed=0
    clean_table iptables filter || cleanup_failed=1
    for ipt_cmd in iptables ip6tables; do
      clean_table "$ipt_cmd" nat || cleanup_failed=1
      clean_table "$ipt_cmd" mangle || cleanup_failed=1
    done
    if [ "$cleanup_failed" != 0 ]; then
      echoerr "--FAILED_TO_CLEAN_FIREWALL_RULES--"; return 1
    fi
  }
  trace_cmd clean_tables

  # 2. routing cleanup
  set_sysctl_if_diff() {
    local path="$1" val="$2" cur=""
    [ -w "$path" ] || return 0; read -r cur <"$path" 2>/dev/null || return 0
    [ "$cur" = "$val" ] && return 0; printf '%s\n' "$val" >"$path" 2>/dev/null || return 0
  }

  clean_routing() {
    for ip_ver in 4 6; do
      ip -"$ip_ver" rule del pref "$TABLE_RULE_PRIORITY" fwmark "$TABLE_MARK" lookup "$TABLE_RULE_ID" >/dev/null 2>&1 || true
      ip -"$ip_ver" route flush table "$TABLE_RULE_ID" 2>/dev/null

      case "$ip_ver" in
        4) set_sysctl_if_diff /proc/sys/net/ipv4/ip_forward 0 ;;
        6) set_sysctl_if_diff /proc/sys/net/ipv6/conf/all/forwarding 0 ;;
      esac
    done
  }
  trace_cmd clean_routing

  # 3. ipset cleanup
  clean_ipsets() {
    local sets remaining set_name commands attempt

    for attempt in batch fallback; do
      sets="$(ipset list -n 2>/dev/null)" || { ipset_cleanup "$@"; return; }
      remaining="$(printf '%s\n' "$sets" | awk -v managed="$*" '
        BEGIN { n=split(managed, names, " "); for (i=1; i<=n; i++) wanted[names[i]]=1 }
        $0 in wanted { print }
      ')" || { ipset_cleanup "$@"; return; }
      [ -n "$remaining" ] || return 0
      # shellcheck disable=SC2086
      if [ "$attempt" = fallback ]; then ipset_cleanup $remaining; return; fi
      commands="$(printf '%s\n' "$remaining" | awk '{ print "destroy", $0 }')" || return 1
      if printf '%s\n' "$commands" | ipset restore -! 2>/dev/null; then return 0; fi
    done
  }
  if command -v ipset >/dev/null 2>&1; then
    trace_cmd clean_ipsets "${NET_EXCLUDE_SET}4" "${FAKEIP_INTERCEPT_SET}4" \
      "${NET_EXCLUDE_SET}6" "${FAKEIP_INTERCEPT_SET}6" "$PORT_EXCLUDE_SET" "$FAKEIP_CLIENTS_MAC_SET"
  fi

  # 4. cleanup hook & runtime
  rm -f "$FIREWALL_HOOK_FILE" "$FIREWALL_RUNTIME_CONFIG" 2>/dev/null

  echook "--FIREWALL_CLEANUP_COMPLETED--"
}

manage_ipv6() {
  local action="${1:-}" ipv6_backup_file="$RUN_DIR/ipv6_backup.conf"

  [ -f /proc/net/if_inet6 ] || return 0

  _read_sys() {
    local val="unknown"; [ -r "$1" ] && read -r val < "$1" 2>/dev/null || true
    printf '%s' "$val"
  }

  case "$action" in
    backup|disable)
      create_run_dir || return 1
      local base="/proc/sys/net/ipv6/conf"
      {
        for key in accept_ra autoconf forwarding; do
          printf '%s=%s\n' "$key" "$(_read_sys "$base/all/$key")"
        done

        for path in "$base"/*/disable_ipv6; do
          [ -f "$path" ] || continue
          iface="${path%/*}"; iface="${iface##*/}"
          printf '%s=%s\n' "$iface" "$(_read_sys "$path")"
        done
      } >"$ipv6_backup_file" || {
        echowarn "--FAILED_TO_BACKUP_IPV6_SETTINGS--"; return 1
      }

      if [ "$action" = "disable" ]; then
        for p in accept_ra autoconf forwarding; do
          printf '0\n' >"/proc/sys/net/ipv6/conf/all/$p" 2>/dev/null || true
        done

        for p in /proc/sys/net/ipv6/conf/*/disable_ipv6; do
          [ -f "$p" ] && printf '1\n' >"$p" 2>/dev/null || true
        done
      fi
      ;;
    restore)
      [ -f "$ipv6_backup_file" ] || return 0

      base="/proc/sys/net/ipv6/conf"
      while IFS='=' read -r key value; do
        case "$key" in ''|\#*) continue ;; esac
        case "$value" in ''|unknown) continue ;; esac

        case "$key" in
          accept_ra|autoconf|forwarding) target="$base/all/$key" ;;
          *) target="$base/$key/disable_ipv6" ;;
        esac

        [ -f "$target" ] && printf '%s\n' "$value" >"$target" 2>/dev/null || true
      done < "$ipv6_backup_file"

      rm -f "$ipv6_backup_file" 2>/dev/null || true
      ;;
  esac

  return 0
}

apply_sysctl_network_tuning() {
  # TProxy/TUN (needed for TUN/TProxy)
  sysctl -q -w \
    net.ipv4.ip_forward=1 \
    net.ipv4.conf.all.src_valid_mark=0 \
    net.ipv4.conf.all.rp_filter=0 \
    net.ipv4.conf.default.rp_filter=0 \
    net.ipv4.conf.all.route_localnet=1 \
    net.ipv4.conf.lo.route_localnet=1 \
    net.ipv4.ip_nonlocal_bind=1

  if [ "${NETWORK_IPV6:-0}" != "1" ]; then
    manage_ipv6 disable
  else
    local fwd6="/proc/sys/net/ipv6/conf/all/forwarding" fwd6_val=""
    case "${FIREWALL_PROXY_IPV6:-0}" in 1) fwd6_val=1 ;; *) fwd6_val=0 ;; esac
    [ -w "$fwd6" ] && printf '%s\n' "$fwd6_val" >"$fwd6" 2>/dev/null || true
  fi

  [ "$NETWORK_TUNING" = "1" ] || return 0

  # Interface Queues & Keep Alive & Latency / TCP Behavior
  sysctl -q -w \
    net.core.netdev_max_backlog=2000 \
    net.core.somaxconn=256 \
    net.ipv4.tcp_keepalive_time=120 \
    net.ipv4.tcp_keepalive_probes=6 \
    net.ipv4.tcp_keepalive_intvl=30 \
    net.netfilter.nf_conntrack_tcp_timeout_established=1800 \
    net.netfilter.nf_conntrack_udp_timeout=60 \
    net.netfilter.nf_conntrack_udp_timeout_stream=180 \
    net.netfilter.nf_conntrack_checksum=0 \
    net.ipv4.tcp_fastopen=3 \
    net.ipv4.tcp_mtu_probing=1 \
    net.ipv4.tcp_slow_start_after_idle=0 \
    net.ipv4.tcp_sack=1 \
    net.ipv4.tcp_syncookies=1 \
    net.ipv4.tcp_tw_reuse=1 \
    net.ipv4.tcp_fin_timeout=30 \
    net.ipv4.tcp_timestamps=1 \
    net.ipv4.tcp_max_syn_backlog=256 \
    net.ipv4.tcp_max_tw_buckets=8192 \
    net.ipv4.ip_local_port_range="10000 60001"
}

get_ulimit_n() {
  if [ -r /proc/sys/fs/file-max ]; then
    file_max=$(cat /proc/sys/fs/file-max)
    ulimit_n=$((file_max / 2))
  else
    # shellcheck disable=SC3045
    ulimit_n=$(ulimit -Hn)
  fi

  [ "$ulimit_n" -lt 4096 ] && ulimit_n=4096

  echo "$ulimit_n"
}

start_singbox() {
  local step_us=50000 max_waits=200
  local status_start msg

  echomsg "--STARTING_SINGBOX_NAME--"

  # shellcheck disable=SC3045
  ulimit -n "$(get_ulimit_n)" || exiterr "--FAILED_TO_SET_ULIMIT_N--"

  start-stop-daemon -S -b -m -p "$SINGBOX_PID_FILE" -x "$SINGBOX_BIN" \
    -c "root:${SKEEN_PROC}" -- run -D "$WORK_DIR" -c "$SINGBOX_CONFIG"
  status_start=$?

  if [ $status_start -ne 0 ]; then
    rm -f "$SINGBOX_PID_FILE"
    msg="--FAILED_TO_START_SINGBOX_NAME--"
    echoerr "$msg"; logger_error "$msg"
    return 1
  fi

  while ! is_running && [ "$max_waits" -gt 0 ]; do
    usleep "$step_us"
    max_waits=$((max_waits - 1))
  done

  if ! is_running; then
    rm -f "$SINGBOX_PID_FILE"
    msg="--SINGBOX_NAME_DID_NOT_START_IN_TIME--"
    echoerr "$msg"; logger_error "$msg"
    return 1
  fi

  [ -s "$SINGBOX_PID_FILE" ] && renice -3 -p "$(cat "$SINGBOX_PID_FILE")" >/dev/null 2>&1

  echook "--SINGBOX_NAME_STARTED--"; logger_notice "--SINGBOX_NAME_STARTED--"
  return 0
}

start() {
  trace_cmd get_singbox_config

  local no_sb_found_msg="--SINGBOX_NAME_BINARY_NOT_FOUND_PLEASE_INS--"

  if [ "$CALLER" = "init" ]; then
    if get_service_api_config && [ "$SERVICE_API_AUTO_START" = "1" ]; then
      [ -f "$SERVICE_API_SCRIPT" ] && "$SERVICE_API_SCRIPT" start || true
    fi
    get_auto_start_config
    if [ "$AUTO_START_ENABLED" != "1" ]; then
      return 0
    fi
  elif [ ! -f "$SINGBOX_BIN" ]; then
    echoerr "$no_sb_found_msg"; press_any_key_to_menu 1
  elif is_running; then
    echook "--SINGBOX_NAME_ALREADY_STARTED--"; return 0
  elif [ "${on_restart:-}" != "1" ]; then
    ! trace_cmd check_config && press_any_key_to_menu 1
    echo "$DELIMETER"
  fi

  create_skeen_group; [ $? -eq 2 ] && echo "$DELIMETER"

  trace_cmd prepare_firewall || { [ "$SKEEN_FIREWALL_MODE" != "none" ] && press_any_key_to_menu 1; }

  trace_cmd apply_sysctl_network_tuning

  if [ "$CALLER" != "init" ] && [ "$SKEEN_FIREWALL_MODE" != "none" ]; then
    echo "$DELIMETER"
    trace_cmd apply_firewall || { trace_cmd clean_firewall; press_any_key_to_menu 1; }
  fi

  if [ ! -f "$SINGBOX_BIN" ]; then
    logger_error "$no_sb_found_msg";
  else
    echo "$DELIMETER"; trace_cmd start_singbox || {
      if [ "$CALLER" != "init" ]; then
        trace_cmd clean_firewall; press_any_key_to_menu 1
      fi
    }
  fi

  return 0
}

stop_singbox() {
  local step_us=50000 max_waits=100 msg

  echomsg "--STOPPING_SINGBOX_NAME--"

  if ! is_running; then
    rm -f "$SINGBOX_PID_FILE"
    echook "--SINGBOX_NAME_ALREADY_STOPPED--"
    return 0
  fi

  if ! start-stop-daemon -K -p "$SINGBOX_PID_FILE" >/dev/null 2>&1; then
    msg="--FAILED_TO_SEND_STOP_SIGNAL_TO_SINGBOX_NA--"
    echoerr "$msg"; logger_error "$msg"
    return 1
  fi

  while is_running && [ "$max_waits" -gt 0 ]; do
    usleep "$step_us"
    max_waits=$((max_waits - 1))
  done

  if is_running; then
    msg="--SINGBOX_NAME_DID_NOT_STOP_IN_TIME--"
    echoerr "$msg"; logger_error "$msg"
    return 1
  fi

  rm -f "$SINGBOX_PID_FILE"

  msg="--SINGBOX_NAME_STOPPED--"
  echook "$msg"; logger_notice "$msg"
  return 0
}

clean_killswitch_on_stop() {
  get_firewall_config
  if [ "$FIREWALL_KILLSWITCH" = "1" ] && [ "$FIREWALL_KILLSWITCH_DISABLE_ON_STOP" = "0" ]; then
    return 0
  fi
  trace_cmd clean_killswitch || { echoerr "--FAILED_TO_CLEAN_KILLSWITCH--"; return 1; }
}

stop() {
  if [ "$on_restart" != "1" ]; then
    if ! trace_cmd check_config; then press_any_key_to_menu 1; fi; echo "$DELIMETER"
  fi
  trace_cmd stop_singbox && trace_cmd clean_firewall || return 1

  if [ "$on_restart" = "1" ]; then
    echo "$DELIMETER"
  else
    manage_ipv6 restore
    clean_killswitch_on_stop || return 1
  fi
  return 0
}

kill_proc() {
  if ! is_running; then
    echook "--SINGBOX_NAME_IS_NOT_RUNNING--"
    rm -f "$SINGBOX_PID_FILE"
    clean_killswitch_on_stop; return $?
  fi

  echomsg "--KILLING_SKEEN_PROC--"
  if start-stop-daemon -K -s 9 -p "$SINGBOX_PID_FILE" >/dev/null 2>&1 &&
    clean_firewall; then
    rm -f "$SINGBOX_PID_FILE"
    clean_killswitch_on_stop || return 1
    echook "--SINGBOX_NAME_STOPPED_SUCCESSFULLY--"; return 0
  else
    echoerr "--FAILED_TO_FORCE_STOP_SINGBOX_NAME--"; return 1
  fi
}

version() {
  local sk_version sk_api_version sb_version
  get_singbox_config
  sk_version="$(get_current_version "skeen")"
  sk_api_version="$(get_current_version "skeen-api")"
  sb_version="$(get_current_version "sing")"
  { [ -z "$sk_api_version" ] && sk_api_version="$(red "--NOT_FOUND--")"; } || sk_api_version="$(cyan "$sk_api_version")"
  { [ -z "$sb_version" ] && sb_version="$(red "--NOT_FOUND--")"; } || sb_version="$(cyan "v${sb_version}")"
  if [ "$CALLER" = "cli" ]; then
    printf "${SKEEN_NAME}: %s\n" "$(cyan "v${sk_version}")"
    printf "${SKEEN_NAME} API: %s\n" "$(cyan "$sk_api_version")"
    printf "${SINGBOX_NAME}: %s\n" "$sb_version" && [ -f "$SINGBOX_BIN" ] &&
      $SINGBOX_BIN version | sed -nE '/^(Environment|Tags|Revision|CGO):/p'
  fi
}

switch_state() {
  if is_running; then
    stop
  else
    start
  fi
  press_any_key_to_menu
}

restart() {
  if ! trace_cmd check_config; then press_any_key_to_menu 1; fi
  echo "$DELIMETER"; on_restart=1
  trace_cmd stop || press_any_key_to_menu 1
  trace_cmd start || press_any_key_to_menu 1
  on_restart=0; press_any_key_to_menu
}

reload() {
  if ! trace_cmd check_config; then press_any_key_to_menu 1; fi; echo "$DELIMETER"
  trace_cmd get_singbox_config
  trace_cmd stop_singbox && trace_cmd start_singbox || return 1
}

proc_uptime() {
  local pid="${1:-}"
  local up stat runtime

  [ -r "/proc/$pid/stat" ] || return 1

  read -r up _ </proc/uptime
  read -r stat <"/proc/$pid/stat"
  stat="${stat#*) }"

  # shellcheck disable=SC2086
  set -- $stat

  runtime=$((${up%.*} - ${20:-0} / 100))

  printf "%dd %dh %dm\n" \
    $((runtime / 86400)) \
    $(((runtime % 86400) / 3600)) \
    $(((runtime % 3600) / 60))
}

status() {
  local pid mem_used mem_peak threads

  [ -f "$SINGBOX_PID_FILE" ] && pid="$(cat "$SINGBOX_PID_FILE")"

  printf '\033[1m%s\033[0m\n' "$SINGBOX_NAME"
  if [ -n "$pid" ]; then
    # shellcheck disable=SC2046
    set -- $(awk '$1=="VmRSS:"{r=$2} $1=="VmHWM:"{h=$2} $1=="Threads:"{t=$2} END{print r,h,t}' "/proc/$pid/status")
    mem_used="${1:-0}"
    mem_peak="${2:-0}"
    threads="${3:-0}"

    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--STATUS_S_N--" "running"
    printf 'PID: %s\n' "$pid"
    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--UPTIME_S_N--" "$(proc_uptime "$pid")"
    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--MEMORY_S_MB_PEAK_S_MB_N--" "$((mem_used / 1024))" "$((mem_peak / 1024))"
    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--THREADS_S_N--" "$threads"
    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--DESCRIPTORS_S_LIMIT_S_N--" "$(find "/proc/${pid}/fd" -type l 2>/dev/null | wc -l)" "$(awk '/Max open files/ {print $5}' "/proc/${pid}/limits" 2>/dev/null)"
  else
    # Translation placeholders supply the format specifiers at build time.
    # shellcheck disable=SC3045,SC2182
    printf "--STATUS_S_N--" "stopped"
  fi

  if [ -f "$SERVICE_API_SCRIPT" ]; then
    printf '\n\033[1m%s\033[0m\n' "$SKEEN_NAME API"
    "$SERVICE_API_SCRIPT" status
  fi
}

status_json() {
  local running="false" mode="unknown" sb_version="unknown" pid line version_data

  if [ -f "$SINGBOX_PID_FILE" ]; then
    IFS= read -r pid < "$SINGBOX_PID_FILE" 2>/dev/null
    [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && running="true"
  fi

  if [ -f "$FIREWALL_HOOK_FILE" ]; then
    while IFS='=' read -r line mode; do
      [ "$line" = "export SKEEN_FIREWALL_MODE" ] || continue
      mode="${mode#\"}"
      mode="${mode%\"}"
      break
    done < "$FIREWALL_HOOK_FILE"
    [ -z "$mode" ] && mode="unknown"
  fi

  if [ ! -f "$SINGBOX_RUN_VERSION" ]; then
    get_singbox_config ""
    sb_version="$(get_current_version "sing")"
  else
    IFS= read -r version_data < "$SINGBOX_RUN_VERSION" 2>/dev/null
    sb_version="${version_data##*|}"
  fi
  [ -z "$sb_version" ] && sb_version="unknown"

  printf '{"running":%s,"version":"%s","mode":"%s","sb_version":"%s"}\n' \
    "$running" "${SKEEN_VERSION:-unknown}" "$mode" "${sb_version:-unknown}"
}

print_aligned_table() {
  LC_ALL=C awk -v max_width="${1:-28}" -F'|' '
    function trim(s) { sub(/^[ \t]+/,"",s); sub(/[ \t]+$/,"",s); return s }
    function width(s) { gsub(/[\200-\277]/,"",s); return length(s) }
    function repeat(c,n,o,i) { for(i=0;i<n;i++) o=o c; return o }
    function border(i) { printf "+"; for(i=1;i<=columns;i++) printf "%s+",repeat("-",widths[i]+2); printf "\n" }
    function wrap(r,c,s,w,n,i,x,l) {
      n=split(s,w,/[ \t]+/); l=1
      for(i=1;i<=n;i++) {
        if(x=="") x=w[i]
        else if(width(x " " w[i])<=widths[c]) x=x " " w[i]
        else { wrapped[r,c,l++]=x; x=w[i] } }
      wrapped[r,c,l]=x; if(l>row_lines[r]) row_lines[r]=l }
    { rows=NR; if(NF>columns) columns=NF
      for(i=1;i<=NF;i++) { cells[NR,i]=trim($i); w=width(cells[NR,i]); if(w>max_width) w=max_width; if(w>widths[i]) widths[i]=w } }
    END {
      if(!rows) exit
      for(r=1;r<=rows;r++) for(c=1;c<=columns;c++) wrap(r,c,cells[r,c])
      border()
      for(r=1;r<=rows;r++) {
        for(l=1;l<=row_lines[r];l++) {
          printf "|"; for(c=1;c<=columns;c++) { v=wrapped[r,c,l]; printf " %s%s |",v,repeat(" ",widths[c]-width(v)) }
          printf "\n" }
        if(r==1) border() }
      border() }
  ' | while IFS= read -r line; do
        case "$line" in +*) cyan "$line" ;; "--PROTOCOL--"* | "--TABLE_STATE_COLUMN--"* | "--MARK--"* | "--COUNTER--"* | "--TCP_STATE--"*) cyan "$line" ;; *) printf '%s\n' "$line" ;; esac
      done
}

show_connstat() {
  local ct_count ct_max percent conntrack_report ct_summary mark_summary
  local conntrack_stats

  check_tty

  cyan_bold "--CONNECTION_DIAGNOSTICS--"
  printf '\n'
  if [ -r /proc/sys/net/netfilter/nf_conntrack_count ] && [ -r /proc/sys/net/netfilter/nf_conntrack_max ]; then
    if command -v conntrack >/dev/null 2>&1; then ct_count="$(conntrack -C 2>/dev/null)"; fi
    case "$ct_count" in
      '' | *[!0-9]*) ct_count="$(cat /proc/sys/net/netfilter/nf_conntrack_count 2>/dev/null)" ;;
    esac
    ct_max="$(cat /proc/sys/net/netfilter/nf_conntrack_max 2>/dev/null)"
    case "$ct_count:$ct_max" in
      *[!0-9:]* | :* | *: | *:0) echowarn "--CONNTRACK_TABLE_UNABLE_TO_READ_COUNT_MAX--" ;;
      *)
        percent="$(awk -v count="$ct_count" -v max="$ct_max" 'BEGIN { printf "%d", count * 1000 / max }')"
        # Translation placeholders supply the format specifiers at build time.
        # shellcheck disable=SC3045,SC2182
        printf "--CONNTRACK_TABLE_S_S_ENTRIES_S_S_FULL_N--" \
          "$ct_count" "$ct_max" "$((percent / 10))" "$((percent % 10))"
        ;;
    esac
  else
    echowarn "--CONNTRACK_TABLE_KERNEL_COUNT_MAX_COUNTER--"
  fi

  printf '\n'
  cyan_bold "--TRACKED_CONNTRACK_CONNECTIONS--"
  if command -v conntrack >/dev/null 2>&1; then
    conntrack_report="$(conntrack -L -o extended 2>/dev/null | awk '
      { proto=$3; state=(proto=="tcp" ? $6 : "—")
        mark="unmarked"
        for(i=1;i<=NF;i++) {
          if(proto!="tcp" && $i=="[UNREPLIED]") state="UNREPLIED"
          else if(proto!="tcp" && $i=="[ASSURED]") state="ASSURED"
          else if($i~/^mark=/) mark=substr($i,6) }
        count[proto "|" state]++; marks[mark]++ }
      END {
        for(key in count) {
          split(key,p,"|")
          printf "C|%s|%s|%s\n",p[1],p[2],count[key] }
        for(mark in marks) printf "M|%s|%s\n",mark,marks[mark] }
      ')"
    ct_summary="$(printf '%s\n' "$conntrack_report" |
      awk -F'|' '$1=="C" { print $2 "|" $3 "|" $4 }' |
      sort -t'|' -k1,1 -k2,2)"
    mark_summary="$(printf '%s\n' "$conntrack_report" |
      awk -F'|' '$1=="M" { print $2 "|" $3 }' |
      sort -t'|' -k2,2nr)"

    if [ -n "$ct_summary" ]; then
      { printf '%s\n' "--PROTOCOL_STATE_COUNT_MEANING--"
        printf '%s\n' "$ct_summary" | awk -F'|' '
        { s=$2
          if($1=="tcp") {
            if(s=="ESTABLISHED") m="--AWK_CONNTRACK_TCP_ESTABLISHED--"
            else if(s=="SYN_SENT") m="--AWK_WAITING_FOR_PEER_RESPONSE--"
            else if(s=="SYN_RECV") m="--AWK_WAITING_FOR_FINAL_HANDSHAKE--"
            else if(s=="FIN_WAIT") m="--AWK_CONNECTION_IS_CLOSING--"
            else if(s=="CLOSE_WAIT") m="--AWK_CONNTRACK_TCP_CLOSE_WAIT--"
            else if(s=="LAST_ACK") m="--AWK_WAITING_FOR_FINAL_CLOSE_ACKNOWLEDGEMENT--"
            else if(s=="TIME_WAIT") m="--AWK_RECENTLY_CLOSED_EXPIRES_AUTOMATICALLY--"
            else if(s=="CLOSE") m="--AWK_CONNTRACK_TCP_CLOSE--"
            else m="--AWK_CONNTRACK_TCP_OTHER--"
          } else if(s=="UNREPLIED") m=($1=="icmp" || $1=="icmpv6" ? "--AWK_CONNTRACK_ICMP_UNREPLIED--" : "--AWK_CONNTRACK_UNREPLIED--")
          else if(s=="ASSURED") m=($1=="icmp" || $1=="icmpv6" ? "--AWK_CONNTRACK_ICMP_ASSURED--" : "--AWK_CONNTRACK_ASSURED--")
          else if($1=="udp") m="--AWK_CONNTRACK_UDP--"
          else if($1=="icmp" || $1=="icmpv6") m="--AWK_CONNTRACK_ICMP--"
          else m="--AWK_CONNTRACK_OTHER--"
          printf "%s|%s|%s|%s\n",$1,s,$3,m }
        '
      } | print_aligned_table
    else
      echowarn "--CONNTRACK_RETURNED_NO_DATA_EMPTY_TABLE_O--"
    fi
  else
    echowarn "--CONNTRACK_UTILITY_MISSING_DETAILED_SUMMA--"
  fi

  printf '\n'
  cyan_bold "--CONNTRACK_EVENT_COUNTERS--"
  if command -v conntrack >/dev/null 2>&1; then
    conntrack_stats="$(conntrack -S 2>/dev/null | awk '
      { for(i=1;i<=NF;i++) { split($i,p,"="); if(p[1]!="cpu" && p[2]~/^[0-9]+$/) total[p[1]]+=p[2] } }
      END { for(key in total) print key,total[key] }
    ' | sort -k1,1)"
    if [ -n "$conntrack_stats" ]; then
      printf '%s\n' "$conntrack_stats" | awk '
        BEGIN { print "--AWK_COUNTER_VALUE_MEANING--" }
        $1=="insert_failed" {
          m="--AWK_NEW_ENTRIES_COULD_NOT_BE_ADDED_CHECK_IF--"
          m=m "" }
        $1=="early_drop" { m="--AWK_ENTRIES_EVICTED_EARLY_CHECK_IF_INCREASIN--" }
        $1=="drop" { m="--AWK_PACKETS_DROPPED_BY_CONNTRACK_CHECK_IF_IN--" }
        $1=="invalid" {
          m="--AWK_PACKETS_CLASSIFIED_INVALID_OFTEN_UNRELAT--"
          m=m "" }
        $1=="error" { m="--AWK_PROCESSING_ERRORS_CUMULATIVE_COMPARE_OVE--" }
        $1=="ignore" { m="--AWK_PACKETS_INTENTIONALLY_NOT_TRACKED_OFTEN--" }
        $1=="found" { m="--AWK_EXISTING_ENTRY_FOUND_INFORMATIONAL--" }
        $1=="insert" { m="--AWK_NEW_ENTRIES_INSERTED_INFORMATIONAL--" }
        $1=="search_restart" {
          m="--AWK_HASH_SEARCH_RESTARTED_USUALLY_INFORMATIO--"
          m=m "" }
        m!="" { print $1 "|" $2 "|" m; m="" }
      ' | print_aligned_table
    else
      echowarn "--COUNTER_DATA_IS_UNAVAILABLE--"
    fi
  else
    echowarn "--COUNTERS_UNAVAILABLE_WITHOUT_THE_CONNTRA--"
  fi

  printf '\n'
  cyan_bold "--CONNECTION_MARKS--"
  if [ -n "$mark_summary" ]; then
    printf '%s\n' "$mark_summary" | awk -F'|' '
      BEGIN { print "--AWK_MARK_DEC_HEX_COUNT_PURPOSE--" }
      { mark=$1; value=mark; count=$2
        if(mark=="unmarked") { value="--AWK_NONE--"; d="--AWK_NO_CONNTRACK_MARK--" }
        else {
          if(mark~/^[0-9]+$/) value=mark " / " sprintf("0x%x",mark+0)
          if(mark=="0" || mark=="0x0") d="--AWK_MARK_IS_NOT_SET--"
          else d="--AWK_OTHER_MARK_SOURCE_UNKNOWN_FROM_VALUE--" }
        printf "%s|%s|%s\n",value,count,d }
    ' | print_aligned_table
  else
    echo "--NO_MARKED_CONNECTIONS_AVAILABLE--"
  fi
}

update_state() {
  # Versions, URLs and stages are validated or constructed locally.
  printf '{"phase":"%s","current":"%s","latest":"%s","url":"%s","result":"%s","tag":"%s","first_install":%s}\n' \
    "${1:-}" "$installed" "$latest" "$release_url" "${2:-}" "$tag" "$first_install" > "$state.tmp" && mv -f "$state.tmp" "$state"
}

update_version_valid() {
  case "${1:-}" in *[!a-zA-Z0-9.-]*) return 1 ;; esac
  [ "${#1}" -le 80 ] && printf '%s\n' "$1" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9]+([.-][a-zA-Z0-9]+)*)?$'
}

update_current_version() {
  "${1:-}" version 9>&- 2>/dev/null | awk 'NR == 1 && $1 == "sing-box" && $2 == "version" {print $3}'
}

update_is_newer() {
  local current="$installed"
  # Podkop's executable reports X.Y.Z-pdk-rN, while its release uses X.Y.Z-rN.
  case "$repo:$current" in
    "$FORK_PDK_REPO":*-pdk-r*) current="${current%-pdk-r*}-r${current##*-pdk-r}" ;;
  esac
  local old_base="${current%%-*}" new_base="${latest%%-*}"
  [ "$current" != "$latest" ] || return 1
  if [ "$old_base" != "$new_base" ]; then
    [ "$(printf '%s\n' "$old_base" "$new_base" | sort -V | sed -n '2p')" = "$new_base" ]
    return
  fi
  # A stable upstream release supersedes its prereleases. Distribution
  # suffixes identify a fork and are ordered naturally within that channel.
  [ "$latest" = "$new_base" ] && return 0; [ "$current" = "$old_base" ] && return 1
  [ "$(printf '%s\n' "$current" "$latest" | sort -V | sed -n '2p')" = "$latest" ]
}

update_is_build_switch() {
  local installed_variant
  case "${installed#*-}" in
    skb|skb-*) installed_variant=skb ;;
    pdk-r*) installed_variant=pdk ;;
    lx|lx.*|lx-*) installed_variant=lx ;;
    *) installed_variant=official ;;
  esac
  [ "$installed_variant" != "${1:-}" ]
}

update_release() {
  local channel variant releases_url beta=0 prefix
  local config_path="$SKEEN_CONFIG"
  # Use the on-disk settings without initializing configs or touching the running service.
  local update_disk_config=1
  check_skeen_config >/dev/null 2>&1 || return 1
  get_update_config
  case "$component" in
    skeen)
      installed="$SKEEN_VERSION"
      [ "$UPDATE_SKEEN_ENABLED" = 1 ] || { update_state "done" "disabled"; return 1; }
      repo="jinndi/SKeen"; prefix="SKeen-v"; releases_url="$SKEEN_API_URL"
      asset="${SKEEN_SCRIPT_URL##*/}"
      case "$asset" in skeen|skeen_ru) ;; *) asset=skeen ;; esac
      target="$SKEEN_SCRIPT"
      ;;
    singbox)
      local external external_path
      external="$(jsonfilter -i "$config_path" -e '@.singbox.external.enabled' 2>/dev/null)"
      target="$SINGBOX_BIN_PATH"
      if [ "$external" = 1 ]; then
        external_path="$(jsonfilter -i "$config_path" -e '@.singbox.external.path' 2>/dev/null)"
        installed="$(update_current_version "${external_path:-/opt/bin/sing-box}")"
        update_version_valid "$installed" || installed=""
        update_state "done" "external"; return 1
      fi
      if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        first_install=true
      elif [ -f "$target" ] && [ ! -L "$target" ]; then
        installed="$(update_current_version "$target")"
        update_version_valid "$installed" || installed=""
      fi
      [ "$UPDATE_SINGBOX_ENABLED" = 1 ] || { update_state "done" "disabled"; return 1; }
      if [ "$first_install" = false ] && [ -z "$installed" ]; then
        update_state "done" "missing"
        return 1
      fi
      FORK_CHANNEL="${UPDATE_SINGBOX_CHANNEL:-official}"
      select_singbox_channel
      prefix=v; beta="$UPDATE_SINGBOX_BETA"
      releases_url="https://github.com/$repo/releases/latest"
      [ "$beta" != 1 ] || releases_url="https://github.com/$repo/releases.atom"
      ;;
  esac

  local version
  version="$(get_latest_version "$releases_url" "$beta")" || return 1
  update_version_valid "$version" || return 1
  latest="$version"; tag="$prefix$version"
  release_url="https://github.com/$repo/releases/tag/$tag"
  if [ "$first_install" = false ]; then
    if [ "$component" = singbox ] && update_is_build_switch "$variant"; then
      check_result=build_available
    elif ! update_is_newer; then
      update_state "done" "current"
      return 1
    fi
  fi

  if [ "$component" = singbox ]; then
    get_os_release; get_architecture
    select_singbox_asset "$latest" || return 1
    asset="$PKG_NAME"; format="$PKG_FORMAT"
  fi
}

update_validate() {
  local candidate_version expected_version="$latest"
  if [ "$component" = skeen ]; then
    sh -n "$stage/candidate"
    return
  fi
  case "$repo:$latest" in
    "$FORK_PDK_REPO":*-r*) expected_version="${latest%-r*}-pdk-r${latest##*-r}" ;;
  esac
  candidate_version="$(update_current_version "$stage/candidate")"
  [ "$candidate_version" = "$expected_version" ]
}

update_service() (
  umask 022
  if [ "$component" = singbox ]; then
    "$SKEEN_SCRIPT" "$1" update 9>&-
  else
    "$SKEEN_SCRIPT" "$1" 9>&-
  fi
)

update_refresh_script() {
  [ -f "$SKEEN_RUN_SCRIPT" ] || return 0
  refresh_skeen_run_script
}

update_prepare_payload() {
  local work_dir free_mb
  payload_stage="$stage"
  [ "$component" = singbox ] || return 0

  work_dir="$(select_singbox_work_dir "$required_mb")"
  mkdir -p "$work_dir" || return 1
  # The download and unpacking must fit without removing the installed binary.
  free_mb="$(free_space_mb "$work_dir")"
  if [ "${free_mb:-0}" -lt "$required_mb" ]; then
    update_state "done" "insufficient_space"
    return 1
  fi
  payload_stage="$(mktemp -d "$work_dir/.skeen-update.XXXXXX")"
}

update_prepare_candidate() {
  local candidate_size free_kb
  prepare_singbox_binary "$payload_stage/download" "$format" "$payload_stage" "$payload_stage/candidate" || return 1
  rm -f "$payload_stage/download" "$payload_stage/data.tar.gz"
  if [ "$payload_stage" != "$stage" ]; then
    candidate_size="$(wc -c < "$payload_stage/candidate")" || return 1
    free_kb="$(df -Pk "$stage" 2>/dev/null | awk 'NR == 2 && $4 ~ /^[0-9]+$/ {print $4}')"
    if [ "$(((candidate_size + 1023) / 1024))" -gt "${free_kb:-0}" ]; then
      update_state "done" "insufficient_space"
      return 1
    fi
    mv -f "$payload_stage/candidate" "$stage/candidate" || return 1
  fi
  chmod 755 "$stage/candidate" && update_validate
}

update_install() {
  local was_running=0 refresh_ok=1
  update_prepare_payload || return 1
  update_state "download"
  download_release_asset "$repo" "$tag" "$asset" -sS --max-time 600 --max-filesize 134217728 \
    -o "$payload_stage/download" || return 1
  update_state "prepare"
  update_prepare_candidate || return 1

  if [ "$first_install" = true ]; then
    update_state "install"
    # Link into the parent directory so an existing destination cannot be replaced.
    local prepared="$stage/${target##*/}"
    mv "$stage/candidate" "$prepared" && ln "$prepared" "${target%/*}" || return 1
    rm -f "$SINGBOX_RUN_VERSION"
    installed="$latest"
    update_state "done" "installed"
    return
  fi

  [ -f "$target" ] && [ ! -L "$target" ] || return 1
  if [ "$component" = skeen ]; then
    ln "$target" "$stage/previous" || return 1
  fi
  update_state "install"
  if is_running; then
    was_running=1
    if ! update_service stop || is_running; then
      if ! is_running && ! update_service start; then update_state "done" "recovery"; fi
      return 1
    fi
  fi
  if ! mv -f "$stage/candidate" "$target"; then
    if [ "$was_running" = 1 ] && ! update_service start; then update_state "done" "recovery"; fi
    return 1
  fi
  rm -f "$SINGBOX_RUN_VERSION"
  if [ "$component" = singbox ]; then
    installed="$(update_current_version "$target")"
    if [ "$was_running" = 1 ]; then
      update_state "restart"
      if ! update_service start || ! sleep 3 || ! is_running; then
        update_state "done" "restart_failed"
        return
      fi
    fi
    update_state "done" "installed"
    return
  fi

  update_refresh_script || refresh_ok=0
  if [ "$was_running" = 1 ] || [ "$refresh_ok" = 0 ]; then
    update_state "restart"
    if [ "$refresh_ok" = 0 ] || ! update_service start || ! sleep 3 || ! is_running; then
      update_state rollback
      stop_singbox || true
      if ! mv -f "$stage/previous" "$target"; then
        keep_stage=1; update_state "done" "recovery"; return 0
      fi
      rm -f "$SINGBOX_RUN_VERSION"
      if update_refresh_script &&
        { [ "$was_running" = 0 ] || { update_service start && sleep 3 && is_running; }; }; then
        update_state "done" "rolled_back"
      else
        update_state "done" "recovery"
      fi
      return 0
    fi
  fi
  installed="$latest"
  update_state "done" "installed"
}

update_worker() (
  local repo target asset format=binary stage payload_stage required_mb keep_stage=0
  local failure="check_failed" check_result=available
  # HUP is also ignored by the launcher until the worker takes over.
  trap '' HUP; trap ':' TERM
  # The worker may outlive the API process and owns descriptor 9 until exit.
  trap '[ -z "$payload_stage" ] || [ "$payload_stage" = "$stage" ] || rm -rf "$payload_stage";
    [ "$keep_stage" = 1 ] || [ -z "$stage" ] || rm -rf "$stage";
    if ! grep -q '\''"phase":"done"'\'' "$state"; then update_state "done" "$failure"; fi' EXIT
  stage="$(mktemp -d "$ENTWARE_DIR/bin/.skeen-update.XXXXXX")" || return 1
  update_release || return 1
  local release_plan="$tag|$repo|$asset"
  [ "$first_install" = false ] || release_plan="$release_plan|install"
  [ "$check_result" != build_available ] || release_plan="$release_plan|switch|$installed"
  if [ "$operation" = check ]; then
    printf '%s\n' "$release_plan" > "$plan" || return 1
    update_state "done" "$check_result"
  else
    [ "$expected" = "$release_plan" ] || { update_state "done" "release_changed"; return 1; }
    failure="install_failed"
    update_install
  fi
)

lock_updates() {
  command -v flock >/dev/null 2>&1 || { lock_error=missing_flock; return 1; }
  # Restrict new lock files without changing the caller's umask for installation.
  if ! (umask 077; mkdir -p "$DASH_UPDATE_DIR"); then
    lock_error=update_dir_failed
    return 1
  fi
  local previous_umask; previous_umask="$(umask)"
  umask 077
  if ! command exec 9>> "$DASH_UPDATE_DIR/lock"; then
    umask "$previous_umask"
    lock_error=update_lock_failed
    return 1
  fi
  umask "$previous_umask"

  flock -n -E 75 9
  case "$?" in
    0) return 0 ;;
    75) lock_error=busy ;;
    *) lock_error=update_lock_failed ;;
  esac
  return 1
}

start_dashboard_update() {
  local operation="$1" component="$2" requested="$3" expected
  local first_install=false
  local installed="" latest="" release_url="" tag=""
  local state="$DASH_UPDATE_DIR/$component.json" plan="$DASH_UPDATE_DIR/$component.plan"
  case "$operation" in check|apply) ;; *) return 1 ;; esac
  case "$component" in skeen|singbox) ;; *) return 1 ;; esac
  umask 077
  local result lock_error
  result="$(
    lock_updates || { echo "$lock_error"; exit 1; }
    if [ "$operation" = apply ]; then
      IFS= read -r expected < "$plan" 2>/dev/null || { echo check_required; exit 1; }
      [ "${expected%%|*}" = "$requested" ] || { echo check_required; exit 1; }
    fi
    if ! rm -f "$plan" || ! update_state "$operation"; then
      echo update_state_failed; exit 1
    fi
    trap '' HUP
    # Redirect the outer background subshell so it cannot hold the API pipe open.
    (update_worker) </dev/null >/dev/null 2>&1 &
    echo started
  )"
  printf '%s\n' "${result:-update_lock_failed}"
  [ "$result" = started ]
}

update_core() (
  local observed_version cli_payload_dir=""
  cli_lock_updates || return 1
  trap '[ -z "$cli_payload_dir" ] || rm -rf "$cli_payload_dir"' EXIT
  trap 'exit 130' INT TERM HUP
  observed_version="$(get_current_version sing 9>&-)"
  [ -n "$observed_version" ] || observed_version="--CURRENT_VERSION_NOT_INSTALLED--"
  if [ "$observed_version" != "$1" ]; then
    echowarn "--UPDATE_INSTALLED_VERSION_CHANGED--"
    return 1
  fi

  get_os_release
  get_architecture
  update_version_valid "$latest_version" || return 1
  download_singbox "$UPDATE_SINGBOX_BETA" "$latest_version" update || return 1
  if is_running; then on_restart=1 stop 9>&- || return 1; fi
  install_singbox || return 1
  echook "--SINGBOX_NAME_CORE_HAS_BEEN_SUCCESSFULLY--"
)

cli_lock_updates() {
  local lock_error
  if ! lock_updates; then
    case "$lock_error" in
      busy) echowarn "--UPDATE_ALREADY_RUNNING--" ;;
      missing_flock) echoerr "--UPDATE_FLOCK_MISSING--" ;;
      *) echoerr "--UPDATE_CANNOT_LOCK--" ;;
    esac
    return 1
  fi
}

update_skeen_script() (
  local tag="SKeen-v$latest_version" asset="${SKEEN_SCRIPT_URL##*/}"
  local work_dir
  cli_lock_updates || return 1
  update_version_valid "$latest_version" || return 1
  work_dir="$(mktemp -d "${SKEEN_SCRIPT%/*}/.skeen-update.XXXXXX")" || return 1
  trap 'rm -rf "$work_dir"' EXIT
  trap 'exit 130' INT TERM HUP

  echomsg "--DOWNLOADING_SKEEN_NAME_SCRIPT_AT_SKEEN_S--"
  download_release_asset "jinndi/SKeen" "$tag" "$asset" --max-time 120 -o "$work_dir/$asset" || return 1
  sh -n "$work_dir/$asset" && chmod 755 "$work_dir/$asset" && mv -f "$work_dir/$asset" "$SKEEN_SCRIPT" || return 1
  if ! refresh_skeen_run_script; then
    rm -f "$SKEEN_RUN_SCRIPT" || return 1
    echowarn "--SKEEN_RUN_SCRIPT_REFRESH_FAILED--"
  fi
)

update_skeen() {
  if update_skeen_script; then
    echook "--SKEEN_NAME_HAS_BEEN_SUCCESSFULLY_UPDATED--"
    is_update_skeen=1
  else
    echoerr "--FAILED_TO_UPDATE_SKEEN_NAME--"
    return 1
  fi
}

check_should_run(){
  local proc="${1:-}"
  local should_run="0"

  [ "$proc" != "skeen" ] && return

  get_service_proxy_config
  get_firewall_config

  if [ "$SERVICE_PROXY_ENABLED" = "1" ] || [ "$FIREWALL_PROXY_ROUTER" = "1" ]; then
    should_run="1"
  fi
  if [ "$should_run" = "1" ]; then
    if ! is_running; then
      start || press_any_key_to_menu 1
      sleep 2
    fi
  elif is_running; then stop || press_any_key_to_menu 1; fi
}

ask_and_update() {
  local name="${1:-}" proc="${2:-}" api="${3:-}" update_fn="${4:-}" releases="${5:-}"
  local current_version beta opt
  latest_version=""

  check_should_run "$proc"

  echomsg "--CHECKING_NAME_FOR_UPDATES--"

  current_version=$(get_current_version "$proc")
  [ -z "$current_version" ] && current_version="--CURRENT_VERSION_NOT_INSTALLED--"

  case "$api" in *atom) beta="1" ;; */releases/latest) beta="0" ;; esac
  latest_version=$(get_latest_version "$api" "$beta")
  [ -z "$latest_version" ] && echoerr "--FAILED_TO_FETCH_VERSION_NUMBER--" && return 1

  if [ "$current_version" != "$latest_version" ]; then
    printf '%s %s\n' "$(cyan "--CURRENT_VERSION_NAME--")" "$(red "$current_version")"
    printf '%s %s\n' "$(cyan "--NEW_VERSION_IS_AVAILABLE--")" "$(green "$latest_version")"
    printf '%s %s\n' "$(cyan "--MORE_DETAILS--")" "$(green "$releases")"

    while :; do
      # shellcheck disable=SC3045
      printf "--PERFORM_THE_UPDATE_Y_N_DEFAULT_N--" >/dev/tty
      read -r opt </dev/tty
      [ -z "$opt" ] && opt=n

      case $opt in
      y | Y)
        "$update_fn" "$current_version" || return 1
        break
        ;;
      n | N) break ;;
      *) echoerr "--INCORRECT_OPTION--" ;;
      esac
    done
  else
    echook "--THE_LATEST_NAME_VERSION_LATEST_VERSION_I--"
  fi

  return 0
}

check_updates() {
  check_tty

  is_check_update=1; is_update_skeen=0

  get_update_config
  if [ "$UPDATE_SINGBOX_ENABLED" != "1" ] && [ "$UPDATE_SKEEN_ENABLED" != "1" ]; then
    echowarn "--UPDATES_ARE_DISABLED_IN_THE_SKEEN_NAME_C--"
    press_any_key_to_menu 1
  fi

  # sing-box
  if get_singbox_config && [ "$SINGBOX_EXTERNAL_ENABLED" != "1" ]; then
    if [ "$UPDATE_SINGBOX_ENABLED" = "1" ]; then
      local repo channel variant required_mb api_url
      FORK_CHANNEL="${UPDATE_SINGBOX_CHANNEL:-official}"; select_singbox_channel; FORK_CHANNEL="$channel"
      api_url="https://github.com/${repo}/releases/latest"
      [ "$UPDATE_SINGBOX_BETA" = "1" ] && api_url="https://github.com/${repo}/releases.atom"
      ask_and_update "$SINGBOX_NAME $FORK_CHANNEL" "sing" "$api_url" update_core "https://github.com/${repo}/releases"
    fi
  fi

  # skeen
  if [ "$UPDATE_SKEEN_ENABLED" = "1" ]; then
    ask_and_update "$SKEEN_NAME" "skeen" "$SKEEN_API_URL" \
      update_skeen "https://github.com/jinndi/SKeen/releases"
  fi

  # skeen-api
  if [ "$UPDATE_SKEEN_API" = "1" ] && [ -f "$SERVICE_API_SCRIPT" ]; then
    "$SERVICE_API_SCRIPT" update
  fi

  unset is_check_update

  if [ "$is_update_skeen" -eq 1 ]; then
    exec sh "$SKEEN_SCRIPT" deps menu
  else
    press_any_key_to_menu "" reload
  fi
}

fw_test() {
  # $1 — table
  # $2 — chain
  # $3 — content
  # $4 — grep pattern
  # $5 — test name (human readable)

  if printf '%s\n' "$3" | grep -Eq "$4"; then
    green "[OK($1/$2)] $5"
  else
    red "[MISS($1/$2)] $5"
  fi
}

fw_test_chain() {
  local content comment
  # $1 — table
  # $2 — chain
  # $3 — iptables

  # Referenced by the firewall-test translation.
  # shellcheck disable=SC2034
  local ref="PREROUTING" sr="skeen_ready"
  case "$2" in
    "$CHAIN_OUTPUT")   ref="OUTPUT" ;;
    "$CHAIN_KEENDNS")  ref="INPUT" ;;
    "$CHAIN_TUN")
      # shellcheck disable=SC2034
      ref="INPUT/OUTPUT"
    ;;
  esac
  cyan "--TEST_REF_1_2--"

  content="$(LC_ALL=C "$3" -w -t "$1" -nvL "$2" 2>/dev/null)"

  fw_test "$1" "$2" "$content" "\([1-9][0-9]* references?\)" "Reference"

  if [ "$2" = "$CHAIN_DNS_REDIRECT" ]; then
    fw_test "$1" "$2" "$content" "$sr:2" "DNS redirect"
    return 0
  fi

  if [ "$2" = "$CHAIN_TUN" ]; then
    fw_test "$1" "$2" "$content" "$sr:2" "Accept"
    return 0
  fi

  if [ "$2" = "$CHAIN_KEENDNS" ]; then
    fw_test "$1" "$2" "$content" "$sr:1" "Accept"
    return 0
  fi

  if [ "$2" = "$CHAIN_PREROUTING_OUTPUT" ]; then
    fw_test "$1" "$2" "$content" "$CHAIN_DIVERT" "Socket accept"
    fw_test "$1" "$2" "$content" "$sr:3" "TPROXY target"
    return 0
  fi

  fw_test "$1" "$2" "$content" "ctdir REPLY" "REPLY accept"

  if [ "$2" = "$CHAIN_OUTPUT" ]; then
    fw_test "$1" "$2" "$content" "ACCEPT .*dpt:$DNS_PORT( |$)" "DNS exclude"
  elif [ "$1" = "mangle" ] && [ "$2" = "$CHAIN_PREROUTING" ]; then
    [ "$SKEEN_FIREWALL_MODE" = "tproxy" ] && fw_test "$1" "$2" "$content" "$CHAIN_DIVERT" "Socket accept"
    [ "$SKEEN_INTERCEPT_DNS_ENABLED" = "1" ] && comment="DNS intercept" || comment="DNS exclude"
    fw_test "$1" "$2" "$content" "dpt:${DNS_PORT}( |$)" "$comment"
  fi

  if [ "$SKEEN_EXCLUDE_PORT" = "1" ]; then
    # shellcheck disable=SC2015
    fw_test "$1" "$2" "$content" "$PORT_EXCLUDE_SET" "Port exclude"
  fi

  fw_test "$1" "$2" "$content" "$NET_EXCLUDE_SET" "Subnet exclude"

  if [ "$2" = "$CHAIN_PREROUTING" ] && [ "$SKEEN_INTERCEPT_FAKEIP" != "0" ]; then
    fw_test "$1" "$2" "$content" "$FAKEIP_INTERCEPT_SET" "FakeIP intercept"
  fi

  if [ "$2" = "$CHAIN_OUTPUT" ]; then
    fw_test "$1" "$2" "$content" "MARK" "Mark set"
  else
    fw_test "$1" "$2" "$content" "redirect" "TPROXY target"
  fi
}

fw_show_chain_counters() {
  local ipt table listing
  local chains="$CHAIN_PREROUTING $CHAIN_OUTPUT $CHAIN_PREROUTING_OUTPUT $CHAIN_DIRECT $CHAIN_DIVERT"
  chains="$chains $CHAIN_TUN $CHAIN_DNS_REDIRECT $CHAIN_KEENDNS"

  yellow "--FIREWALL_CHAIN_COUNTERS--"
  for ipt in iptables ip6tables; do
    command -v "$ipt" >/dev/null 2>&1 || continue
    for table in mangle nat filter; do
      listing="$(LC_ALL=C "$ipt" -w -t "$table" -nvL 2>/dev/null)" || continue
      listing="$(printf '%s\n' "$listing" | awk -v chains="$chains" '
        BEGIN { n = split(chains, names, " "); for (i = 1; i <= n; i++) owned[names[i]] = 1 }
        /^Chain / { show = ($2 in owned) }; show { print }')" || continue
      [ -n "$listing" ] || continue
      printf '\n'; cyan "=== $ipt / $table ==="; printf '%s\n' "$listing"
    done
  done
}

show_firewall_diagnostics() {
  local ipv rules direct_tables table routes

  fw_show_chain_counters
  printf '\n'
  yellow "--FIREWALL_ROUTING_DIAGNOSTICS--"
  for ipv in 4 6; do
    printf '\n'; cyan "=== IPv$ipv / ip rule ==="
    if rules="$(LC_ALL=C ip -"$ipv" rule show)"; then
      printf '%s\n' "$rules"
      direct_tables="$(printf '%s\n' "$rules" |
        awk -v pref="$KILLSWITCH_DIRECT_PRIORITY:" -v mark="$KILLSWITCH_DIRECT_MARK/$KILLSWITCH_DIRECT_MARK" \
          -v proxy="$TABLE_RULE_ID" -v block="$KILLSWITCH_TABLE_ID" '
          $1 == pref { direct = 0; table = ""
            for (i = 2; i < NF; i++) {
              if ($i == "fwmark" && $(i + 1) == mark) direct = 1
              if ($i == "lookup") table = $(i + 1) }
            if (direct && table != "main" && table != proxy && table != block &&
              table ~ /^[[:alnum:]_][[:alnum:]_.-]*$/ && !seen[table]++) print table }')"
    else
      direct_tables=""
    fi

    for table in main "$TABLE_RULE_ID" "$KILLSWITCH_TABLE_ID" $direct_tables; do
      printf '\n'; cyan "=== IPv$ipv / table $table ==="
      if routes="$(show_killswitch_routes "$ipv" "$table")"; then
        if [ -n "$routes" ]; then printf '%s\n' "$routes"; else printf '%s\n' '--FIREWALL_ROUTING_TABLE_EMPTY--'; fi
      fi
    done
  done
}

test_firewall() {
  local iptables

  if ! is_running; then
    echoerr "--TESTING_ARE_AVAILABLE_ONLY_WHEN_SKEEN_NA--"
    press_any_key_to_menu 1
  else
    if [ ! -f "$FIREWALL_RUNTIME_CONFIG" ]; then
      echoerr "--THE_FILE_AT_PATH_FIREWALL_RUNTIME_CONFIG_IS_M--"
      echomsg "--PLEASE_REBOOT_SKEEN_NAME--"
      press_any_key_to_menu 1
    fi

    import_runtime_config
  fi

  case "$SKEEN_FIREWALL_MODE" in
    tproxy|tun|dns) ;;
    *) echowarn "--TESTING_IS_AVAILABLE_IN_TPROXY_TUN_AND_DNS--"; press_any_key_to_menu 1 ;;
  esac

  if [ -z "$SKEEN_IPTABLES_LIST" ]; then
    echoerr "--IPTABLES_UTILITY_IS_NOT_INSTALLED--"
    press_any_key_to_menu 1
  fi

  if [ "$SKEEN_FIREWALL_MODE" = "tun" ] && [ "$SKEEN_REDIRECT_DNS_ENABLED" != "1" ]; then
    fw_test_chain filter "$CHAIN_TUN" "iptables"
  else
    for iptables in $SKEEN_IPTABLES_LIST; do
      [ "$iptables" = "ip6tables" ] && echo "$DELIMETER"
      local iptables_display
      # Referenced by the firewall-testing translation.
      # shellcheck disable=SC2034
      iptables_display="$(cyan "$iptables")"
      yellow "--FIREWALL_TESTING--"
      echo "$DELIMETER"

      if [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ]; then
        fw_test_chain nat "$CHAIN_DNS_REDIRECT" "$iptables"
      fi

      if [ "$SKEEN_FIREWALL_MODE" = "tproxy" ]; then
        fw_test_chain mangle "$CHAIN_PREROUTING" "$iptables"
        [ "$iptables" != "iptables" ] || fw_test_chain mangle "$CHAIN_KEENDNS" "$iptables"
        if [ "$SKEEN_PROXY_ROUTER" = "1" ]; then
          fw_test_chain mangle "$CHAIN_OUTPUT" "$iptables"
          fw_test_chain mangle "$CHAIN_PREROUTING_OUTPUT" "$iptables"
        fi
      fi

      [ "$SKEEN_TUN_ENABLED" = "1" ] && [ "$iptables" = "iptables" ] &&
        fw_test_chain filter "$CHAIN_TUN" "iptables"
    done
  fi

  press_any_key_to_menu
}

backup_kind() {
  case "$1" in *[!a-zA-Z0-9._-]*) return 1 ;; esac
  case "$1" in
    skeen-before-?*.tar) echo safety ;;
    skeen-?*.tar) echo manual ;;
    *) return 1 ;;
  esac
}

backup_inventory() (
  local path id kind time size stamp clock minute metadata
  set --
  for path in "$BACKUP_DIR"/skeen-*.tar; do
    [ -f "$path" ] && [ ! -L "$path" ] || continue
    case "${path##*/}" in *[!a-zA-Z0-9._-]*) continue ;; esac
    set -- "$@" "$path"
  done
  [ "$#" -gt 0 ] || return 0
  # Read metadata in one call. If a row is missing, keep the per-file fallback.
  metadata="$(stat -t "$@" 2>/dev/null)"
  printf '%s\n' "$metadata" '' "$@" | awk '
    !paths && !NF { paths=1; next }
    !paths && (NF == 15 || NF == 16) && $13 ~ /^[0-9]+$/ && $2 ~ /^[0-9]+$/ {
      meta[$1]=$13 " " $2
    }
    paths && NF { print $0, meta[$0] }
  ' | while read -r path time size; do
    id="${path##*/}"
    kind="$(backup_kind "$id")" || continue
    case "$time:$size" in
      *[!0-9:]*|:*|*:)
        # Use the UTC timestamp from the filename when stat metadata is unavailable.
        stamp="${id#skeen-}"; stamp="${stamp#before-}"
        clock="${stamp#*_}"; clock="${clock%.tar}"; clock="${clock%%-*}"
        case "$clock" in
          [0-9][0-9][0-9][0-9][0-9][0-9])
            minute="${clock#??}"
            time="$(date -u -d "${stamp%%_*} ${clock%????}:${minute%??}:${clock#????}" +%s 2>/dev/null)" || time=0
            ;;
          *) time=0 ;;
        esac
        size="$(wc -c < "$path")" || continue
        ;;
    esac
    printf '%020d %s %s %s %s\n' "$time" "$id" "$time" "$size" "$kind"
  done | LC_ALL=C sort -r | awk '{ print $3, $4, $5, $2 }'
)

backup_list() {
  local entries job sep="" time size kind id display_size
  if [ "$1" = "--json" ]; then
    job="$(cat "$BACKUP_DIR/.job" 2>/dev/null)"
    printf '{"limit":%s,"job":%s,"items":[' "$BACKUP_LIMIT" "${job:-null}"
  fi
  entries="$(backup_inventory)"
  if [ "$1" != "--json" ] && [ -z "$entries" ]; then
    echomsg "--BACKUP_LIST_EMPTY--"
    return
  fi
  while read -r time size kind id; do
    [ -n "$id" ] || continue
    if [ "$1" = "--json" ]; then
      printf '%s{"id":"%s","kind":"%s","created":%s,"size":%s}' "$sep" "$id" "$kind" "$time" "$size"
      sep=,
    else
      display_size="$(LC_ALL=C awk -v bytes="$size" 'BEGIN {
        mb = bytes / 1048576
        if (mb > 0 && mb < 0.01) { print "<0.01MB"; exit }
        size = sprintf("%.2f", mb)
        sub(/0+$/, "", size); sub(/\.$/, "", size)
        print size "MB"
      }')"
      printf '%s %s\n' "$(green "$id")" "$(cyan "$display_size")"
    fi
  done <<EOF
$entries
EOF
  [ "$1" != "--json" ] || printf ']}\n'
}

backup_state() {
  [ -n "${backup_job:-}" ] || return 0
  printf '{"id":"%s","operation":"%s","phase":"%s","result":"%s"}\n' \
    "$backup_job" "$operation" "$1" "${2:-}" > "$BACKUP_DIR/.job.tmp" &&
    mv -f "$BACKUP_DIR/.job.tmp" "$BACKUP_DIR/.job"
}

backup_fail() { printf '%s\n' "$1"; exit 1; }

backup_validate_archive() {
  local archive="$1"
  # Accept tar's octal encoding of high bytes, but reject escaped controls,
  # unsafe paths, links and special files before extraction.
  LC_ALL=C tar --absolute-names --quoting-style=escape -tf - < "$archive" > "$stage/names" &&
    awk '{ gsub(/\\[23][0-7][0-7]/,"_") }
         index($0,"\\") || $0 !~ /^skeen(\/|$)/ || /(^|\/)\.\.(\/|$)/ { exit 1 }
         END { if (NR == 0) exit 1 }' "$stage/names" || return 1
  LC_ALL=C tar --absolute-names --numeric-owner --quoting-style=escape -tvf - < "$archive" > "$stage/types" || return 1
  # Estimate extraction space from member sizes, rounding each up to a disk block.
  archive_kb="$(awk '$1 !~ /^[-d]/ || $1 ~ /[sStT]/ || $3 !~ /^[0-9]+$/ { failed=1; exit }
                    { total += 4 * int(($3 + 4095) / 4096) + 4 }
                    END { if (failed || NR == 0) exit 1; printf "%.0f\n", total }' "$stage/types")"
}

backup_snapshot() {
  local available
  [ -f "$SKEEN_CONFIG" ] || backup_fail "no_config"
  available="$(free_space_mb "$BACKUP_DIR")"
  if [ "$available" = 0 ]; then backup_fail "no_space"; fi
  if ! tar -cf "$archive_stage/archive" -C "${WORK_DIR%/*}" "${WORK_DIR##*/}"; then
    if [ "$(free_space_mb "$BACKUP_DIR")" = 0 ]; then backup_fail "no_space"; fi
    backup_fail "create_failed"
  fi
  backup_validate_archive "$archive_stage/archive" || backup_fail "create_failed"
  backup_publish "$archive_stage/archive" "$1" || backup_fail "create_failed"
}

backup_publish() {
  local archive="$1" prefix="$2" target
  target="$BACKUP_DIR/$prefix$(date -u '+%Y-%m-%d_%H%M%S').tar"
  if [ -e "$target" ] || [ -L "$target" ]; then
    # A second snapshot in the same second must not replace the first.
    sleep 1
    target="$BACKUP_DIR/$prefix$(date -u '+%Y-%m-%d_%H%M%S').tar"
    if [ -e "$target" ] || [ -L "$target" ]; then return 1; fi
  fi
  mv -fT "$archive" "$target" || return 1
  snapshot="${target##*/}"
}

backup_prune() {
  local kind="$1" keep="$2" newest="$3" id failed=0
  # Always keep the just-published archive, even if the clock changed.
  for id in $(backup_inventory | awk -v kind="$kind" -v keep="$keep" -v newest="$newest" \
    '$3 == kind && $4 != newest && ++count >= keep { print $4 }'); do
    rm -f "$BACKUP_DIR/$id" || failed=1
  done
  return "$failed"
}

backup_operation() (
  local operation="$1" id="$2" archive available archive_kb snapshot
  local stage="" archive_stage="" cache="" swapping=0 committed=0
  umask 077
  unset TAR_OPTIONS
  trap '
    if [ "$swapping" = 1 ] && [ "$committed" = 0 ]; then
      if [ ! -d "$stage/skeen" ] && ! mv -T "$WORK_DIR" "$stage/skeen"; then exit 1; fi
      if [ -d "$stage/previous" ] && ! mv -T "$stage/previous" "$WORK_DIR"; then exit 1; fi
    fi
    if [ "$operation" = restore ] && [ "$committed" = 0 ] && [ -n "$snapshot" ]; then
      rm -f "$BACKUP_DIR/$snapshot"
    fi
    [ -z "$cache" ] || rm -f "$cache"
    [ -z "$stage" ] || rm -rf "$stage"
    [ -z "$archive_stage" ] || rm -rf "$archive_stage"
  ' EXIT
  trap 'backup_fail interrupted' INT TERM

  if [ "$operation" = import ]; then
    archive_stage="$BACKUP_DIR/.upload.$id"
    archive="$archive_stage/archive"
    stage="$archive_stage/check"
    if [ ! -f "$archive" ] || [ -L "$archive" ] || ! mkdir "$stage"; then backup_fail "storage_failed"; fi
    backup_state "validate" || backup_fail "storage_failed"
    backup_validate_archive "$archive" || backup_fail "invalid_archive"
    [ "$archive_kb" -le 131072 ] || backup_fail "expanded_archive_too_large"
    awk '/(^|\/)\.(\/|$)|\/\// { exit 1 }' "$stage/names" || backup_fail "invalid_archive"
    awk '$NF == "skeen/skeen.json" { if ($1 !~ /^-/ || $3 > 1048576) exit 1; count++ }
         END { if (count != 1) exit 1 }' "$stage/types" || backup_fail "invalid_archive"
    # Read only the required config; importing never expands or applies the backup.
    tar -xOf - skeen/skeen.json < "$archive" > "$stage/skeen.json" || backup_fail "invalid_archive"
    jsonfilter -i "$stage/skeen.json" -e '@' >/dev/null || backup_fail "invalid_archive"
    backup_publish "$archive" "skeen-" || backup_fail "import_failed"
    backup_prune "manual" "$BACKUP_LIMIT" "$snapshot" || backup_fail "prune_failed"
    echo imported
    return
  elif [ "$operation" != create ]; then
    backup_kind "$id" >/dev/null || backup_fail "not_found"
    archive="$BACKUP_DIR/$id"
    if [ ! -f "$archive" ] || [ -L "$archive" ]; then backup_fail "not_found"; fi
  fi
  if [ "$operation" = delete ]; then
    rm -f "$archive" || backup_fail "delete_failed"
    echo deleted
    return
  fi

  archive_stage="$(mktemp -d "$BACKUP_DIR/.archive.XXXXXX")" || backup_fail "storage_failed"
  if [ "$operation" = create ]; then
    stage="$archive_stage"
    backup_snapshot "skeen-"
    backup_prune "manual" "$BACKUP_LIMIT" "$snapshot" || backup_fail "prune_failed"
    printf 'created %s/%s\n' "$BACKUP_DIR" "$snapshot"
    return
  fi

  backup_state "validate" || backup_fail "storage_failed"
  stage="$(mktemp -d "${WORK_DIR%/*}/.skeen-restore.XXXXXX")" || backup_fail "storage_failed"
  backup_validate_archive "$archive" || backup_fail "invalid_archive"
  available="$(free_space_mb "${WORK_DIR%/*}")"
  if [ -n "$available" ] && [ "$available" -le "$(((archive_kb + 1023) / 1024))" ]; then
    backup_fail "no_space"
  fi
  tar --no-same-owner --no-same-permissions -xf "$archive" -C "$stage" || backup_fail "invalid_archive"
  [ -f "$stage/skeen/skeen.json" ] || backup_fail "invalid_archive"
  jsonfilter -i "$stage/skeen/skeen.json" -e '@' >/dev/null || backup_fail "invalid_archive"
  create_run_dir || backup_fail "storage_failed"
  cache="$(mktemp "$RUN_DIR/.config.XXXXXX")" || backup_fail "storage_failed"
  cp "$stage/skeen/skeen.json" "$cache" || backup_fail "storage_failed"

  backup_state "protect" || backup_fail "storage_failed"
  if [ -e "$WORK_DIR" ]; then
    if [ ! -d "$WORK_DIR" ] || [ -L "$WORK_DIR" ]; then backup_fail "restore_failed"; fi
    if [ -n "$(ls -A "$WORK_DIR")" ]; then
      backup_snapshot "skeen-before-"
    fi
  fi
  backup_state "replace" || backup_fail "storage_failed"
  swapping=1
  if [ -d "$WORK_DIR" ]; then mv -T "$WORK_DIR" "$stage/previous" || backup_fail "restore_failed"; fi
  mv -T "$stage/skeen" "$WORK_DIR" || backup_fail "restore_failed"
  mv -fT "$cache" "$SKEEN_RUN_CONFIG" || backup_fail "restore_failed"
  committed=1
  printf '%s\n' "${stage##*/}" > "$BACKUP_DIR/.generation.tmp" &&
    mv -f "$BACKUP_DIR/.generation.tmp" "$BACKUP_DIR/.generation"
  if [ -n "$snapshot" ]; then
    backup_prune "safety" 1 "$snapshot" || backup_fail "restore_prune_failed"
  fi
  echo restored
)

backup_prepare() {
  lock_updates && (umask 077; [ ! -L "$BACKUP_DIR" ] && mkdir -p "$BACKUP_DIR" && chmod 700 "$BACKUP_DIR")
}

start_dashboard_backup() (
  local operation="$1" id="$2" lock_error backup_job result token available
  case "$operation" in
    create|restore|delete) ;;
    stage)
      case "$id" in ''|*[!0-9]*) return 1 ;; esac
      if [ "$id" -le 0 ] || [ "$id" -gt 67108864 ]; then return 1; fi
      ;;
    import)
      case "$id" in ??????) ;; *) return 1 ;; esac
      case "$id" in *[!a-zA-Z0-9]*) return 1 ;; esac
      ;;
    *) return 1 ;;
  esac
  backup_prepare || { echo "${lock_error:-storage_failed}"; return 1; }
  umask 077
  if [ "$operation" = stage ]; then
    # Under the shared lock, reclaim abandoned uploads before checking free space.
    LC_ALL=C find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d \
      -name '.upload.[a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9][a-zA-Z0-9]' \
      -mtime +0 -exec rm -rf {} \;
    available="$(free_space_mb "$BACKUP_DIR")"
    if [ -n "$available" ] && [ "$available" -le "$((2 * ((id + 1048575) / 1048576)))" ]; then
      echo no_space; return 1
    fi
    token="$(mktemp -d "$BACKUP_DIR/.upload.XXXXXX")" || { echo storage_failed; return 1; }
    printf 'ready %s\n' "${token##*.}"
    return
  fi
  token="$(mktemp "$BACKUP_DIR/.token.XXXXXX")" || { echo storage_failed; return 1; }
  backup_job="${token##*.}"
  rm -f "$token"
  backup_state "$operation" || { echo storage_failed; return 1; }
  trap '' HUP
  (
    result="$(backup_operation "$operation" "$id")"
    backup_state "done" "${result%% *}"
  ) </dev/null >/dev/null 2>&1 &
  printf 'started %s\n' "$backup_job"
)

backup_cli_locked() {
  local result archive_path
  if [ "$1" = create ]; then echomsg "--BACKUP_CREATING--"; fi
  if result="$(backup_operation "$1" "$2")"; then
    case "$result" in
      created\ *)
        # archive_path is also referenced by the translated success message.
        # shellcheck disable=SC2034
        archive_path="${result#* }"; echook "--BACKUP_SUCCESSFULLY_CREATED_AT_ARCHIVE_P--" ;;
      restored) echook "--BACKUP_SUCCESSFULLY_RESTORED--" ;;
      deleted) echook "--BACKUP_DELETED--" ;;
    esac
  else
    echoerr "--BACKUP_OPERATION_FAILED-- ($result)"
    return 1
  fi
}

backup_cli() (
  local lock_error
  backup_prepare || { echoerr "--BACKUP_OPERATION_FAILED-- (${lock_error:-storage_failed})"; return 1; }
  backup_cli_locked "$@"
)

backup_cli_dispatch() {
  local id="${2:-}" answer
  case "${1:-}" in
    create) backup_cli create "" ;;
    list) backup_list "$id" ;;
    delete)
      backup_kind "$id" >/dev/null || { echoerr "--NO_ARCHIVE_NAME_PROVIDED--"; return 1; }
      if [ "${3:-}" != --yes ]; then
        [ -t 0 ] || { echoerr "--BACKUP_DELETE_REQUIRES_YES--"; return 1; }
        printf '%s\n' "$id" >/dev/tty
        printf '%s' "--BACKUP_CONFIRM_DELETE--" >/dev/tty
        read -r answer </dev/tty
        case "$answer" in y|Y) ;; *) return 1 ;; esac
      fi
      backup_cli delete "$id"
      ;;
    restore)
      if [ -z "$id" ] && [ -t 0 ]; then
        backup_list ""
        printf '%s ' "--ENTER_THE_NAME_OF_THE_BACKUP_ARCHIVE_FIL--" >/dev/tty
        read -r id </dev/tty
      fi
      [ -n "$id" ] || { echoerr "--NO_ARCHIVE_NAME_PROVIDED--"; return 1; }
      backup_cli restore "$id"
      ;;
    ""|help) printf '%s\n' "--BACKUP_USAGE--" ;;
    *) printf '%s\n' "--BACKUP_USAGE--" >&2; return 1 ;;
  esac
}

config_reset() {
  check_tty

  while :; do
    # shellcheck disable=SC3045
    printf "--A_FULL_CONFIGURATION_RESET_WILL_BE_PERFO--"
    # shellcheck disable=SC3045
    printf "--WITH_A_BACKUP_OF_THE_CURRENT_CONFIGURATI--"
    # shellcheck disable=SC3045
    printf "--CONTINUE_Y_N--" >/dev/tty
    read -r option </dev/tty

    [ -z "$option" ] && option="n"

    case "$option" in
    y | Y)
      if ! (
        local lock_error
        backup_prepare || { echoerr "--BACKUP_OPERATION_FAILED-- (${lock_error:-storage_failed})"; exit 1; }
        backup_cli_locked create "" || exit 1
        rm -rf "$WORK_DIR" || exit 1
        mkdir -p "$WORK_DIR"
        get_update_config
        download_singbox_config "$UPDATE_SINGBOX_BETA" "force"
        download_initial_ruleset
        create_skeen_config "force"
        echook "--CONFIGURATION_RESET_COMPLETED--"
      ); then
        echoerr "--FAILED_TO_RESET_CONFIGURATION--"
      fi
      break
      ;;
    n | N) break ;;
    *) echoerr "--INCORRECT_OPTION--" ;;
    esac
  done

  press_any_key_to_menu
}

clean_cache() {
  local cache_enabled cache_path family

  get_singbox_config

  if [ ! -s "$SINGBOX_CONFIG" ]; then
    echoerr "--CONFIGURATION_FILE_WITH_EXPERIMENTAL_CAC--"; return 0
  fi

  eval "$(
    jsonfilter -i "$SINGBOX_CONFIG" -e cache_enabled='@.experimental.cache_file.enabled' \
      -e cache_path='@.experimental.cache_file.path'
  )"

  if [ "$cache_enabled" != "true" ]; then
    echowarn "--CACHE_FILE_IS_DISABLED_IN_SINGBOX_NAME_C--"
  fi

  if [ -z "$cache_path" ]; then
    cache_path="${WORK_DIR}/cache.db"
  else case "$cache_path" in /*) ;;
    *) cache_path="${WORK_DIR}/${cache_path}" ;; esac
  fi

  if [ ! -f "$cache_path" ]; then
    echoerr "--CACHE_FILE_NOT_FOUND_AT_PATH--"
    return 0
  fi

  rm -f "$cache_path"

  load_skeen_config_values FIREWALL_PROXY_IPV6 '@.firewall.proxy.ipv6' 0

  if get_fakeip_ranges && command -v conntrack >/dev/null 2>&1; then
    for cidr in $SKEEN_FAKEIP_RANGE4 $SKEEN_FAKEIP_RANGE6; do
      case "$cidr" in *:*) family=ipv6 ;; *) family=ipv4 ;; esac
      conntrack -D -f "$family" -d "$cidr" 2>/dev/null || true
    done
  fi

  echook "--CACHE_CLEARED_RESTART_SKEEN_NAME_TO_APPL--"
}

check_skeen_config() {
  local cfg; cfg="$(get_skeen_config_path)"

  echomsg "--CHECKING_SKEEN_NAME_CONFIGURATION--"

  if [ -s "$cfg" ] && jsonfilter -i "$cfg" -e '@' >/dev/null 2>&1; then
    echook "--SKEEN_NAME_JSON_IS_VALID--"; return 0
  fi

  msg="--SKEEN_NAME_CONFIGURATION_IS_INVALID--"
  logger_error "$msg"; echoerr "$msg"; return 1
}

check_singbox_config() {
  echomsg "--CHECKING_SINGBOX_NAME_CONFIGURATION--"

  if get_singbox_config && [ -f "$SINGBOX_BIN" ]; then
    local config_cache="${RUN_DIR}/singbox-check.sha256" config_hash cached_hash config_tmp

    config_check_hash() {
      local mode="${1:-}" path="${2:-}" file hashes binary fingerprint
      binary=$(singbox_binary_metadata) || return 1
      if [ "$mode" = "-C" ]; then
        set --
        for file in "$path"/*.json "$path"/.*.json "$path"/.json; do
          [ -e "$file" ] || [ -L "$file" ] || continue
          [ -f "$file" ] || return 1
          set -- "$@" "$file"
        done
        [ "$#" -gt 0 ] || return 1
      else
        set -- "$path"
      fi
      hashes=$(sha256sum "$@" 2>/dev/null) || return 1
      fingerprint=$(printf '%s\n' "$mode" "$path" "$SINGBOX_BIN" "$binary" "$hashes" | sha256sum) || return 1
      printf '%s\n' "${fingerprint%% *}"
    }

    if [ -n "$SINGBOX_CONFIG_DIR" ]; then set -- -C "$SINGBOX_CONFIG_DIR"; else set -- -c "$SINGBOX_CONFIG"; fi
    config_hash=$(config_check_hash "$@") || config_hash=""

    if [ -n "$config_hash" ] && [ -f "$config_cache" ] &&
      IFS= read -r cached_hash < "$config_cache" && [ "$config_hash" = "$cached_hash" ]; then
      echook "--SINGBOX_CONFIG_UNCHANGED_CHECK_SKIPPED--"; return 0
    fi

    if "$SINGBOX_BIN" check "$@"; then
      if [ -n "$config_hash" ] && [ "$config_hash" = "$(config_check_hash "$@")" ] && create_run_dir &&
        config_tmp=$(mktemp "$RUN_DIR/.singbox-check.XXXXXX"); then
        if ! { printf '%s\n' "$config_hash" > "$config_tmp" && mv -f "$config_tmp" "$config_cache"; }; then
          rm -f "$config_tmp"
        fi
      fi
      echook "--SINGBOX_NAME_CONFIGURATION_IS_VALID--"; return 0
    else
      local err_msg="--SINGBOX_NAME_CONFIGURATION_IS_INVALID--"
      logger_error "$err_msg"; echoerr "$err_msg"
      return 1
    fi
  else
    echoerr "--SINGBOX_NAME_NOT_INSTALLED_OR_CONFIG_MISSING--"; return 1
  fi
}

check_config() {
  check_skeen_config || return 1
  check_singbox_config || return 1
  return 0
}

format_config() {
  if get_singbox_config && [ -f "$SINGBOX_BIN" ]; then
    echomsg "--FORMATTING_SINGBOX_NAME_CONFIGURATION--"
    local config="-c $SINGBOX_CONFIG"
    [ -n "$SINGBOX_CONFIG_DIR" ] && config="-C $SINGBOX_CONFIG_DIR"
    # shellcheck disable=SC2086
    if $SINGBOX_BIN format -w $config; then
      echook "--CONFIGURATION_FORMATTED_SUCCESSFULLY--"
    else
      echoerr "--CONFIGURATION_FORMATTING_FAILED--"
    fi
  else
    echoerr "--SINGBOX_NAME_EXECUTABLE_IS_MISSING--"
  fi
}

run_api() {
  local error_msg="--ONLY_SUPPORTED_IN_SINGBOX_NAME_1_14_0--"
  shift

  check_tty
  get_singbox_config
  if [ -f "$SINGBOX_BIN" ]; then
    local version major minor
    version="$(get_current_version "sing")"
    major="${version%%.*}"
    minor="${version#1.}"
    minor="${minor%%.*}"

    if [ "$major" -eq 1 ] && [ "$minor" -eq 14 ]; then
      case "$version" in
        *alpha* | *beta*) exiterr "$error_msg" ;;
      esac
    fi

    if [ "${version%%.*}" -ge 1 ] && [ "$minor" -ge 14 ]; then
      "$SINGBOX_BIN" api "$@"
    else
      exiterr "$error_msg"
    fi
  else
    exiterr "--EXECUTABLE_FILE_SINGBOX_NAME_IS_MISSING--"
  fi
}

get_domain_by_port() {
  awk -v p="$1" '/server_name/ { d=$2; sub(/;$/, "", d) }
    /127\.0\.0\.1:/ && index($0, ":" p "\"") { print d; exit }
  ' /tmp/nginx/nginx.conf 2>/dev/null
}

get_api_links() {
  get_singbox_config
  local f="$SINGBOX_CONFIG" json=0 o="" fst=1
  [ "${1:-}" = "--json" ] && json=1
  [ "$json" -eq 1 ] && o="["

  ip="$(ip -4 addr show dev br0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1)"
  : "${ip:=192.168.1.1}"

  fa() {
    [ "$1" = "0.0.0.0" ] || [ "$1" = "::" ] && echo "$ip:$2" && return
    [ "$1" != "127.0.0.1" ] && [ -n "$1" ] && echo "$1:$2"
  }

  local panels="" apis=""

  emit() {
    local type="$1" addr="$2" has_p="$3" base_name="$4" run_state="${5:-1}"
    [ -n "$addr" ] || return

    local domain url http_addr="http://$addr"
    domain="$(get_domain_by_port "${addr##*:}")"
    url="$http_addr"; [ -n "$domain" ] && url="https://${domain%;}"

    if [ "$json" -eq 1 ]; then
      [ "$type" = "skeen_api" ] || [ "$has_p" -ne 1 ] || [ "$run_state" -eq 0 ] && return
      [ "$fst" -eq 0 ] && o="$o,"
      o="$o{\"type\":\"$type\",\"url\":\"$url\"}"

      if [ -n "$domain" ]; then o="$o,{\"type\":\"$type\",\"url\":\"$http_addr\"}"; fi

      fst=0
    else
      local label; label="$(cyan "$base_name API$( [ "$has_p" -eq 1 ] && echo "+UI" )$( [ "$run_state" -eq 0 ] && red " (off)" )")"
      [ "$has_p" -eq 1 ] && panels="$panels\n$label: $url${domain:+ ($http_addr)}" || apis="$apis\n$label: $url${domain:+ ($http_addr)}"
    fi
  }

  [ "$json" -eq 0 ] && {
    get_service_api_config 2>/dev/null
    [ -n "${SERVICE_API_PORT:-}" ] && {
      local skeen_api_run=1
      [ -n "${SERVICE_API_SCRIPT:-}" ] && "$SERVICE_API_SCRIPT" status >/dev/null 2>&1 || skeen_api_run=0
      emit "skeen_api" "$(fa "$ip" "$SERVICE_API_PORT")" "${SERVICE_API_DASHBOARD:-0}" "SKeen" "$skeen_api_run"
    }
  }

  local sb_run=1; is_running >/dev/null 2>&1 || sb_run=0

  local s i=0 t l p d
  s=$(jsonfilter -i "$f" -e '@.services' 2>/dev/null)
  while t=$(jsonfilter -s "$s" -e "@[$i].type" 2>/dev/null) && [ -n "$t" ]; do
    [ "$t" = "api" ] && {
      l=$(jsonfilter -s "$s" -e "@[$i].listen"); p=$(jsonfilter -s "$s" -e "@[$i].listen_port"); d=$(jsonfilter -s "$s" -e "@[$i].dashboard")
      local has_p=1
      [ "$d" = "false" ] || [ "$(jsonfilter -s "$s" -e "@[$i].dashboard.enabled")" = "false" ] && has_p=0

      emit "api" "$(fa "$l" "$p")" "$has_p" "Sing-box" "$sb_run"
    }
    i=$((i + 1))
  done

  eval "$(jsonfilter -i "$f" -e 'cc=@.experimental.clash_api.external_controller' -e 'ext_ui=@.experimental.clash_api.external_ui' 2>/dev/null)"
  [ -n "$cc" ] && {
    local has_p=0; [ -n "$ext_ui" ] && has_p=1
    emit "clash_api" "$(fa "${cc%%:*}" "${cc##*:}")" "$has_p" "Clash" "$sb_run"
  }

  if [ "$json" -eq 1 ]; then printf "%s]\n" "$o"; else printf "%b\n" "$panels\n$apis" | sed '/^$/d'; fi
}

split_singbox_config() {
  local src_file="${1:-}"
  local target_dir="${2:-}"

  mkdir -p "$target_dir"

  local KEYS=""
  eval "$(jsonfilter -i "$src_file" -e 'KEYS=@')"

  local schema_val=""
  schema_val="$(jsonfilter -i "$src_file" -e "@['\$schema']")"

  local schema_prefix=""
  if [ -n "$schema_val" ]; then
    schema_val="$(echo "$schema_val" | sed 's#\\/#/#g')"
    # shellcheck disable=SC2016
    schema_prefix="$(printf '  "$schema": "%s",\n' "$schema_val")"
  fi

  for key in $KEYS; do
    case "$key" in
      \$*) continue ;;
    esac

    local val
    val=$(jsonfilter -i "$src_file" -e "@['$key']")

    if [ -n "$val" ]; then
      val=$(echo "$val" | sed 's#\\/#/#g')
      printf '{\n%s  "%s": %s\n}\n' "$schema_prefix" "$key" "$val" > "$target_dir/$key.json"
    fi
  done
}

sync_config() {
  local address="${1:-}" config_tmp

  get_singbox_config

  if [ -z "$address" ]; then
    [ -z "$SINGBOX_CONFIG_URL" ] && echoerr "--SYNC_URL_ADDRESS_IS_NOT_SPECIFIED--" && return 1
    address="$SINGBOX_CONFIG_URL"
  fi

  if ! echo "$address" | grep -qE '^https?://'; then
    echoerr "--URL_MUST_START_WITH_HTTP_OR_HTTPS--"; return 1
  fi

  config_tmp="$(mktemp /tmp/skeen_sync.XXXXXX)" || {
    echoerr "--FAILED_TO_CREATE_TEMPORARY_FILE--"; return 1
  }

  if ! run_curl -s --max-time 20 "$address" -o "$config_tmp"; then
    rm -f "$config_tmp"
    echoerr "--FAILED_TO_DOWNLOAD_CONFIGURATION_FROM_AD--"; return 1
  fi

  if ! $SINGBOX_BIN check -c "$config_tmp"; then
    rm -f "$config_tmp"
    echoerr "--SINGBOX_NAME_CONFIGURATION_IS_INVALID_SY--"; return 1
  fi

  if [ -n "$SINGBOX_CONFIG_DIR" ]; then
    local tmp_target_dir
    tmp_target_dir="$(mktemp -d /tmp/skeen_dir.XXXXXX)" || {
      rm -f "$config_tmp"; echoerr "--FAILED_TO_CREATE_TMP_DIRECTORY--"; return 1
    }

    if [ "$SINGBOX_CONFIG_SPLIT" = "1" ]; then
      if ! split_singbox_config "$config_tmp" "$tmp_target_dir"; then
        rm -rf "$tmp_target_dir"; rm -f "$config_tmp"
        echoerr "--ERROR_SPLITTING_CONFIGURATION_SYNC_CANCE--"; return 1
      fi
    else
      mv -f "$config_tmp" "${tmp_target_dir}/config.json"
    fi

    local backup_dir="${SINGBOX_CONFIG_DIR}_backup"
    rm -rf "$backup_dir"; cp -a "$SINGBOX_CONFIG_DIR" "$backup_dir" 2>/dev/null

    rm -rf "${SINGBOX_CONFIG_DIR:?}"; mv -f "$tmp_target_dir" "$SINGBOX_CONFIG_DIR"
  elif [ -f "$SINGBOX_CONFIG" ]; then
    cp -f "$SINGBOX_CONFIG" "${SINGBOX_CONFIG}.bak"
    if ! mv -f "$config_tmp" "$SINGBOX_CONFIG"; then
      mv -f "${SINGBOX_CONFIG}.bak" "$SINGBOX_CONFIG"
      echoerr "--FAILED_TO_SAVE_NEW_CONFIG_ROLLBACK_EXECU--"; return 1
    fi
  else
    mv -f "$config_tmp" "$SINGBOX_CONFIG"
  fi

  rm -f "$config_tmp"
  echook "--CONFIGURATION_SYNCED_RESTART_SKEEN_NAME--"
  return 0
}

gen_headers() {
  local hwid line pair os ver mod json

  check_tty
  hwid="$(tr '[:lower:]' '[:upper:]' </proc/sys/kernel/random/uuid)"
  line="$(printf '%s\n' \
    "Windows|10.0.19045,Windows 10|10.0.22631,Windows 11|10.0.26100,Windows 11 24H2|10.0.19042,Windows 10 20H2" \
    "Linux|5.15.0-88,Ubuntu 22.04 LTS|6.8.0-45,Ubuntu 24.04 LTS|6.1.0-21,Debian 12|6.9.7,Arch Linux|6.6.2,Manjaro" \
    "macOS|14.5.0,MacBook Pro|14.6.0,MacBook Air|15.0.0,Mac mini|13.6.7,MacBook Pro M1" |
      awk 'BEGIN{srand()} {a[NR]=$0} END{print a[int(rand()*NR)+1]}')"
  pair="$(printf '%s' "${line#*|}" | tr '|' '\n' | awk 'BEGIN{srand()} {a[NR]=$0} END{print a[int(rand()*NR)+1]}')"
  os="${line%%|*}"; ver="${pair%%,*}"; mod="${pair#*,}"
  json="{\"x-hwid\":\"$hwid\",\"x-device-os\":\"$os\",\"x-ver-os\":\"$ver\",\"x-device-model\":\"$mod\"}"

  cyan "--GENERATED_RANDOM_DEVICE_PARAMETERS--"
  for k in x-hwid x-device-os x-ver-os x-device-model; do printf '  %s: ' "$k"; green "$(jsonfilter -s "$json" -e "@['$k']")"; done
  printf '\n'; cyan "--SUB_STORE_ADD_THE_FOLLOWING_PARAMETER_TO--"; green "$(printf '%s' "#headers=$json" | sed 's/ /%20/g')"
}

show_iface() {
  check_tty

  local G='\e[32m' R='\e[31m' W='\e[1m' N='\e[0m' Y='\e[33m' B='\e[36m' M='\e[35m'
  local ip_data ln_data mt_data tf_data v6_flags

  printf "${W}%-10s %-4s %-5s %-6s %-10s %-10s${N}\n" "INTERFACE" "IPv6" "MTU" "LINK" "RX/TX (MB)" "IP ADDRESS"
  printf "%-10s %-4s %-5s %-6s %-10s %-10s\n" "----------" "----" "-----" "------" "----------" "----------"

  ip_data="$(ip -o addr show | awk '{print $2,$3,$4}' | cut -d/ -f1)"
  ln_data="$(grep . /sys/class/net/*/operstate 2>/dev/null)"
  mt_data="$(awk '{print FILENAME ":" $0}' /sys/class/net/*/mtu 2>/dev/null | sed 's|/sys/class/net/||;s|/mtu||')"
  tf_data="$(cat /proc/net/dev | tail -n +3 | tr ':' ' ' | awk '{$1=$1;print}')"
  v6_flags="$(awk '{print FILENAME ":" $0}' /proc/sys/net/ipv6/conf/*/disable_ipv6 2>/dev/null | sed 's|/proc/sys/net/ipv6/conf/||;s|/disable_ipv6||')"

  echo "$tf_data" | sort | awk -v g="$G" -v r="$R" -v n="$N" -v y="$Y" -v b="$B" -v m="$M" -v ipd="$ip_data" -v lnd="$ln_data" -v mtd="$mt_data" -v v6f="$v6_flags" '
  BEGIN {
    split(lnd, a_ln, "\n"); for (i in a_ln) { split(a_ln[i], t, /[\/:]/); link[t[5]] = t[7] }
    split(mtd, a_mt, "\n"); for (i in a_mt) { split(a_mt[i], t, ":"); mtu[t[1]] = t[2] }
    split(v6f, a_v6, "\n"); for (i in a_v6) { split(a_v6[i], t, ":"); v6_sys[t[1]] = t[2] }
    split(ipd, i_arr, "\n"); for (x in i_arr) {
      split(i_arr[x], t, " ")
      if (t[2] == "inet") ip4[t[1]] = t[3]
      if (t[2] == "inet6" && !ip6[t[1]]) ip6[t[1]] = t[3]
    }
  }
  {
    ifc = $1
    rx = int($2/1048576); tx = int($10/1048576)
    tr_p = rx "/" tx
    v6_s = (v6_sys[ifc] == "0") ? g"on  "n : r"off "n
    ln_raw = link[ifc]
    if (ln_raw == "up") ln_s = g"up    "n
    else if (ln_raw == "unknown") ln_s = n"unk   "n
    else ln_s = r"down  "n
    printf "%-10s %s %s%-5s%s %s ", ifc, v6_s, b, (mtu[ifc] ? mtu[ifc] : "-"), n, ln_s
    printf "%s%s%s/%s%s%s", b, rx, n, m, tx, n
    pad = 10 - length(tr_p)
    for (p=0; p<pad; p++) printf " "
    printf " %s%s%s\n", y, (ip4[ifc] ? ip4[ifc] : "-"), n
    if (ip6[ifc]) {
      printf "                                        %s%s%s\n", b, ip6[ifc], n
    }
  }'
}

show_menu() {
  local autostart_status running_status running_text running_state output version ipv4 ipv6 sb_dns_work_text

  check_tty
  check_skeen_config && printf "\033[1A\033[2K\033[1A\033[2K"
  import_runtime_config
  get_singbox_config

  if get_auto_start_config && [ "$AUTO_START_ENABLED" = "1" ]; then
    autostart_status="$(green "--YES--")"
  else
    autostart_status="$(red "--NO--")"
  fi

  if is_running; then
    running_status="$(green "running")"
    running_text="--STOP--"
    running_state=1
  else
    running_status="$(red "stopped")"
    running_text="--START--"
    running_state=0
  fi

  add_line() {
    local key="${1:-}"
    local val="${2:-}"
    local target_len=10
    local pad spaces="          "
    pad=$((target_len - ${#key}))
    [ $pad -lt 1 ] && pad=1
    while [ ${#spaces} -gt $pad ]; do spaces="${spaces%?}"; done
    output="${output}\n ${key}${spaces} ${val}"
  }

  add_line "${SKEEN_NAME}" "$(cyan "v$(get_current_version "skeen")")"

  version="$(cyan "v$(get_current_version "sing")")"
  [ "$version" = "$(cyan "v")" ] && version="$(red "--SINGBOX_VERSION_NOT_INSTALLED--")"
  add_line "${SINGBOX_NAME}" "${version}"

  add_line "--STATUS_STATE_LABEL--" "$running_status"
  add_line "--AUTOSTART--" "$autostart_status"

  if [ "$running_state" = "1" ]; then
    if [ "$SKEEN_INTERCEPT_DNS_ENABLED" = "1" ] || [ "$SKEEN_REDIRECT_DNS_ENABLED" = "1" ]; then
      sb_dns_work_text="$(green "--YES--")"
    else
      sb_dns_work_text="$(red "--NO--")"
    fi
    add_line "Sing DNS" "$sb_dns_work_text"

    if [ "$SKEEN_FIREWALL_MODE" != "none" ] && [ "$SKEEN_FIREWALL_MODE" != "tun" ]; then
      case "$SKEEN_IPTABLES_LIST" in *ipt*) ipv4="$(cyan "4")" ;; esac
      case "$SKEEN_IPTABLES_LIST" in *ip6t*) ipv6="$(cyan "6")" ;; esac

      [ -n "$SKEEN_POLICY_SEGMENT" ] && add_line "--SEGMENT--" "$(cyan "$SKEEN_POLICY_SEGMENT")"
      [ "$SKEEN_TUN_ENABLED" = "1" ] && add_line "OpkgTun" "$(cyan "--YES--")"
      add_line "--MODE--" "$(cyan "$SKEEN_FIREWALL_MODE")"
      [ "$SKEEN_FIREWALL_MODE" != "tproxy" ] || add_line "--NETWORK--" "$(cyan 'tcp udp')"
      add_line "--IP_VER--" "$ipv4 $ipv6"
    else
      add_line "--MODE--" "$(cyan "$SKEEN_FIREWALL_MODE")"
    fi
  fi

  output="$output\n\n$(cyan "--SELECT_OPTION--")"
  output="$output\n  $(green "1.") $running_text"
  output="$output\n  $(green "2.") --MENU_RESTART--"
  output="$output\n  $(green "3.") --MENU_UPDATES--"
  output="$output\n  $(green "4.") --MENU_TEST--"
  output="$output\n  $(green "5.") --MENU_UNINSTALL--"
  output="$output\n  $(green "0.") --MENU_EXIT--\n"

  show_header
  printf '%b\n' "$output"

  max_attempts=3
  attempt=0
  while [ $attempt -lt $max_attempts ]; do
    # shellcheck disable=SC3045
    printf "--CHOICE_0_5--" >/dev/tty
    read -r option </dev/tty

    printf "\n"

    case "$option" in
      [1-5])
        echo "$DELIMETER"
        case "$option" in
          1) switch_state ;;
          2) restart ;;
          3) check_updates ;;
          4) test_firewall ;;
          5) accept_uninstall ;;
        esac
        ;;
      0) exit 0 ;;
      *)
        echoerr "--INCORRECT_OPTION--"
        attempt=$((attempt + 1))
        ;;
    esac
  done

  exiterr "--MAXIMUM_ATTEMPTS_REACHED_EXITING_MENU--"
}

show_help() {
  if [ "${1:-}" != "tun" ]; then
    printf '%s\n\n%s\n\n' "--USAGE_SKEEN_COMMAND_AVAILABLE_COMMANDS_S--" "--BACKUP_USAGE--"
  fi
  printf '%s\n' "--TUN_USAGE--"
}

case "$CALLER:$ACTION" in
  netfilter:apply_firewall) netfilter_event "${3:-}"; exit 0 ;;
  netfilter:*) exit 0 ;;
  update:clean_firewall) rm -f "$SKEEN_RUN_SCRIPT"; clean_firewall; exit 0 ;;
  update:start|update:stop) on_restart=1 ;;
  *:dashboard_update) start_dashboard_update "${2:-}" "${3:-}" "${4:-}"; exit $? ;;
  *:dashboard_backup) start_dashboard_backup "${2:-}" "${3:-}"; exit $? ;;
  *:backup) shift; backup_cli_dispatch "$@"; exit $? ;;
  *:rules) show_firewall_diagnostics; exit $? ;;
esac

if [ -f "$SKEEN_SCRIPT" ]; then
  check_and_create_or_sync_skeen_config

  case "$ACTION" in
  start) start ;;
  stop) stop ;;
  restart) restart ;;
  reload) reload ;;
  kill) kill_proc ;;
  status) if [ "$2" = "--json" ]; then status_json; else status; fi ;;
  version) version ;;
  iface) show_iface ;;
  connstat) show_connstat ;;
  update) check_updates ;;
  test) test_firewall ;;
  deps)
    install_dependencies
    press_any_key_to_menu
    ;;
  check) check_config ;;
  format) format_config ;;
  api) run_api "$@" ;;
  dash) get_api_links "$2" ;;
  reset) config_reset ;;
  clean) clean_cache ;;
  sync) sync_config "$2" ;;
  headers) gen_headers ;;
  tun)
    check_tty
    release_version_ge5 || return 1
    case "$2" in
    create) tun_create "$3" "$4" ;;
    delete) tun_delete "$3" ;;
    list) tun_list ;;
    *) show_help tun ;;
    esac
    ;;
  get_singbox_config) get_singbox_config --json ;;
  get_api_config) get_service_api_config --json ;;
  "") show_menu ;;
  help | *) show_help ;;
  esac
else
  install
fi

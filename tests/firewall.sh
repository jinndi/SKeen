#!/bin/sh
# Run from the repository root with sh or busybox ash. No network or root needed.
set -e
RUN_DIR=$(mktemp -d)
trap 'rm -rf "$RUN_DIR"' EXIT
src=${1:-skeen.sh}
sed -n '/^netfilter_event() (/,/^)/p; /^write_firewall_skeen_run_script() {/,/^}/p' "$src" > "$RUN_DIR/functions"
# shellcheck source=/dev/null
. "$RUN_DIR/functions"
create_run_dir() { :; }
sleep() { :; }
flock() { :; }
apply_firewall() {
  # A broken retry loop should fail this test instead of hanging it.
  if [ -f "$RUN_DIR/events" ] && [ "$(wc -l < "$RUN_DIR/events")" -ge 4 ]; then exit 2; fi
  echo "$1" >> "$RUN_DIR/events"
  [ "$1" != mangle ] || [ -f "$RUN_DIR/recovered" ]
}
pending=$RUN_DIR/netfilter-pending
mkdir "$pending"
touch "$pending/filter"
if netfilter_event mangle; then echo 'lost apply failure' >&2; exit 1; fi
test -f "$pending/mangle"
test ! -e "$pending/filter"
test "$(cat "$RUN_DIR/events")" = "$(printf 'mangle\nfilter')"
touch "$RUN_DIR/recovered"
netfilter_event nat
test ! -e "$pending/mangle"
test "$(cat "$RUN_DIR/events")" = "$(printf 'mangle\nfilter\nnat\nmangle')"

SKEEN_SCRIPT=$RUN_DIR/stub
export SKEEN_RUN_SCRIPT="$RUN_DIR/missing"
refresh_skeen_run_script() { return 1; }
printf '#!/bin/sh\nexit 7\n' > "$SKEEN_SCRIPT"
chmod 700 "$SKEEN_SCRIPT"
write_firewall_skeen_run_script > "$RUN_DIR/hook"
rc=0
table=mangle sh "$RUN_DIR/hook" || rc=$?
test "$rc" = 7
echo 'PASS: failed table retained, siblings processed, hook status propagated'

sed -n '/^tproxy_rules() {/,/^}/p; /^skeen_chain_ready() {/,/^}/p' "$src" > "$RUN_DIR/check"
# shellcheck source=/dev/null
. "$RUN_DIR/check"
export CHAIN_PREROUTING=skeen CHAIN_DIVERT=skeen_divert TABLE_MARK=0x12
export PROXY_IP=127.0.0.1 SKEEN_TPROXY_PORT=65082
mock_ipt() {
  case "$*" in
    '-w -t mangle -S skeen') cat "$RUN_DIR/rules" ;;
    '-w -t mangle -S skeen_divert') printf '%s\n' '-A skeen_divert -j MARK' '-A skeen_divert -j ACCEPT' ;;
    '-w -t mangle -C skeen '*) shift 4; grep -Fxq -- "-A $*" "$RUN_DIR/rules" ;;
    *) return 1 ;;
  esac
}
target='-j TPROXY --on-ip 127.0.0.1 --on-port 65082 --tproxy-mark 0x12'
tcp="-A skeen -p tcp -m connmark --mark 0x12 $target"
udp="-A skeen -p udp $target"
marker='-A skeen -m comment --comment "skeen_ready:2" -j RETURN'
printf '%s\n' "$tcp" "$udp" "$marker" > "$RUN_DIR/rules"
skeen_chain_ready mock_ipt mangle skeen 'tcp udp'
for replacement in '-A skeen -p udp -j ACCEPT' "-A skeen -p udp --dport 53 $target"; do
  printf '%s\n' "$tcp" "$replacement" "$marker" > "$RUN_DIR/rules"
  if skeen_chain_ready mock_ipt mangle skeen 'tcp udp'; then exit 1; fi
done
printf '%s\n' "$udp" '-A skeen -m comment --comment "skeen_ready:1" -j RETURN' > "$RUN_DIR/rules"
skeen_chain_ready mock_ipt mangle skeen udp
echo 'PASS: same-count drift detected, UDP-only chain accepted'

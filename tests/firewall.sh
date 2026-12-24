#!/bin/sh
# Run from the repository root with sh or busybox ash. No network or root needed.
set -e
RUN_DIR=$(mktemp -d)
trap 'rm -rf "$RUN_DIR"' EXIT
src=${1:-skeen.sh}
sed -n '/^netfilter_event() (/,/^)/p; /^write_firewall_skeen_run_script() {/,/^}/p' "$src" > "$RUN_DIR/functions"
. "$RUN_DIR/functions"
create_run_dir() { :; }
sleep() { :; }
flock() { :; }
apply_firewall() {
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
SKEEN_RUN_SCRIPT=$RUN_DIR/missing
refresh_skeen_run_script() { return 1; }
printf '#!/bin/sh\nexit 7\n' > "$SKEEN_SCRIPT"
chmod 700 "$SKEEN_SCRIPT"
write_firewall_skeen_run_script > "$RUN_DIR/hook"
rc=0
table=mangle sh "$RUN_DIR/hook" || rc=$?
test "$rc" = 7
echo 'PASS: failed table retained, siblings processed, hook status propagated'

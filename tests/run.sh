#!/bin/bash
# Runs the scripts against a fake memtester in a temporary folder. Needs Linux (flock), bash and php.
cd "$(dirname "$0")/.." || exit 1
SRC="$PWD/source/usr/local/emhttp/plugins/memtester-next"
T=$(mktemp -d); trap 'pkill -f "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

cp -R "$SRC" "$T/plug"; chmod 755 "$T"/plug/scripts/*
cat > "$T/memtester" <<'S'
#!/bin/bash
echo "args: $*"
[ -f "$MTN_DIR.slow" ] && exec -a "$0" sleep 20   # named like the real binary
exit $(cat "$MTN_DIR.code" 2>/dev/null || echo 0)
S
cat > "$T/notify" <<'S'
#!/bin/bash
echo "$*" >> "$MTN_DIR.notify"
S
chmod 755 "$T/memtester" "$T/notify"
export MTN_PLUG="$T/plug" MTN_DIR="$T/state" MTN_BIN="$T/memtester" MTN_NOTIFY="$T/notify"
S="$T/plug/scripts"
wait_done() { for i in $(seq 50); do flock -n "$MTN_DIR.lock" true 2>/dev/null && [ -s "$MTN_DIR/lastfinish" ] && return; sleep 0.2; done; }

"$S/start" 1 1 "" "" "" "" 64M 2 >/dev/null; wait_done
check "a run passes its arguments on" 'grep -q "args: 64M 2" "$MTN_DIR/log"'
check "success is reported" 'grep -q "finished without errors" "$MTN_DIR/log"'
check "and notified" 'grep -q "Success" "$MTN_DIR.notify"'
rm -f "$MTN_DIR.notify"; echo 4 > "$MTN_DIR.code"
"$S/start" 0 0 1M >/dev/null; wait_done
check "a failed test is reported" 'grep -q "Error during Test" "$MTN_DIR/log"'
check "no notification unless asked" '[ ! -e "$MTN_DIR.notify" ]'
rm -f "$MTN_DIR.code"

for bad in "abc" "0" "5X" "64M;id"; do
  "$S/start" 0 0 "$bad" >/dev/null
  check "size '$bad' is refused" 'grep -q "Not started" "$MTN_DIR/errlog"'
done
"$S/start" 0 0 64M two >/dev/null; check "bad loops are refused" 'grep -q "loops" "$MTN_DIR/errlog"'
"$S/start" 0 0 -p zz 64M >/dev/null; check "a bad address is refused" 'grep -q "hexadecimal" "$MTN_DIR/errlog"'
"$S/start" 0 0 -d /dev/null 64M >/dev/null; check "a device needs an address" 'grep -q "starting point" "$MTN_DIR/errlog"'
"$S/start" 0 0 -p 0x10 -d /etc/passwd 64M >/dev/null; check "a device must be under /dev" 'grep -q "under /dev" "$MTN_DIR/errlog"'
"$S/start" 0 0 -p 0x10 -d /dev/null 64M >/dev/null; wait_done
check "address and device are passed on" 'grep -q "args: -p 0x10 -d /dev/null 64M" "$MTN_DIR/log"'

touch "$MTN_DIR.slow"; rm -f "$MTN_DIR/lastfinish"
"$S/start" 0 1 8M >/dev/null
check "a second run is refused while one runs" '"$S/start" 0 0 16M | grep -q "already running"'
check "...without touching the first one's log" 'grep -q "8M" "$MTN_DIR/log" && ! grep -q "Not started" "$MTN_DIR/log"'
check "logs cannot be cleared during a run" '"$S/clear" | grep -q "stop it first" && [ -s "$MTN_DIR/log" ]'
"$S/stop" >/dev/null; sleep 1
check "stop ends the run and says so" 'grep -q "interrupted" "$MTN_DIR/log" && flock -n "$MTN_DIR.lock" true'
rm -f "$MTN_DIR.slow"
"$S/clear" >/dev/null; check "clear removes the logs" '[ ! -e "$MTN_DIR/log" ]'

check "PHP files parse" 'for f in "$T"/plug/include/*.php "$T"/plug/*.page; do php -l "$f" >/dev/null || exit 1; done'
mkdir -p "$MTN_DIR"
check "a short log is shown whole, a long one by its end" 'php -r '\''
  require getenv("MTN_PLUG")."/include/helpers.php";
  $f = getenv("MTN_DIR")."/log";
  file_put_contents($f, "one\ntwo\n"); if (mtn_tail($f) !== "one\ntwo\n") exit(1);
  file_put_contents($f, str_repeat("x", 99)."\n"); for ($i = 0; $i < 4000; $i++) file_put_contents($f, str_repeat("y", 99)."\n", FILE_APPEND);
  file_put_contents($f, "THE END\n", FILE_APPEND); $t = mtn_tail($f);
  if (strlen($t) > 262300 || strpos($t, "Showing the last") === false || substr($t, -8) !== "THE END\n" || strpos($t, "x") !== false) exit(1);
  if (mem_humanFileSize(0) !== "0 B") exit(1);'\'''
check "the log endpoint escapes HTML" 'echo "<b>x</b>" > "$MTN_DIR/log"; php -r '\''$_GET["type"]="regular"; include getenv("MTN_PLUG")."/include/log.php";'\'' | grep -q "&lt;b&gt;x"'

echo "memtester-next: $pass passed, $fail failed"
[ "$fail" -eq 0 ]

#!/usr/bin/env bash
# Runs log_event_counter.sh on the example logs and checks the output.
set -uo pipefail
cd "$(dirname "$0")" || exit 1

failures=0
check() {
    local name="$1" expected="$2"
    shift 2
    local actual
    actual=$(./log_event_counter.sh "$@" 2>/dev/null)
    if [ "$actual" = "$expected" ]; then
        echo "ok    $name"
    else
        echo "FAIL  $name"
        diff <(echo "$expected") <(echo "$actual") | sed 's/^/      /'
        failures=$((failures + 1))
    fi
}

check "ISO dates, with and without a time" \
"4 2025-04-06
2 2025-04-07
1 2025-04-08" examples/app.log

check "syslog dates sort by month, not by name" \
"2 Jan 1
3 Jan 2
1 Dec 31" examples/syslog.log

check "several files are counted together" \
"4 2025-04-06
2 2025-04-07
1 2025-04-08
2 Jan 1
3 Jan 2
1 Dec 31" examples/app.log examples/syslog.log

check "standard input" "1 2025-04-08" - <<< "2025-04-08 one line"

check "Windows line endings" "2 2025-04-06" - < <(printf '2025-04-06 a\r\n2025-04-06 b\r\n')

skipped=$(./log_event_counter.sh examples/app.log 2>&1 >/dev/null)
if [ "$skipped" = "1 line(s) without a date were skipped" ]; then
    echo "ok    blank lines are skipped and reported"
else
    echo "FAIL  blank lines are skipped and reported: got '$skipped'"
    failures=$((failures + 1))
fi

if ./log_event_counter.sh no-such-file.log 2>/dev/null; then
    echo "FAIL  a missing file exits with an error"
    failures=$((failures + 1))
else
    echo "ok    a missing file exits with an error"
fi

echo
[ "$failures" -eq 0 ] && echo "All tests passed." || echo "$failures test(s) failed."
exit "$failures"

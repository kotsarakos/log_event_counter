#!/usr/bin/env bash
# Counts the events in a log file for each day.
#
# Each line counts as one event on the day it starts with. Two date formats
# are understood, and a file may mix them:
#   ISO 8601   2025-04-06 ...  or  2025-04-06T10:00:00 ...
#   syslog     Apr  6 10:00:01 host ...   (no year, so these days sort by month)
# Lines without a date at the start, such as blank lines, are skipped and the
# number of them is reported on stderr.
#
# Output: one line per day, "<count> <day>", in date order.

set -euo pipefail

usage() {
    echo "Usage: $(basename "$0") <log_file>..." >&2
    echo "       Use - to read from standard input." >&2
}

if [ "$#" -eq 0 ]; then
    usage
    exit 1
fi

if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    usage
    exit 0
fi

# Check that every file exists before reading any of them
for file in "$@"; do
    if [ "$file" != "-" ] && [ ! -f "$file" ]; then
        echo "The log file $file does not exist." >&2
        exit 1
    fi
    if [ "$file" != "-" ] && [ ! -r "$file" ]; then
        echo "The log file $file cannot be read." >&2
        exit 1
    fi
done

# awk turns each line into a sort key and the label to print, and counts them.
# ISO dates sort as text. Syslog dates get a key of month number and day,
# so Jan comes before Dec. sort puts the days in order, cut drops the key.
awk '
    BEGIN {
        split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", names, " ")
        for (i = 1; i <= 12; i++) month[names[i]] = i
    }
    { sub(/\r$/, "") }   # logs saved on Windows end their lines with CR
    /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/ {
        day = substr($0, 1, 10)
        key[day] = "0 " day
        count[day]++
        next
    }
    ($1 in month) && $2 ~ /^[0-9]+$/ {
        day = $1 " " ($2 + 0)
        key[day] = sprintf("1 %02d %02d", month[$1], $2)
        count[day]++
        next
    }
    { skipped++ }
    END {
        for (day in count) printf "%s\t%d %s\n", key[day], count[day], day
        if (skipped) printf "%d line(s) without a date were skipped\n", skipped | "cat 1>&2"
    }
' "$@" | LC_ALL=C sort | cut -f2-

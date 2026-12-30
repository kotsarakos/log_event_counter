<p align="center">
  <img src="assets/banner.svg" alt="Log event counter: eight log lines go in and come out as one count per day, 4 on 2025-04-06, 2 on 2025-04-07 and 1 on 2025-04-08" width="100%">
</p>

<p align="center">
  <img alt="Bash" src="https://img.shields.io/badge/Bash-script-818cf8?style=flat-square&labelColor=0a0d1f&logo=gnubash&logoColor=white">
  <img alt="awk" src="https://img.shields.io/badge/awk-gawk%20%7C%20mawk-22d3ee?style=flat-square&labelColor=0a0d1f">
  <img alt="ShellCheck" src="https://img.shields.io/badge/ShellCheck-clean-34d399?style=flat-square&labelColor=0a0d1f">
  <img alt="Tests" src="https://img.shields.io/badge/tests-7%20passing-6366f1?style=flat-square&labelColor=0a0d1f">
</p>

A small Bash script that reads a log file and tells you how many events happened
on each day. Every line that starts with a date counts as one event on that day.
It reads the file once, so a million lines take well under a second.

## Contents

- [Usage](#usage)
- [Date formats](#date-formats)
- [How it works](#how-it-works)
- [Tests](#tests)
- [Project layout](#project-layout)

## Usage

```bash
chmod +x log_event_counter.sh     # once, if your clone did not keep the mode

./log_event_counter.sh <log_file>...
```

You can pass several files, and their events are counted together. Use `-` to
read from standard input:

```bash
journalctl --since today --no-pager | ./log_event_counter.sh -
zcat /var/log/syslog.2.gz | ./log_event_counter.sh - /var/log/syslog
```

For [`examples/app.log`](examples/app.log):

```
2025-04-06 08:12:03 INFO  server started on port 8080
2025-04-06 08:15:41 WARN  slow query: 1.8s
2025-04-06T09:02:10Z ERROR connection reset by peer
2025-04-07 00:00:05 INFO  log rotated
2025-04-07 13:44:19 INFO  user signed in
2025-04-06 23:59:58 INFO  backup finished

2025-04-08 06:30:00 INFO  health check ok
```

the script prints:

```
$ ./log_event_counter.sh examples/app.log
1 line(s) without a date were skipped
4 2025-04-06
2 2025-04-07
1 2025-04-08
```

Each output line is `<count> <day>`, in date order. The note about skipped
lines goes to stderr, so piping the output into another command only passes the
counts on. If a file does not exist or cannot be read, the script says so and
exits with status 1 before reading anything.

## Date formats

| Format | Example line | Counted as |
| --- | --- | --- |
| ISO 8601 date | `2025-04-06 08:12:03 INFO ...` | `2025-04-06` |
| ISO 8601 timestamp | `2025-04-06T09:02:10Z ERROR ...` | `2025-04-06` |
| syslog | `Jan  2 10:20:33 web01 sshd[3301]: ...` | `Jan 2` |

A file can mix the formats. Syslog lines carry no year, so their days are listed
after the ISO ones and in calendar order, January to December, not by month name.
See [`examples/syslog.log`](examples/syslog.log):

```
$ ./log_event_counter.sh examples/syslog.log
2 Jan 1
3 Jan 2
1 Dec 31
```

Lines ending in `\r\n`, from logs saved on Windows, are read the same way.

## How it works

The work happens in one `awk` program, followed by `sort` and `cut`:

1. For each line, `awk` checks whether it starts with an ISO date
   (`YYYY-MM-DD`) or a syslog date (a month name and a day number). Any other
   line is skipped.
2. It adds one to the counter for that day, and stores a sort key next to it:
   the date itself for ISO days, the month number and day for syslog days.
3. At the end it prints `key<TAB>count day` for every day.
4. `sort` puts the lines in key order and `cut` drops the key.

Counting in `awk` means only one line per day reaches `sort`, not one per
event, which is what keeps large logs fast.

## Tests

```bash
./test.sh
```

`test.sh` runs the script on the example logs and on a few inputs made on the
spot, and compares the output:

```
ok    ISO dates, with and without a time
ok    syslog dates sort by month, not by name
ok    several files are counted together
ok    standard input
ok    Windows line endings
ok    blank lines are skipped and reported
ok    a missing file exits with an error

All tests passed.
```

## Project layout

```
log_event_counter.sh    the script
test.sh                 the tests
examples/app.log        a sample log with ISO dates
examples/syslog.log     a sample syslog
assets/banner.svg       the banner above
```

<br>

<p align="center">
  <sub>Made by <a href="https://github.com/kotsarakos"><b>Konstantinos Kotsaras</b></a> · <a href="https://kotsaras.dev">kotsaras.dev</a></sub>
</p>

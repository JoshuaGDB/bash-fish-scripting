# ssh_log_analyzer.sh

A Bash script that analyzes SSH logs. It reports failed and successful logins, top IP addresses and usernames, suspicious addresses, and successful logins from addresses that failed earlier. It reads `/var/log/auth.log` or `journalctl`, and prints the result as text, CSV, or JSON.

The script is meant for learning and for analyzing logs on servers you own or are authorized to inspect.

## Requirements

- Bash 4 or newer.
- `awk` (mawk or gawk), `sort`, `uniq`, `head`, `grep`, `sed`.
- Reading `auth.log` usually requires root or membership in the `adm` group.
- The `journal` source requires `journalctl` and access to the journal (the `systemd-journal` or `adm` group, or sudo).

## Quick start

```bash
sudo ./ssh_log_analyzer.sh                       # /var/log/auth.log, text, top 5
./ssh_log_analyzer.sh -f example_auth.log -t 3   # custom file, threshold 3
./ssh_log_analyzer.sh -f example_auth.log -4 -o json
```

## Options

| Option | Meaning | Default |
|--------|---------|---------|
| `-f FILE` | Log file to analyze. Using `-f` also selects the `file` source | `/var/log/auth.log` |
| `-s SOURCE` | `auto`, `file`, or `journal` | `auto` |
| `-4` | Count only IPv4 (including IPv4-mapped `::ffff:a.b.c.d`) | all versions |
| `-6` | Count only IPv6 (excluding IPv4-mapped) | all versions |
| `-n N` | Number of lines shown in the top lists | `5` |
| `-t N` | Failed-attempt threshold for marking an IP as suspicious | `5` |
| `-o FORMAT` | `text`, `csv`, or `json` | `text` |
| `-h` | Show help | |

Source selection with `auto`:

1. If the file from `-f` (or `/var/log/auth.log`) is readable, the file is used.
2. Otherwise, if `journalctl` is available, the journal is used (`journalctl -u ssh -u sshd`).
3. Otherwise the script exits with an error.

`-f` and `-s` are applied in order, and the last one wins. `-f file -s journal` reads the journal, while `-s journal -f file` reads the file. It is best not to pass both.

Exit codes: `0` for success, `1` for an access or source error, `2` for invalid arguments.

## How it works

The work happens in four stages.

### 1. Reading and parsing lines (`parse_events`)

Only lines with the `sshd[...]:` or `sshd:` marker are used, so cron, sudo, and other services are ignored. Three things are extracted from each line: the event type, the username, and the IP address. These lines are recognized:

- `Failed password for [invalid user] USER from IP` and `Failed publickey for USER from IP` — event `FAIL`.
- `Invalid user USER from IP` — event `FAIL`.
- `Accepted password|publickey for USER from IP` — event `OK`.

The output of this stage is TSV with four fields: `type`, `user`, `IP`, `version`.

### 2. IP version detection (`ipver`)

The version is determined during parsing, using these rules in order:

1. `::ffff:a.b.c.d` (IPv4-mapped, dotted) → `IPv4`.
2. `::ffff:xxxx:yyyy` (IPv4-mapped, hex) → `IPv4`.
3. Any other address containing a colon → `IPv6`.
4. Four dot-separated numbers → `IPv4`.
5. Anything else → `unknown`.

If the `-4` or `-6` filter is set, events of the other version are dropped at this stage and do not appear in any statistics.

### 3. Aggregation (`aggregate`)

A single awk pass over the events counts:

- the total number of failed attempts and successful logins;
- failures and successes per IP version;
- failures per IP and per username;
- successful logins per user-and-IP pair;
- suspicious IPs: those with at least `-t` failures;
- logins "after failures": a successful login from an IP that already appeared in failure lines. Order matters: a login that happened before the first failure from that IP is not listed.

The output of this stage is TSV with four fields: `kind`, `value`, `count`, `version`. The version field is `IPv4`, `IPv6`, or `unknown` for rows with an IP, and `-` for rows without one.

### 4. Output (`render_text`, `render_csv`, `render_json`)

- **text** — sections with top lists. Lists are sorted by count in descending order and limited by `-n`. The IP version is shown in square brackets next to each IP.
- **csv** — all aggregate rows with the header `kind,value,count,ip_version`. Values are quoted and internal double quotes are escaped. `-n` has no effect on CSV.
- **json** — an array of objects with the keys `kind`, `value`, `count`, and `ip_version`. Backslashes and quotes are escaped. `-n` has no effect on JSON.

## Example output

File `example_auth.log`, command `./ssh_log_analyzer.sh -f example_auth.log -t 3`:

```
Source: example_auth.log

=== Summary ===
Failed attempts:    7
Successful logins:  3

=== Failed attempts by IP version ===
     6  IPv4
     1  IPv6

=== Successful logins by IP version ===
     2  IPv4
     1  IPv6

=== Top IP addresses with failed attempts ===
     3  203.0.113.5 [IPv4]
     2  198.51.100.7 [IPv4]
     1  192.0.2.10 [IPv4]
     1  2001:db8::5 [IPv6]

=== Suspicious IPs (failures >= 3) ===
     3  203.0.113.5 [IPv4]

=== Top usernames targeted ===
     3  root
     2  admin
     1  ivan
     1  test

=== Successful logins ===
     1  admin (2001:db8::5) [IPv6]
     1  ivan (192.0.2.10) [IPv4]
     1  root (192.0.2.10) [IPv4]

=== WARNING: successful login from an IP that failed earlier ===
     1  admin (2001:db8::5) [IPv6]
     1  root (192.0.2.10) [IPv4]
```

How to read this example:

- `203.0.113.5` tried 3 times and was marked suspicious with threshold 3.
- `root` logged in from `192.0.2.10` after two failures from the same address. This is a reason to check who actually logged in.
- The login by `ivan` from `192.0.2.10` happened before the first failure from that address, so it is not in the WARNING section.

Example CSV with the `-4` filter:

```
kind,value,count,ip_version
total_fail,"-",6,-
total_ok,"-",2,-
fail_by_version,"IPv4",6,-
```

## Limitations

- The script parses only OpenSSH message formats on Linux. Other daemons or non-standard messages are not counted.
- The "successful login after failures" section shows a fact, but does not prove a break-in. Check such logins manually.
- Hex-form IPv4-mapped addresses are matched by pattern and are rare. Unusual notations may be classified as `IPv6` or `unknown`.
- If both `-4` and `-6` are given, the last one wins.
- The script loads results through awk and sorting. For very large files (gigabytes), narrow the input first, for example with `journalctl --since`.
- Top lists and suspicious IPs are computed over the whole input. There is no date filtering yet.

## Possible improvements

- Time-range filtering (`--since`, `--until`).
- A separate label for IPv4-mapped addresses, distinct from plain IPv4.
- Writing output to a file with rotation, and scheduled reports via cron.
- An allowlist of known addresses so your own IPs are not reported as suspicious.

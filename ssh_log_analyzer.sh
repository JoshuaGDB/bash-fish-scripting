#!/usr/bin/env bash
# SSH log analyzer.
#  - reads /var/log/auth.log or journalctl (units ssh/sshd);
#  - detects the IP version while parsing each line:
#    IPv4, IPv4-mapped IPv6 (::ffff:a.b.c.d) counted as IPv4, other addresses with ':' as IPv6;
#  - version filter: -4 (IPv4 only) or -6 (IPv6 only);
#  - counts failed and successful logins, top IPs and usernames;
#  - flags IPs with failures >= threshold;
#  - flags successful logins from an IP that failed earlier;
#  - outputs text, CSV or JSON.

set -euo pipefail

LOG_FILE="/var/log/auth.log"
TOP_N=5
THRESHOLD=5
SOURCE="auto"     # auto | file | journal
FORMAT="text"     # text | csv | json
IP_FILTER=""      # "" (all) | IPv4 | IPv6

usage() {
    cat <<USAGE
Usage: $(basename "$0") [options]

  -f FILE      log file to analyze (default: /var/log/auth.log)
  -s SOURCE    auto (default), file, or journal (journalctl -u ssh -u sshd)
  -4           count only IPv4 (including IPv4-mapped ::ffff:a.b.c.d)
  -6           count only IPv6 (excluding IPv4-mapped addresses)
  -n N         number of lines in the top lists (default: 5)
  -t N         failed-attempt threshold for a suspicious IP (default: 5)
  -o FORMAT    text (default), csv, or json
  -h           show this help

Examples:
  sudo $(basename "$0")
  $(basename "$0") -f sample_auth.log -t 2 -o json
  $(basename "$0") -f sample_auth.log -6
USAGE
}

die() {
    echo "Error: $*" >&2
    exit 1
}

# ---------- Event sources ----------

# Extracts events from sshd lines as TSV with four fields:
#   FAIL|OK <TAB> user <TAB> IP <TAB> version (IPv4|IPv6|unknown)
# If IP_FILTER is set, events of other versions are dropped.
parse_events() {
    awk -v want="$IP_FILTER" '
        function ipver(ip, l) {
            l = tolower(ip)
            if (l ~ /^::ffff:[0-9.]+$/)              return "IPv4"   # IPv4-mapped, dotted
            if (l ~ /^::ffff:[0-9a-f]+:[0-9a-f]+$/)  return "IPv4"   # IPv4-mapped, hex
            if (l ~ /:/)                             return "IPv6"
            if (l ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) return "IPv4"
            return "unknown"
        }
        function emit(kind, user, ip,   ver) {
            ver = ipver(ip)
            if (want != "" && ver != want) return
            printf "%s\t%s\t%s\t%s\n", kind, user, ip, ver
        }
        /sshd(\[[0-9]+\])?:/ {
            if (match($0, /(Failed (password|publickey) for (invalid user )?|Invalid user )[^ ]+ from [^ ]+/)) {
                n = split(substr($0, RSTART, RLENGTH), p, " ")
                emit("FAIL", p[n-2], p[n])
            } else if (match($0, /Accepted (password|publickey) for [^ ]+ from [^ ]+/)) {
                n = split(substr($0, RSTART, RLENGTH), p, " ")
                emit("OK", p[n-2], p[n])
            }
        }'
}

source_events() {
    case "$SOURCE" in
        file)
            parse_events < "$LOG_FILE"
            ;;
        journal)
            journalctl -u ssh -u sshd --no-pager 2>/dev/null | parse_events
            ;;
    esac
}

# ---------- Aggregation ----------
# Output: TSV with four fields: kind <TAB> value <TAB> count <TAB> IP version
# Version: IPv4, IPv6, unknown for rows with an IP, or "-" for rows without one

aggregate() {
    awk -F'\t' -v T="$THRESHOLD" '
        $1 == "FAIL" {
            total_fail++
            ip_fail[$3]++
            ip_ver[$3] = $4
            user_fail[$2]++
            failed_from[$3]++
            fail_ver[$4]++
        }
        $1 == "OK" {
            total_ok++
            key = $2 " (" $3 ")"
            login[key]++
            login_ver[key] = $4
            ip_ver[$3] = $4
            ok_ver[$4]++
            # successful login from an IP that had failures earlier
            if ($3 in failed_from) { after[key]++; after_ver[key] = $4 }
        }
        END {
            printf "total_fail\t-\t%d\t-\n", total_fail + 0
            printf "total_ok\t-\t%d\t-\n", total_ok + 0
            for (v in fail_ver) printf "fail_by_version\t%s\t%d\t-\n", v, fail_ver[v]
            for (v in ok_ver)   printf "ok_by_version\t%s\t%d\t-\n", v, ok_ver[v]
            for (ip in ip_fail) {
                printf "ip_fail\t%s\t%d\t%s\n", ip, ip_fail[ip], ip_ver[ip]
                if (ip_fail[ip] >= T) printf "suspicious_ip\t%s\t%d\t%s\n", ip, ip_fail[ip], ip_ver[ip]
            }
            for (u in user_fail) printf "user_fail\t%s\t%d\t-\n", u, user_fail[u]
            for (l in login)     printf "login_ok\t%s\t%d\t%s\n", l, login[l], login_ver[l]
            for (a in after)     printf "ok_after_fail\t%s\t%d\t%s\n", a, after[a], after_ver[a]
        }'
}

# ---------- Output ----------

value_of() {   # value_of <kind> — value from the aggregate (for totals)
    awk -F'\t' -v k="$1" '$1 == k { print $3 }' <<< "$AGG"
}

# top_rows <kind> — rows of that kind, sorted by count, at most TOP_N
top_rows() {
    awk -F'\t' -v k="$1" '$1 == k' <<< "$AGG" | sort -t$'\t' -k3,3nr | head -n "$TOP_N"
}

print_list() {  # print_list <kind> — "  count  value [version]"
    local kind="$1" rows
    rows=$(top_rows "$kind" || true)
    if [[ -z "$rows" ]]; then
        echo "  none"
    else
        while IFS=$'\t' read -r _ value count version; do
            if [[ "$version" == "-" ]]; then
                printf "%6s  %s\n" "$count" "$value"
            else
                printf "%6s  %s [%s]\n" "$count" "$value" "$version"
            fi
        done <<< "$rows"
    fi
}

render_text() {
    echo "=== Summary ==="
    [[ -n "$IP_FILTER" ]] && echo "IP version filter:  $IP_FILTER"
    echo "Failed attempts:    $(value_of total_fail)"
    echo "Successful logins:  $(value_of total_ok)"
    echo

    echo "=== Failed attempts by IP version ==="
    print_list fail_by_version
    echo

    echo "=== Successful logins by IP version ==="
    print_list ok_by_version
    echo

    echo "=== Top IP addresses with failed attempts ==="
    print_list ip_fail
    echo

    echo "=== Suspicious IPs (failures >= $THRESHOLD) ==="
    print_list suspicious_ip
    echo

    echo "=== Top usernames targeted ==="
    print_list user_fail
    echo

    echo "=== Successful logins ==="
    print_list login_ok
    echo

    echo "=== WARNING: successful login from an IP that failed earlier ==="
    print_list ok_after_fail
}

render_csv() {
    echo "kind,value,count,ip_version"
    awk -F'\t' 'BEGIN { OFS = "," }
        {
            v = $2
            gsub(/"/, "\"\"", v)
            print $1, "\"" v "\"", $3, $4
        }' <<< "$AGG"
}

render_json() {
    awk -F'\t' '
        BEGIN { print "[" ; first = 1 }
        {
            v = $2
            gsub(/\\/, "\\\\", v)
            gsub(/"/, "\\\"", v)
            if (!first) print ","
            first = 0
            printf "  {\"kind\": \"%s\", \"value\": \"%s\", \"count\": %s, \"ip_version\": \"%s\"}", $1, v, $3, $4
        }
        END { print ""; print "]" }' <<< "$AGG"
}

# ---------- Main ----------

main() {
    local opt

    while getopts ":f:s:n:t:o:h46" opt; do
        case $opt in
            f) LOG_FILE="$OPTARG"; SOURCE="file" ;;
            s) SOURCE="$OPTARG" ;;
            n) TOP_N="$OPTARG" ;;
            t) THRESHOLD="$OPTARG" ;;
            o) FORMAT="$OPTARG" ;;
            4) IP_FILTER="IPv4" ;;
            6) IP_FILTER="IPv6" ;;
            h) usage; exit 0 ;;
            \?) echo "Unknown option: -$OPTARG" >&2; usage >&2; exit 2 ;;
            :)  echo "Option -$OPTARG requires a value" >&2; exit 2 ;;
        esac
    done

    [[ "$TOP_N" =~ ^[1-9][0-9]*$ ]]     || { echo "Error: -n must be a positive integer" >&2; exit 2; }
    [[ "$THRESHOLD" =~ ^[1-9][0-9]*$ ]] || { echo "Error: -t must be a positive integer" >&2; exit 2; }
    case "$FORMAT" in text|csv|json) ;; *) echo "Error: -o must be text, csv, or json" >&2; exit 2 ;; esac
    case "$SOURCE" in auto|file|journal) ;; *) echo "Error: -s must be auto, file, or journal" >&2; exit 2 ;; esac

    # Choose the source
    if [[ "$SOURCE" == "auto" ]]; then
        if [[ -r "$LOG_FILE" ]]; then
            SOURCE="file"
        elif command -v journalctl >/dev/null 2>&1; then
            SOURCE="journal"
        else
            die "no readable log file '$LOG_FILE' and no journalctl (try sudo or -f FILE)"
        fi
    fi

    if [[ "$SOURCE" == "file" ]]; then
        [[ -r "$LOG_FILE" ]] || die "file '$LOG_FILE' not found or not readable (you may need sudo)"
        [[ "$FORMAT" == "text" ]] && echo "Source: $LOG_FILE" && echo
    else
        command -v journalctl >/dev/null 2>&1 || die "journalctl not found"
        journalctl --no-pager -n 1 >/dev/null 2>&1 \
            || die "no access to journalctl (run with sudo or add the user to the systemd-journal/adm group)"
        [[ "$FORMAT" == "text" ]] && echo "Source: journalctl -u ssh -u sshd" && echo
    fi

    AGG=$(source_events | aggregate)

    case "$FORMAT" in
        text) render_text ;;
        csv)  render_csv ;;
        json) render_json ;;
    esac
}

main "$@"

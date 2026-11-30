#!/usr/bin/env bats

setup() {
    ANALYZER="$BATS_TEST_DIRNAME/../ssh_log_analyzer.sh"
    LOG="$BATS_TEST_DIRNAME/../example_auth.log"
}

# ---------- Options and errors ----------

@test "help prints usage and exits 0" {
    run bash "$ANALYZER" -h
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "unknown output format exits 2" {
    run bash "$ANALYZER" -f "$LOG" -o xml
    [ "$status" -eq 2 ]
}

@test "zero threshold exits 2" {
    run bash "$ANALYZER" -f "$LOG" -t 0
    [ "$status" -eq 2 ]
}

@test "non-numeric top count exits 2" {
    run bash "$ANALYZER" -f "$LOG" -n abc
    [ "$status" -eq 2 ]
}

@test "missing log file exits 1" {
    run bash "$ANALYZER" -f "$BATS_TEST_TMPDIR/does-not-exist.log"
    [ "$status" -eq 1 ]
    [[ "$output" == *"not found or not readable"* ]]
}

# ---------- Text output ----------

@test "summary counts failed and successful logins" {
    run bash "$ANALYZER" -f "$LOG"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Failed attempts:    7"* ]]
    [[ "$output" == *"Successful logins:  3"* ]]
}

@test "cron lines are ignored" {
    run bash "$ANALYZER" -f "$LOG" -o csv
    [[ "$output" != *"CRON"* ]]
}

@test "suspicious IP is flagged at threshold 3" {
    run bash "$ANALYZER" -f "$LOG" -t 3
    section=$(sed -n '/Suspicious IPs/,/Top usernames/p' <<< "$output")
    [[ "$section" == *"203.0.113.5 [IPv4]"* ]]
}

@test "no suspicious IPs when threshold is high" {
    run bash "$ANALYZER" -f "$LOG" -t 10
    section=$(sed -n '/Suspicious IPs/,/Top usernames/p' <<< "$output")
    [[ "$section" == *"none"* ]]
}

@test "login after earlier failures is flagged, login before failures is not" {
    run bash "$ANALYZER" -f "$LOG"
    warning=$(sed -n '/WARNING/,$p' <<< "$output")
    [[ "$warning" == *"root (192.0.2.10)"* ]]
    [[ "$warning" != *"ivan (192.0.2.10)"* ]]
}

@test "IPv6 addresses are labelled IPv6" {
    run bash "$ANALYZER" -f "$LOG"
    [[ "$output" == *"2001:db8::5 [IPv6]"* ]]
}

# ---------- IP version and filters ----------

@test "-4 counts only IPv4 events" {
    run bash "$ANALYZER" -f "$LOG" -4 -o csv
    [[ "$output" == *'total_fail,"-",6,-'* ]]
    [[ "$output" != *"2001:db8::5"* ]]
}

@test "-6 counts only IPv6 events" {
    run bash "$ANALYZER" -f "$LOG" -6 -o csv
    [[ "$output" == *'total_fail,"-",1,-'* ]]
    [[ "$output" == *"2001:db8::5"* ]]
}

@test "IPv4-mapped IPv6 addresses count as IPv4 (dotted and hex)" {
    printf '%s\n' \
        'Nov 30 10:00:00 srv sshd[1]: Failed password for root from ::ffff:192.0.2.77 port 1 ssh2' \
        'Nov 30 10:00:01 srv sshd[2]: Failed password for root from ::ffff:c000:201 port 1 ssh2' \
        > "$BATS_TEST_TMPDIR/mapped.log"
    run bash "$ANALYZER" -f "$BATS_TEST_TMPDIR/mapped.log" -6 -o csv
    [ "$status" -eq 0 ]
    [[ "$output" == *'total_fail,"-",0,-'* ]]
    run bash "$ANALYZER" -f "$BATS_TEST_TMPDIR/mapped.log" -4 -o csv
    [[ "$output" == *'fail_by_version,"IPv4",2,-'* ]]
}

# ---------- CSV and JSON ----------

@test "CSV has the expected header" {
    run bash "$ANALYZER" -f "$LOG" -o csv
    [ "${lines[0]}" = "kind,value,count,ip_version" ]
}

@test "JSON output is a valid array (checked with python3)" {
    command -v python3 >/dev/null || skip "python3 not installed"
    run bash "$ANALYZER" -f "$LOG" -o json
    printf '%s\n' "$output" | python3 -I -c 'import json,sys; d=json.load(sys.stdin); assert isinstance(d, list) and d'
}

@test "JSON escapes backslashes and quotes in usernames" {
    printf '%s\n' 'Nov 30 10:00:00 srv sshd[1]: Failed password for "quoted\user" from 203.0.113.9 port 1 ssh2' \
        > "$BATS_TEST_TMPDIR/quote.log"
    run bash "$ANALYZER" -f "$BATS_TEST_TMPDIR/quote.log" -o json
    [[ "$output" == *'"value": "\"quoted\\user\""'* ]]
}

# ---------- Sources ----------

@test "journal source reads journalctl output (fake journalctl)" {
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    cat > "$BATS_TEST_TMPDIR/bin/journalctl" <<FAKE
#!/usr/bin/env bash
if [[ "\$1" == "--no-pager" && "\$2" == "-n" ]]; then exit 0; fi
cat "$LOG"
FAKE
    chmod +x "$BATS_TEST_TMPDIR/bin/journalctl"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" run bash "$ANALYZER" -s journal
    [ "$status" -eq 0 ]
    [[ "$output" == *"Source: journalctl -u ssh -u sshd"* ]]
    [[ "$output" == *"Failed attempts:    7"* ]]
}

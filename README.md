# bash-fish-scripting

Bash scripts for training and automation. Most scripts define a function, call it, and print the result. Scripts `1`, `3`, `4` and `5` read input from the user, so they wait for it when run.

Run any script with:

```bash
bash <script>.sh
```

## Scripts

| File | Description |
|------|-------------|
| `1_get_name.sh` | Asks for a name and city/country, then prints a greeting. The city prompt times out after 10 seconds. |
| `2_server_date.sh` | Prints the current date and time. |
| `3_get_three_numbers.sh` | Reads three numbers and prints their sum. |
| `4_get_avg_number.sh` | Reads three numbers and prints their integer average. |
| `5_output_three_parameters.sh` | Reads up to three values and prints them with a count of non-empty values. |
| `6_print_numbers.sh` | Prints the numbers 1 to 10, one per line. |
| `7_nums_sum.sh` | Prints the sum of 1 to 10 (`55`). |
| `8_max3.sh` | Prints the largest of three numbers, for three built-in examples. |
| `9_find_directory.sh` | Counts `*.sh` files in a directory. See [Known issues](#known-issues). |
| `10_find_directory_and_count_all_files.sh` | Counts all regular files in a directory, including subdirectories. See [Known issues](#known-issues). |
| `11_odd_nums_sum.sh` | Prints the sum of odd numbers from 1 to 10 (`25`). |
| `12_count_sum_start_and_finish.sh` | Prints the sum of integers from `start` to `finish` (`54` to `198` gives `18270`). |
| [`ssh_log_analyzer.sh`](ssh_log_analyzer.sh) | Analyzes SSH logs: failed and successful logins, top IPs and usernames, suspicious IPs, IPv4/IPv6 filters. Outputs text, CSV or JSON. See [SSH_LOG_ANALYZER.md](SSH_LOG_ANALYZER.md). |

## Example

```bash
printf "1 2 3\n" | bash 3_get_three_numbers.sh
# Sum: 6
```

## Requirements

Bash 4 or newer.

`ssh_log_analyzer.sh` also needs `awk`, `sort`, `uniq`, `head`, `grep` and `sed`. The `-s journal` option additionally needs `journalctl` and access to the system journal.

## Known issues

- `9_find_directory.sh` and `10_find_directory_and_count_all_files.sh`: the sample path `/log/bin` usually does not exist and prints an error. Change it to a real path.

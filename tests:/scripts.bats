#!/usr/bin/env bats

setup() {
    REPO="$BATS_TEST_DIRNAME/.."
}

# Runs a function from a script: run_fn <script> <function> [args...]
# Input can be piped in with <<<.
run_fn() {
    local script="$REPO/$1"; shift
    run bash -c 'source "$1"; shift; "$@"' _ "$script" "$@"
}

@test "every script has a bash shebang and passes bash -n" {
    for f in "$REPO"/[0-9]*.sh "$REPO"/ssh_log_analyzer.sh; do
        head -1 "$f" | grep -qx '#!/usr/bin/env bash'
        bash -n "$f"
    done
}

@test "2: prints time as HH MM SS" {
    run bash "$REPO/2_server_date.sh"
    [[ "${lines[0]}" =~ ^[0-9]{2}\ [0-9]{2}\ [0-9]{2}$ ]]
}

@test "1: greets the user and prints city and country" {
    run bash -c 'source "$1"; get_name' _ "$REPO/1_get_name.sh" <<< $'Ann\nParis France'
    [[ "$output" == *"Hello, Ann!"* ]]
    [[ "$output" == *"You are from Paris, France"* ]]
}

@test "3: sums three numbers" {
    run bash -c 'source "$1"; get_three_numbers' _ "$REPO/3_get_three_numbers.sh" <<< "1 2 3"
    [[ "$output" == *"Sum: 6"* ]]
}

@test "4: prints integer average" {
    run bash -c 'source "$1"; get_avg_number' _ "$REPO/4_get_avg_number.sh" <<< "1 2 6"
    [[ "$output" == *"Average number: 3"* ]]
}

@test "5: counts non-empty values" {
    run bash -c 'source "$1"; output_three_parameters' _ "$REPO/5_output_three_parameters.sh" <<< "1 2"
    [[ "$output" == *"Received numbers: 1 2"* ]]
    [[ "$output" == *"Count of numbers: 2"* ]]
}

@test "6: prints 1 to 10, one per line" {
    run_fn 6_print_numbers.sh print_numbers
    [ "${#lines[@]}" -eq 10 ]
    [ "${lines[0]}" = "1" ]
    [ "${lines[9]}" = "10" ]
}

@test "7: sums 1 to 10 to 55" {
    run_fn 7_nums_sum.sh nums_sum
    [ "$output" = "55" ]
}

@test "8: returns the largest of three numbers" {
    run_fn 8_max3.sh max3 5 8 9
    [ "$output" = "9" ]
    run_fn 8_max3.sh max3 100 400 677
    [ "$output" = "677" ]
}

@test "9: counts .sh files in a directory" {
    mkdir "$BATS_TEST_TMPDIR/d"
    touch "$BATS_TEST_TMPDIR/d/a.sh" "$BATS_TEST_TMPDIR/d/b.sh" "$BATS_TEST_TMPDIR/d/c.txt"
    run_fn 9_find_directory.sh find_directory_and_count_sh "$BATS_TEST_TMPDIR/d"
    [ "$output" = "2" ]
}

@test "9: missing directory exits 1" {
    run_fn 9_find_directory.sh find_directory_and_count_sh "$BATS_TEST_TMPDIR/nope"
    [ "$status" -eq 1 ]
}

@test "10: counts all files including subdirectories" {
    mkdir -p "$BATS_TEST_TMPDIR/e/sub"
    touch "$BATS_TEST_TMPDIR/e/a" "$BATS_TEST_TMPDIR/e/sub/b" "$BATS_TEST_TMPDIR/e/sub/c"
    run_fn 10_find_directory_and_count_all_files.sh find_directory_and_count_all_files "$BATS_TEST_TMPDIR/e"
    [ "$output" = "3" ]
}

@test "10: empty argument exits 2" {
    run_fn 10_find_directory_and_count_all_files.sh find_directory_and_count_all_files ""
    [ "$status" -eq 2 ]
}

@test "11: sums odd numbers 1 to 10 to 25" {
    run_fn 11_odd_nums_sum.sh odd_nums_sum
    [ "$output" = "25" ]
}

@test "12: sums 54 to 198 to 18270" {
    run_fn 12_count_sum_start_and_finish.sh count_sum_start_and_finish 54 198
    [ "$output" = "18270" ]
}

#!/usr/bin/env bash

output_three_parameters() {
    local a b c

    read -r -p "Enter 3 numbers separated by spaces: " a b c

    local count=0
    [[ -n "$a" ]] && ((count++))
    [[ -n "$b" ]] && ((count++))
    [[ -n "$c" ]] && ((count++))

    echo "Received numbers: $a $b $c"
    echo "Count of numbers: $count"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    output_three_parameters
fi

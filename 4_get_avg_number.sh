#!/usr/bin/env bash

get_avg_number() {
    read -r -p "Enter 3 numbers separated by spaces: " num1 num2 num3

    avg=$(( (num1 + num2 + num3) / 3 ))
    echo "Average number: $avg"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    get_avg_number
fi

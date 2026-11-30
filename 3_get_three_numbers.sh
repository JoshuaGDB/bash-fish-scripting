#!/usr/bin/env bash

get_three_numbers() {
    read -r -p "Enter 3 numbers separated by spaces: " num1 num2 num3

    sum=$(( num1 + num2 + num3 ))
    echo "Sum: $sum"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    get_three_numbers
fi

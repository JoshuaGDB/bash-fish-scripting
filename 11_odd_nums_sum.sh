#!/usr/bin/env bash

odd_nums_sum() {
    local sum=0
    for num in {1..10}; do
        if (( num % 2 != 0 )); then
            ((sum += num))
        fi
    done

    echo "$sum"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    odd_nums_sum
fi

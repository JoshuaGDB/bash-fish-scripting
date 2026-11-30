#!/usr/bin/env bash

nums_sum() {
    local sum=0
    for i in {1..10}; do
        ((sum += i))
    done
    echo "$sum"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    nums_sum
fi

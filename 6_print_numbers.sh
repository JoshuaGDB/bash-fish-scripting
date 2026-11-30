#!/usr/bin/env bash

print_numbers() {
    for i in {1..10}; do
        echo "$i"
    done
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    print_numbers
fi

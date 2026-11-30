#!/usr/bin/env bash

max3() {
    local a=$1
    local b=$2
    local c=$3
    local max=$a

    if (( b > max )); then
        max=$b
    fi

    if (( c > max )); then
        max=$c
    fi

    echo "$max"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    max3 5 8 9
    max3 100 400 677
    max3 99999 493992395295 592592495293992395
fi

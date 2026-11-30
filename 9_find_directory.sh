#!/usr/bin/env bash

find_directory_and_count_sh() {
    local dir="$1"

    if [[ ! -d "$dir" ]]; then
        echo "Error: '$dir' directory or path does not exist" >&2
        return 1
    fi

    local count=0
    local file

    for file in "$dir"/*.sh; do
        [[ -e "$file" ]] || continue
        ((count++))
    done

    echo "$count"
}

# Run only when executed directly, so tests can source this file.
# Usage: 9_find_directory.sh [DIR]   (default: your home directory)
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    find_directory_and_count_sh "${1:-$HOME}"
fi

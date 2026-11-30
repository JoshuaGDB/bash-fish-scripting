#!/usr/bin/env bash

find_directory_and_count_all_files() {
    local dir="$1"

    if [[ -z "$dir" ]]; then
        echo "Error: path was not passed" >&2
        return 2
    fi

    if [[ ! -d "$dir" ]]; then
        echo "Error: '$dir' directory or path does not exist" >&2
        return 1
    fi

    find "$dir" -type f -print0 | grep -zc .
}

# Run only when executed directly, so tests can source this file.
# Usage: 10_find_directory_and_count_all_files.sh [DIR]   (default: your home directory)
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    find_directory_and_count_all_files "${1:-$HOME}"
fi

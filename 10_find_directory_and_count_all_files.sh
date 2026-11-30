find_directory_and_count_all_files() {
    local dir="$1"

    if [[ -z "$dir" ]]; then
        echo "Error: path was not passed" >&2
        return 2
    fi

    if [[ ! -d "$dir" ]]; then
        echo "Errors: '$dir' directory or path does not exist" >&2
        return 1
    fi

    find "$dir" -type f -print0 | grep -zc .
}

find_directory_and_count_all_files /usr/local/bin
find_directory_and_count_all_files /log/bin
find_directory_and_count_all_files "$HOME"

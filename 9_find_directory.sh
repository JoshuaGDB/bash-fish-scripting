find_directory_and_count_sh() {
    local dir="$1"

    if [[ ! -d "$dir" ]]; then
        echo "Ошибка: '$dir' не директория или путь не существует" >&2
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

find_directory_and_count_sh /usr/local/bin
find_directory_and_count_sh /log/bin
find_directory_and_count_sh "$HOME"
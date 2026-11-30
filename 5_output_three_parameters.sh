output_three_parameters() {
    local a b c

    read -p "Введите 3 числа через пробел: " a b c

    local count=0
    [[ -n "$a" ]] && ((count++))
    [[ -n "$b" ]] && ((count++))
    [[ -n "$c" ]] && ((count++))

    echo "Получены числа: $a $b $c"
    echo "Количество чисел: $count" 
    
}

output_three_parameters
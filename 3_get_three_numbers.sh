get_three_numbers() {
    read -p "Введите 3 числа через пробел: " num1 num2 num3

    sum=$(( num1 + num2 + num3 ))
    echo "Сумма: $sum" 
}

get_three_numbers
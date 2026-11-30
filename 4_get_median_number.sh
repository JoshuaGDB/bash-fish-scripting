get_avg_number() {
    read -p "Введите 3 числа через пробел: " num1 num2 num3

    avg=$(( (num1 + num2 + num3) / 3 ))
    echo "Среднее число: "$avg 
} 

get_avg_number

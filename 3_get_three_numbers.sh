get_three_numbers() {
    read -p "Enter 3 numbers with space after each: " num1 num2 num3

    sum=$(( num1 + num2 + num3 ))
    echo "Sum: $sum" 
}

get_three_numbers

get_avg_number() {
    read -p "Enter 3 numbers with space after each: " num1 num2 num3

    avg=$(( (num1 + num2 + num3) / 3 ))
    echo "Average number: "$avg 
} 

get_avg_number

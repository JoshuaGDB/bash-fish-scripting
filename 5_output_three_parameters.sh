output_three_parameters() {
    local a b c

    read -p "Enter 3 numbers with space after each: " a b c

    local count=0
    [[ -n "$a" ]] && ((count++))
    [[ -n "$b" ]] && ((count++))
    [[ -n "$c" ]] && ((count++))

    echo "Received numbers: $a $b $c"
    echo "Count of numbers: $count" 
    
}

output_three_parameters

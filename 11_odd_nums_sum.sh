odd_nums_sum () {
    local sum=0
    for num in {1..10}; do
        if (( num % 2 != 0 )); then
        ((sum += num))
        fi
    done
    
    echo "$sum"
}

odd_nums_sum
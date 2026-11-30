nums_sum() {
    local sum=0
    for i in {1..10}; do
        ((sum += i))
    done
    echo "$sum"
}

nums_sum
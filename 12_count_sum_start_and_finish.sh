count_sum_start_and_finish() {
    local start=$1
    local finish=$2
    local sum=0

    for (( i = start; i <= finish; i++ )); do
        sum=$(( sum + i ))
    done

    echo $sum
}

count_sum_start_and_finish 54 198
#!/usr/bin/env bash

get_name() {
    read -r -p "Enter your name: " name
    echo "Hello, $name!"

    read -r -t 10 -p "Enter your city and country: " city country
    city=${city%,}   # drop a comma typed after the city, e.g. "Paris, France"
    echo "You are from $city, $country"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    get_name
fi

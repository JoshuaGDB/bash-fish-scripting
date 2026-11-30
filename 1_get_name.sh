#!/usr/bin/env bash

get_name() {
    read -r -p "Enter your name: " name
    echo "Hello, $name!"

    read -r -t 10 -p "Enter your city and country: " city country
    echo "You are from $city, $country"
}

# Run only when executed directly, so tests can source this file
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    get_name
fi

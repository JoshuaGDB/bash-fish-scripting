get_name() {
    read -p "Enter your name: " name
    echo "Hello, $name!" 

    read -t 10 -p "Enter your city and country: " city country
    echo "You are from $city, $country" 
}

get_name

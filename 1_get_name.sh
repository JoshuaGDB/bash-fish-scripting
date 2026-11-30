get_name() {
    read -p "Введите в это поле ваше имя: " name
    echo "Привет, $name!" 

    read -t 10 -p "Введите название вашего города и страны: " city country
    echo "Вы из $city, $country" 
}

get_name
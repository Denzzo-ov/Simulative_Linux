# df, wget, curl


## 1. Этот скрипт прекрасно дополняет другой скрипт, который спас не одну жизнь серверов Андрона
while true; do
    usage=$(df | grep /dev/nvme0n1p2 | tr -s ' ' | cut -d ' ' -f 5 | head -c -2)
    if (( $usage > 90 )); then
        echo "Alarm!"
    fi
    sleep 300
done


## 2. What's time is it? It's time to think about the Roman Empire
target=$( \
    wget -q --output-document - https://true-time.com/moscow/ \
        | grep 'class="hour-minutes-string"' \
        | grep '00' \
)

if [[ $target != '' ]]; then
    echo "Alarm!"
fi

## 2. What's time is it? It's time to think about the Roman Empire
## Запуск скрипта
./spamer -d 1 -i 5 ./wgetalarm


## 3. К API готов
curl --request GET \
    --url 'https://jsonplaceholder.typicode.com/posts/99' 

for ((i = 1; i < 4; i++)); do
    echo; echo
    curl --request POST \
        --url 'https://jsonplaceholder.typicode.com/posts' \
        --header 'Content-Type: application/json; charset=UTF-8' \
        --data "{\"title\": \"post $i\", \"body\": \"content\", \"userId\": 1}"
done

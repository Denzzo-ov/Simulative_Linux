# Поток управления


## 1. Консервация банки
conservation_path="/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode"
conservation_mode=$(cat $conservation_path)
if [[ $conservation_mode == 0 ]]; then
    echo "1" > $conservation_path
    echo "battery conservation mode ENABLED"
else
    echo "0" > $conservation_path
    echo "battery conservation mode DISABLED"
fi


## 2. Гугл хром v0.0.0.0.0.1
files=$(find . -type f | grep -vE '(\.venv|\.git|__pycache__|\.csv$)')

for file in $files; do
    count=$(grep -ow "$@" $file 2> /dev/null | wc -l)
    if [[ $count != 0 ]]; then
        result="$result\n$count $file"
    fi
done

echo -e "$result" | tail -n +2 | sort -rnk 1


## 3. Таблицы как они есть
filename="$@"
start_lines=$(grep -in 'create table' "$filename" | cut -d ":" -f 1)

for start_line in $start_lines; do
    for ((i = $start_line; ; i++)); do
        line_content=$(sed -n "${i}p" $filename)
        if [[ $(echo "$line_content" | grep ');') != "" ]]; then
            table_definition=$(sed -n "${start_line},${i}p" $filename)
            result="$result\n\n$table_definition"
            break
        fi
    done
done

echo -e "$result" | tail -n +3


## 4. Этот скрипт спас не одну жизнь серверов Андрона
container_names=$(docker ps -a | rev | cut -d ' ' -f 1 | rev | tail -n +2)

for container_name in $container_names; do
    result="$result\n\n[$container_name]"
    container_mounts=$(docker inspect -f '{{ json .Mounts }}' $container_name | jq)

    for ((i = 1; ; i++)); do
        line_content=$(echo -e "$container_mounts" | sed -n "${i}p")

        if [[ $(echo "$line_content" | grep '\]') != "" ]]; then
            break
        fi

        if [[ $(echo "$line_content" | grep '"Type": "volume"') != "" ]]; then
            for ((j = $i + 1; ; j++)); do
                line_content=$(echo -e "$container_mounts" | sed -n "${j}p")
                if [[ $(echo "$line_content" | grep '"Name": ') != "" ]]; then
                    volume_name=$(echo "$line_content" | cut -d '"' -f 4)
                elif [[ $(echo "$line_content" | grep '"Source": ') != "" ]]; then
                    volume_size=$(echo "$line_content" | cut -d '"' -f 4 | xargs sudo du -hd0 | cut -f 1)
                    break
                fi
            done
            result="$result\n$volume_name $volume_size"
        fi
    done
done

echo -e "$result" | tail -n +3

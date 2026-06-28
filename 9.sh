# RE, grep, sed, find


## 1. Решатель кроссвордов
grep "^$@$" /usr/share/dict/words


## 2. Электронные почты
grep -E '[a-zA-Z0-9]{6,}@[a-z]{3,12}\.[a-z]{3,6}' emails.txt


## 3. Номера ТС РФ
grep -oE '[А-Я]{1}[0-9]{3}[А-Я]{2}\|[0-9]{1,3}' plates.txt


## 4. Русификация интернетов
read -d '' input_data
echo "$input_data" \
    | grep -E '^https?://[a-z]+(\.[a-z]+)?\.[a-z]+(/.*)?$' \
    | sed -E 's/\/\/([a-z]+)(\.[a-z]+)?\.[a-z]+/\/\/\1\2.ru/'


## 5. Исправление очепятки
sed -iE 's/fiboncaci\(/fibonacci\(/g' fib*.py
sed -iE 's/import fiboncaci/import fibonacci/g' fib*.py


## 6. Логирование конвейера
eval "$(echo "$@" | sed -E 's/\|/| tee -a teepipes.log |/g')"


## 7. Занятые порты
find . -type f \
    | grep -vE '(\.venv|\.git|__pycache__|\.csv$)' \
    | sed -E 's/(.*)/"\1"/' \
    | xargs grep -E '(^PORT ?= ?[0-9]+|[A-Z]+_PORT ?= ?[0-9]+)'


## 8. Последние изменения
find . -type f -name '*.py' -mtime -30 \
    | xargs ls -lt \
    | sed -E 's/ +/ /g' \
    | cut -d ' ' -f '6-9'


## 9. Вынос здоровяков
mkdir -p archive
mv $(find . -size +4M \( -name '*\.bak*' -and -regex '^old_.*' \)) archive

#!/bin/bash
set -e

SCRIPT_PATH="$(realpath "$0")"
SCRIPT_NAME="$(basename "$SCRIPT_PATH")"
LOG_FILE="$PWD/linux_practice.log"

echo "Путь к текущему скрипту: $SCRIPT_PATH"
echo "Имя текущего скрипта: $SCRIPT_NAME"
echo "Путь к файлу логов: $LOG_FILE"

show_info() {
    echo "Функция show_info вызвана"
    echo "Текущая дата: $(date)"
    echo "Текущий пользователь: $(whoami)"
    echo "Домашняя директория: $HOME"
}

# диагностика
echo "Полная информация об ОС:"
cat /etc/os-release

echo "Строки, где встречается UBUNTU без учета регистра:"
grep -i "ubuntu" /etc/os-release || true

if [ "$1" = "--info" ]; then
    show_info
else
    echo "Запустите скрипт с аргументом --info"
fi

if [ "$EUID" -eq 0 ]; then
    echo "Скрипт запущен от root. Обновляем систему..."
    apt update && apt upgrade -y
else
    echo "Скрипт запущен НЕ от root. Обновление системы пропущено."
fi

shopt -s expand_aliases
alias qq='echo Временный alias работает'
qq

if [ -f "$LOG_FILE" ]; then
    rm "$LOG_FILE"
fi

touch "$LOG_FILE"

echo "Список файлов в текущей директории:" >> "$LOG_FILE"
ls -la >> "$LOG_FILE"

LINES_COUNT="$(wc -l < "$LOG_FILE")"
echo "Количество строк в файле лога: $LINES_COUNT"

echo "Переменная с путем к файлу лога: $LOG_FILE"
echo "Системная переменная HOME: $HOME"

echo "Текущие права на файл лога:"
ls -l "$LOG_FILE"

chmod 777 "$LOG_FILE"

echo "Права после chmod 777:"
ls -l "$LOG_FILE"

echo "ТОП-3 процессов по памяти:" >> "$LOG_FILE"
ps aux --sort=-%mem | head -n 4 >> "$LOG_FILE"

echo "Ответ от API со случайной шуткой:" >> "$LOG_FILE"
curl -s https://official-joke-api.appspot.com/random_joke >> "$LOG_FILE"

echo ""
echo "Скрипт успешно выполнен."

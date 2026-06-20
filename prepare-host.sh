# Автоматическая установка пакетов

# Обновление списка пакетов (обязательно перед установкой)
sudo apt update

# Навигация
sudo apt install -y fzf tmux

# Вывод информации
sudo apt install -y tree htop

# Редактирование кода
sudo apt install -y vim nano

# Инструменты сборки
sudo apt install -y build-essential make

# Запросы
sudo apt install -y git wget curl

# Языки программирования и работа с библиотеками
# Для Python: интерпретатор, pip и инструмент для виртуальных окружений
sudo apt install -y python3 python3-pip python3-venv
# Для Node.js: среда и менеджер пакетов
sudo apt install -y nodejs npm

# Базы данных
sudo apt install -y postgresql postgresql-contrib

# Прокси (веб-сервер, который часто используют как reverse proxy)
sudo apt install -y nginx

#!/bin/bash
echo "=== Проверка версий установленных пакетов ==="
echo "Навигация:"
fzf --version 2>/dev/null || echo "fzf: не установлен"
tmux -V 2>/dev/null || echo "tmux: не установлен"

echo -e "\nВывод информации:"
tree --version 2>/dev/null | head -n1 || echo "tree: не установлен"
htop --version 2>/dev/null | head -n1 || echo "htop: не установлен"

echo -e "\nРедактирование кода:"
vim --version 2>/dev/null | head -n1 || echo "vim: не установлен"
nano --version 2>/dev/null | head -n1 || echo "nano: не установлен"

echo -e "\nИнструменты сборки:"
gcc --version 2>/dev/null | head -n1 || echo "gcc (build-essential): не установлен"
make --version 2>/dev/null | head -n1 || echo "make: не установлен"

echo -e "\nЗапросы:"
git --version 2>/dev/null || echo "git: не установлен"
wget --version 2>/dev/null | head -n1 || echo "wget: не установлен"
curl --version 2>/dev/null | head -n1 || echo "curl: не установлен"

echo -e "\nЯзыки программирования:"
python3 --version 2>/dev/null || echo "python3: не установлен"
pip3 --version 2>/dev/null || echo "pip3: не установлен"
virtualenv --version 2>/dev/null || echo "virtualenv: не установлен (или нет --version)"
node --version 2>/dev/null || echo "node: не установлен"
npm --version 2>/dev/null || echo "npm: не установлен"

echo -e "\nБазы данных:"
psql --version 2>/dev/null || echo "psql (PostgreSQL client): не установлен"
sudo -u postgres psql -t -c "SELECT version()" 2>/dev/null || echo "PostgreSQL server: не запущен или нет доступа"

echo -e "\nПрокси:"
nginx -v 2>/dev/null || echo "nginx: не установлен"

# 2. Быстрое обновление
alias autoupgrade='sudo apt update && sudo apt upgrade'

## 3.Полнейшее удаление 
alias fullremove='sudo apt remove -y "$@" && sudo apt purge -y "$@" && sudo apt autoremove -y && sudo apt clean'

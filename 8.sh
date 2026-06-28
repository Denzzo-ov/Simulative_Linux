# Переменные, подстановки, экранирование


## 1. Env keys
printenv | cut -d '=' -f 1 | xargs echo


## 2. Env файл для тестов

### 2.1 Env файл
export RUNNER=python
export USER=student1

### 2.2 Для тестов
source .env
bash runtests.sh tests1


## 3. Конфликтные имена
envfile="$@"
basepath=$PATH
bash vars > oldvars.txt

unset $(bash vars)
PATH=$basepath
source .env
bash vars > newvars.txt

cat oldvars.txt newvars.txt \
    | python intersection.py \
    | tr ' ' '\n' \
    | grep -Ev 'SHLVL|PWD|_'


## 4. Сомнительные имена
diff <(ls -1 --quoting-style=shell-escape) <(ls -1b) | grep '^> '


## 5. Средняя температура по датацентру
sizes=$(ls -p \
    | grep -v / \
    | xargs wc -c \
    | head -n -1 \
    | rev \
    | cut -d ' ' -f 2 \
    | rev)
sum=$(( $(echo $sizes | tr '\n' '+') + 0 ))
count=$(echo $sizes | wc -l)
echo "Average size: $(( $sum / $count )) bytes"

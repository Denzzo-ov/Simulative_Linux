# Права доступа


## 1.1 Мое
sudo chown $USER:root "$@"
sudo chmod 700 "$@"


## 1.2 Наше
sudo chown root:$USER "$@"
sudo chmod 070 "$@"


## 2. Чмод больше не нужен
extension=$(basename "$1" | rev | cut -d '.' -f 1 | rev)

case $extension in
    py)
        executable=python;;
    js)
        executable=node;;
    sh|bash)
        executable=bash;;
    *)
        echo 'This file can not be executed'
        exit
esac

touch "$1"
chmod u+x "$1"
if [[ ! $(cat "$1" | head -n 1) =~ $executable$ ]]; then
    echo -e "#!/usr/bin/env $executable\n\n$(cat "$1")" > "$1"
fi


## 3. ls реалиста
if [[ $1 == "" || ! $1 =~ [rwex] ]]; then
    echo "Mod (read/write/execute) argument is not specified"
    exit
fi

mod=$(echo ${1::1} | sed 's/e/x/')
my_groups=$(id -Gn)
files=$(find . -type f)

for file in $files; do
    attrs=$(ls -l $file | tr -s ' ')
    perm=$(echo "$attrs" | cut -d ' ' -f 1)
    user=$(echo "$attrs" | cut -d ' ' -f 3)
    group=$(echo "$attrs" | cut -d ' ' -f 4)
    if [[ 
        ($user == $USER && ${perm:1:3} =~ $mod) \
        || (" $my_groups " =~ $group  && ${perm:4:3} =~ $mod)  \
        || (${perm:7:3} =~ $mod)
    ]]; then
        echo "$attrs"
    fi
done


## 4. А теперь возьмем все наши 60 написанных кровью и потом скриптов и начнем их использовать
files=$(find . -type f)

while [[ $1 ]]; do
    case $1 in
        -e|--export)
            shift
            path_folder="$1";;
    esac
    shift
done

for file in $files; do
    extension="$(basename "$file" | rev | cut -d '.' -f 1 | rev)"
    if [[ $extension =~ (sh|bash) ]]; then
        chmod u+x "$file"
        if [[ ! $(cat "$file" | head -n 1) =~ bash$ ]]; then
            sed -i "1 i\#!/usr/bin/env bash\\n" "$file"
        fi
        if [[ $path_folder != "" ]]; then
            file_basename="$(basename "$file")"
            mv "$file" "$path_folder/${file_basename%.*}"
        fi
    fi
done


## 5. У самурая есть только $PATH
function cd {
    builtin cd "$@"
    BASEPATH=${BASEPATH:-$PATH}
    PATH="$BASEPATH:$PWD"
}

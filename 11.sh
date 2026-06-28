# Функции, аргументы, массивы


## 1. mv + mv = swap
destination1=$(dirname "$2")/"$(basename "$1")"
destination2=$(dirname "$1")/"$(basename "$2")"
mv -T "$1" "$destination1".moved
mv -T "$2" "$destination2".moved
mv -T "$destination1".moved "$destination1"
mv -T "$destination2".moved "$destination2"


## 2. RGB cat
RED="\033[0;31m"
GREEN="\033[0;32m"
BLUE="\033[0;34m"
NO_COLOR="\033[0m"

function paint {
    read -d '' content
    color_code="$1"
    shift
    keywords="$@"

    for keyword in $keywords; do
        content="$(echo -e "$content" \
            | sed -E "s/${keyword}/\\${color_code}${keyword}\\${NO_COLOR}/g")"
    done

    echo -e "$content"
}

function main {
    while [[ $1 ]]; do
        case $1 in
            -r|--red)
                shift
                red_keywords+=("$1");;
            -g|--green)
                shift
                green_keywords+=("$1");;
            -b|--blue)
                shift
                blue_keywords+=("$1");;
            *)
                files+=("$1");;
        esac
        shift
    done

    cat ${files[@]} \
        | paint "$RED" ${red_keywords[@]} \
        | paint "$GREEN" ${green_keywords[@]} \
        | paint "$BLUE" ${blue_keywords[@]} \
        | xargs -0 echo -e \
        | head -n -1
}

main "$@"


## 2.2 RGB cat Ultimate
RED="\033[0;31m"
GREEN="\033[0;32m"
BLUE="\033[0;34m"
NO_COLOR="\033[0m"

function paint {
    read -d '' content
    color_code="$1"
    shift
    keywords="$@"

    for keyword in $keywords; do
        content="$(echo -e "$content" \
            | sed -E "s/${keyword}/\\${color_code}${keyword}\\${NO_COLOR}/g")"
    done

    echo -e "$content"
}

function main {
    while [[ $1 ]]; do
        case $1 in
            -r|--red)
                shift
                red_keywords+=("$1");;
            -g|--green)
                shift
                green_keywords+=("$1");;
            -b|--blue)
                shift
                blue_keywords+=("$1");;
            -c|--custom)
                shift
                custom_keywords+=("$1");;
            *)
                files+=("$1");;
        esac
        shift
    done

    cat ${files[@]} \
        | paint "$RED" ${red_keywords[@]} \
        | paint "$GREEN" ${green_keywords[@]} \
        | paint "$BLUE" ${blue_keywords[@]} \
        | custom_format ${custom_keywords[@]} \
        | xargs -0 echo -e \
        | head -n -1
}

main "$@"

## 2.2 RGB cat Ultimate
## Файл с функцией для экспорта
function custom_format {
    BOLD=$(tput bold)
    NORMAL=$(tput sgr0)

    read -d '' content
    keywords="$@"

    for keyword in $keywords; do
        content="$(echo -e "$content" \
            | sed -E "s/${keyword}/\\${BOLD}${keyword^^}\\${NORMAL}/g")"
    done

    echo -e "$content"
}

export -f custom_format


## 3. Зачем Backup, если нет Restore?
source $(dirname $0)/backup-dirs

DEFAULT_BACKUP_FOLDER=~/projects/draft/chap11/backup-folder
help_message=$(cat << END
Usage: bash restore.sh [OPTIONS]
Restores files that are specified in \`backup-dirs\`.

Options:
    -h, --help                              show help message
    -z, --targz                             uncompress backup files from \`tar\` and \`gz\`
    -i, --input [SOURCE]                    specify backup SOURCE folder for restoration
    -g, --git-pull                          pull changes from git repository before restoration
    -e, --extra [EXTRA_ROOT]                also restore extra files to EXTRA_ROOT
END
)

source_pwd=$PWD
need_unarchive=false
need_git_pull=false
backup_folder=$DEFAULT_BACKUP_FOLDER


function do_restore {
    for file in ${conffiles[@]}; do
        rm -rf ~/.config/$file
        mkdir -p ~/.config/$(dirname $file)
        cp -Tr $backup_folder/$file ~/.config/$file 
    done

    for (( i=0; i < ${#homefiles[@]}; i++ )); do
        file=${homefiles[$i]}
        rm -rf ~/$file
        mkdir -p ~/$(dirname $file)
        cp -Tr $backup_folder/$file ~/$file 
    done
}

function git_pull {
    if $need_git_pull; then
        cd $backup_folder
        git pull
        cd $source_pwd;
    fi
}

function uncompress {
    if $need_unarchive; then
        cd $backup_folder
        archive_name=$(get_archive_name)
        if [[ $archive_name == "" ]]; then
            echo "Arhive does not exist"
            exit
        fi
        tar -xzf $archive_name
        rm -rf $archive_name
        cd $source_pwd;
    fi
}

function get_archive_name {
    archive_names=("$(basename $backup_folder).tgz" "$(basename $backup_folder).tar.gz")
    for arhive_name in ${archive_names[@]}; do
        if [[ -e $arhive_name ]]; then
            echo $arhive_name
        fi
    done
}

function show_help {
    echo "$help_message"
}

function read_extra_files {
    arg=_
    while [[ $arg ]]; do
        read arg
        extra_files+=($arg)
    done
    
    echo ${extra_files[@]}
}

function extra_restore {
    extra_root=$1
    shift
    for file in $@; do
        rm -rf $extra_root/$file
        mkdir -p $extra_root/$(dirname $file)
        cp -Tr $backup_folder/$file $extra_root/$file 
    done
}

function main {
    while [[ $1 ]]; do
        case $1 in
            -z|--targz)
                need_unarchive=true;;
            -i|--input)
                shift
                backup_folder=$1;;
            -g|--git-pull)
                need_git_pull=true;;
            -h|--help)
                show_help
                exit;;
            -e|--extra)
                shift
                extra_root=$1
                extra_files=$(read_extra_files);;
        esac
        shift
    done

    uncompress
    git_pull
    do_restore
    extra_restore $extra_root $extra_files
}

main "$@"


## 4.1 Git is bloated
LITDIR=".lit"
BOLD=$(tput bold)
NORMAL=$(tput sgr0)


function exhibit {
    if [[ ! -e $LITDIR ]]; then
        echo "There is nothing to exhibit here"
        exit
    fi

    ls -Alt $LITDIR \
        | cut -d ' ' -f '6-9' \
        | sed -E "s/(:[0-9]{2}) (.*)\.tgz$/\1 | ${BOLD}\2${NORMAL}/" \
        | tail -n +2
}

function feed {
    name="$1"
    mkdir -p $LITDIR

    ls -A | grep -vE "\\${LITDIR}" | xargs tar -czf $LITDIR/"${name}.tgz"
    echo "$name was fed"
}

function need {
    name="$1"
    if [[ ! -e $LITDIR/"${name}.tgz" ]]; then
        echo "There is nothing to need here"
        exit
    fi

    tar -xzf $LITDIR/"${name}.tgz"
    echo "$name is here"
}

function check_argnum {
    if (( $1 < $2 )); then
        echo "Not enough arguments specified. Got $1, $2 needed."
        exit
    fi
}

function main {
    check_argnum $# 1
    if [[ "$1" =~ ^e && exhibit =~ "$1" ]]; then
        exhibit
    elif [[ "$1" =~ ^f && feed =~ "$1" ]]; then
        check_argnum $# 2
        feed "$2"
    elif [[ "$1" =~ ^n && need =~ "$1" ]]; then
        check_argnum $# 2
        need "$2"
    fi
}

main "$@"


## 4.2 Lit now is also bloated?
LITDIR=".lit"
LITIGNORE=".litignore"
BOLD=$(tput bold)
NORMAL=$(tput sgr0)


function exhibit {
    if [[ ! -e $LITDIR ]]; then
        echo "There is nothing to exhibit here"
        exit
    fi

    ls -Alt $LITDIR \
        | cut -d ' ' -f '6-9' \
        | sed -E "s/(:[0-9]{2}) (.*)\.tgz$/\1 | ${BOLD}\2${NORMAL}/" \
        | tail -n +2
}

function feed {
    name="$1"
    mkdir -p $LITDIR

    if [[ ! -e $LITIGNORE ]]; then
        ls -A | grep -vE "(\\${LITDIR})" | xargs tar -czf $LITDIR/"${name}.tgz"
    else
        find . -type f \
            | grep -vE "(\\${LITDIR}|$( \
                cat $LITIGNORE \
                    | tr '\n' '|' \
                    | sed -E 's/\|+/|/g' \
                    | sed -E 's/\|$//' \
                    | sed -E 's/^\|//' \
            ))" \
            | xargs tar -czf $LITDIR/"${name}.tgz"
    fi

    echo "$name was fed"
}

function need {
    name="$1"
    if [[ ! -e $LITDIR/"${name}.tgz" ]]; then
        echo "There is nothing to need here"
        exit
    fi

    tar -xzf $LITDIR/"${name}.tgz"

    echo "$name is here"
}

function check_argnum {
    if (( $1 < $2 )); then
        echo "Not enough arguments specified. Got $1, $2 needed."
        exit
    fi
}

function main {
    check_argnum $# 1
    if [[ "$1" =~ ^e && exhibit =~ "$1" ]]; then
        exhibit
    elif [[ "$1" =~ ^f && feed =~ "$1" ]]; then
        check_argnum $# 2
        feed "$2"
    elif [[ "$1" =~ ^n && need =~ "$1" ]]; then
        check_argnum $# 2
        need "$2"
    fi
}

main "$@"

### Пример .litignore
t.*x
\.vimrc
.*\.lua


## 5. Каждый линуксойд должен перейти в HOME и вызвать tree (запустив дочерний процесс)
function build_subtree {
    local prefix="$1"
    local path="$2"

    echo "${prefix}$(basename "$path")"
    prefix="$(echo "$prefix" | sed 's/├── /│   /g' | sed 's/└── /    /g')"

    if [[ -d "$path" ]]; then
        local files=($(ls $path))
        for file in ${files[@]::${#files[@]}-1}; do
            build_subtree "${prefix}├── " "$path/$file"
        done
        build_subtree "${prefix}└── " "$path/${files[-1]}"
    fi
}

build_subtree "" "."

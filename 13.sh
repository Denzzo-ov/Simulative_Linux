# Процессы


## 1. Велосипед теперь и для процессов
ps -e | tr -s ' ' | cut -d ' ' -f 2,5 | grep "$@"


## 2. Убийца while true
seconds=$1
shift

"$@" &
sleep $seconds

kill %1
echo "Execution finished"


## 3. В день 2 раза вот это делай и 403 не будет
while [[ $1 ]]; do
    case $1 in
        -i|--instances)
            shift
            instances=$1;;
        -d|--delay)
            shift
            delay=$1;;
        *)
            break;;
    esac
    shift
done


for ((i = 0; i < $instances; i++)); do
    "$@" &
    sleep $delay
done

wait


## 4. Действительно временный файл
touch "$1"
$(sleep $2; rm -f "$1") &


## 5. Убийца майнеров
if [[ " $@ " =~ ( --cpu ) ]]; then
    sort_col=2
elif [[ " $@ " =~ ( --mem ) ]]; then
    sort_col=3
else
    echo "Plesase specify sorting argument: --cpu or --mem"
    exit
fi

entry=$(top -b -n 1 | tr -s ' ' | tail -n +8 | cut -d ' ' -f 2,10,11,13 | sort -rnk $sort_col | head -n 1 | cut -d ' ' -f 1,4)

echo "$entry"
kill $(echo "$entry" | cut -d ' ' -f 1)

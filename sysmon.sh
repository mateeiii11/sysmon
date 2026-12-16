#!/bin/bash -e
get_usr()
{

    source /etc/os-release

    user=$USER
    host=$(uname -n)

    echo -n -e "\e[${ANSI_COLOR}m$user\e[0m"
    echo -n @
    echo -e "\e[${ANSI_COLOR}m$host\e[0m"

    for (( i=1; i<=${#user}+${#host}+1; i++ )); do
        printf -
    done

    printf "\n"
}

get_ram()
{

    total=$(grep "MemTotal" /proc/meminfo | awk '{print $2}')
    available=$(grep "MemAvailable" /proc/meminfo | awk '{print $2}')
    

    used=$((total-available))
    percentage=$(( used * 100 / total ))

    echo -n -e "\e[1mRAM\e[0m: "
    printf "%s.%s GiB / %s.%s GiB " "$(( used / 1048576 ))" "$(( (used/1048576) % 10 ))" "$(( total / 1048576 ))" "$(( (total / 1048576) % 10 ))"
    #printf "%s" "$(((total/100000) % 10))"
    echo -e "(\e[1m"$percentage"%\e[0m)"

    

    for (( i=1; i<=$percentage; i++ )); do
        cnt=$i
        printf "\e[31m:\e[0m" 
        if ((cnt % 50  == 0)); then
            printf "\n"
        fi
    done

    for (( i=$((percentage+1)); i<=$((100)); i++ )); do
        cnt=$i
        printf "\e[32m:\e[0m" 
        if ((cnt % 50  == 0)); then
            printf "\n"
        fi
    done

    for (( i=1; i<=$((50)); i++ )); do
        printf -
    done

    printf "\n"

}

get_temp()
{
    s=$(cat /sys/class/thermal/thermal_zone*/temp)
    echo -e "\e[1mTemp\e[0m: "$(($s / 1000))°C
}

get_cpu_usage()
{
    s=$(head -1 /proc/stat)
    n=8
    total=0
    idle=0
    read -ra val <<< "$s"
    for(( i=1; i<=$n; ++i )); do
        total=$(( $total + ${val[i]} ))
        if (( i == 4 || i == 5)); then
           idle=$(( $idle + ${val[i]} ))
        fi
    done

    sleep 1 
    
    s_next=$(head -1 /proc/stat)
    total_next=0
    idle_next=0
    read -ra val_next <<< "$s_next"
    for(( i=1; i<=$n; ++i )); do
        total_next=$(( $total_next + ${val_next[i]} ))
        if (( i == 4 || i == 5)); then
           idle_next=$(( $idle_next + ${val_next[i]} ))
        fi
    done

    delta_total=$(( $total_next - $total ))
    delta_idle=$(( $idle_next - $idle ))
    
    res=$((100 * ($delta_total - $delta_idle) / $delta_total))
    echo -n -e "\e[1mCPU Usage\e[0m: "
    if (( res == 0 )); then
       echo "1%" 
    else
        echo "$res%"
    fi
}

get_usr
get_ram
get_cpu_usage
get_temp


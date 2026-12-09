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

    echo -n -e "\e[1mRAM\e[0m:"
    printf " %s%s \n" "$percentage" "%"

    for (( i=1; i<=$percentage; i++ )); do
        cnt=$i
        printf : 
        if ((cnt % 10 == 0)); then
            printf "\n"
        fi
    done

    printf "\n"
}

get_usr
get_ram



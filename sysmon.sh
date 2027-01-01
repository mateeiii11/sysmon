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
    printf "%s.%s GiB / %s.%s GiB " "$(( used/ 1048576 ))" "$(( (used * 10 / 1048576) % 10 ))" "$(( total / 1048576 ))" "$(( (total * 10/ 1048576) % 10 ))"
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

get_temp_cpu()
{
    for dir in /sys/class/hwmon/hwmon*; do
        s=$(cat $dir/name)
        if [[ "$s" == "k10temp" || "$s" == "coretemp" ]]; then
            temp=$(cat $dir/temp1_input)
            echo -e "\e[1mCPU Temp\e[0m: "$(($temp / 1000))°C
        fi
    done
}

get_temp_gpu()
{
    for dir in /sys/class/hwmon/hwmon*; do
        s=$(cat $dir/name)
        if [[ "$s" == "amdgpu" ]]; then
            temp=$(cat $dir/temp1_input)
            echo -e "\e[1mGPU Temp\e[0m: "$(($temp / 1000))°C
        fi
    done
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
    echo "$res%"
}

get_uptime()
{
    read -r up _ < /proc/uptime     
    up=${up%.*}                   

    zile=$(( up / 86400))
    ore=$(( up % 86400 / 3600  ))
    min=$(( up % 86400 / 60  ))

    echo -e "\e[1mUptime\e[0m: ${zile}d ${ore}h ${min}m"
}

get_disk()
{
    pct=$(df --output=pcent / | tail -1 | tr -dc '0-9')
    echo -e "\e[1mDisk\e[0m: ${pct}%"
}

get_usr
get_ram
get_cpu_usage
get_temp_cpu
get_temp_gpu
get_uptime
get_disk

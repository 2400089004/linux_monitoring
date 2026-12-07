#!/bin/bash

output_file="Output.txt"
LOG_FILE="Linux_logs.log"

log() {
    local level="$1"
    local message="$2"

    echo "$(date '+%Y-%m-%d %H:%M:%S') [$level] $message" >> "$LOG_FILE"
}

log "INFO" "========== MONITORING STARTED =========="

df_output=$(df -h)


# ---------------------------------------------Disk-------------------------------------------------------
log "INFO" "Start reading Disk Storage"
total_disk_space=$(echo "$df_output" | awk '
NR > 1 {
    arr[NR] = $2
}

END {
    for (i = 2; i <= NR; i++) {

        value = arr[i]

        unit = substr(value, length(value), 1)
        number = substr(value, 1, length(value)-1)

        if (unit == "G") {
            total += number * 1024
        }
        else if (unit == "M") {
            total += number
        }
        else if (unit == "K") {
            total += number / 1024
        }
    }

    printf "%.0f \n", total
}'
)


b=$total_disk_space
log "INFO" "Total disk Space is $b"

# ---------------------------------------------Consume------------------------------------------------------
log "INFO" "Start reading Disk_consume"

total_consumed_space=$(echo "$df_output" | awk '
NR > 1 {
    arr[NR] = $3
}

END {
    for (i = 2; i <= NR; i++) {

        value = arr[i]

        unit = substr(value, length(value), 1)
        number = substr(value, 1, length(value)-1)

        if (unit == "G") {
            total += number * 1024
        }
        else if (unit == "M") {
            total += number
        }
        else if (unit == "K") {
            total += number / 1024
        }
    }

    printf "%.0f \n", total
}'
)


a=$total_consumed_space

log "INFO" "Total Consumed Space is $a"

c=$((b - a))

available=$((c / 1024))
Consumed=$((a / 1024))
Space=$((b / 1024))



echo -e "About Disk Space on GB\n" >> "$output_file"

echo "Space = $Space" >> "$output_file"
echo "Consumed = $Consumed" >> "$output_file"
echo "Available = $available" >> "$output_file"




log "INFO" "Avaliable Disk Space: $Space"
# ---------------------------------------------Top Process-------------------------------------------------------

log "INFO" "------------top_3-------------"


top_3_used_space=$(df -h | awk 'NR>1 {print $3, $1, $6}' | sort -hr | head -n 3)
top_3_total_space=$(df -h | awk 'NR>1 {print $2, $1, $6}' | sort -hr | head -n 3)
top_3_available_space=$(df -h | awk 'NR>1 {print $4, $1, $6}' | sort -hr | head -n 3)



echo -e "Top 3 performaces\n" >> "$output_file" 


echo -e "Top 3 total disk space:\n" >> "$output_file"
echo -e "Space = [$top_3_total_space]\n" >> "$output_file"

echo -e "Top 3 used disk space:\n" >> "$output_file"
echo -e "Consumed = [$top_3_used_space]\n" >> "$output_file"

echo -e "Top 3 available disk space:\n" >> "$output_file"
echo -e "Available = [$top_3_available_space]\n" >> "$output_file"

log "INFO" "Completed process the top 3 of disk space/Used_space/Available_space"

# --------------------------------------------Process-------------------------------------------------------

log "INFO" "start the Process the task"



op=$(ps aux | awk 'NR > 1 {print $3, $4, $2}' | sort -nr | head -n 5)

declare -A process

op=$(ps -eo pcpu,pmem,pid,args --sort=-pcpu | head -n 6)

rank=1

while read -r cpu mem ps_id cmd; do

    process["rank_$rank,cpu"]="$cpu"
    process["rank_$rank,mem"]="$mem"
    process["rank_$rank,ps_id"]="$ps_id"
    process["rank_$rank,cmd"]="$cmd"

    ((rank++))

done < <(echo "$op" | tail -n +2)

echo -e "processors based on CPU\n" >>  "$output_file"
for ((i=1; i<=5; i++)); do

printf "Rank: %s\n" "$i" >> "$output_file"

printf "CPU: %s%%\n" "${process["rank_$i,cpu"]}" >> "$output_file"

printf "Memory: %s%%\n" "${process["rank_$i,mem"]}" >> "$output_file"

printf "PID: %s\n" "${process["rank_$i,pid"]}" >> "$output_file"

printf "Command: %s\n" "${process["rank_$i,cmd"]}" >> "$output_file"

printf  '%s\n' "-----------------------------\n" >> "$output_file"

done

# echo "Top 10 processes by CPU and memory usage:"
# echo "$op"


declare -A top_memory_processes

op=$(ps -eo pcpu,pmem,pid,args --sort=-pmem | head -n 6)

rank=1

while read -r cpu mem ps_id cmd; do

    top_memory_processes["rank_$rank,cpu"]="$cpu"
    top_memory_processes["rank_$rank,mem"]="$mem"
    top_memory_processes["rank_$rank,ps_id"]="$ps_id"
    top_memory_processes["rank_$rank,cmd"]="$cmd"

    ((rank++))

done < <(echo "$op" | tail -n +2)

# echo "========== TOP 5 MEMORY PROCESSES =========="

echo -e "processors based on Memory\n" >> "$output_file"

for ((i=1; i<=5; i++)); do

    printf "Rank: %s\n" "$i" >> "$output_file"
    printf "CPU: %s%%\n" "${top_memory_processes["rank_$i,cpu"]:-N/A}" >> "$output_file"
    printf "Memory: %s%%\n" "${top_memory_processes["rank_$i,mem"]:-N/A}" >> "$output_file"
    printf "PID: %s\n" "${top_memory_processes["rank_$i,ps_id"]:-N/A}" >> "$output_file"
    printf "Command: %s\n" "${top_memory_processes["rank_$i,cmd"]:-N/A}" >> "$output_file"

    printf '%s\n' "--------------------------------------------" >> "$output_file"

done



log "INFO" "========== MONITORING COMPLETED =========="

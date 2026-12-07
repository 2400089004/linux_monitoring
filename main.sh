#!/bin/bash

project_path="$1"

if [ -d "$project_path" ]; then

    echo "Project directory exists: $project_path"

    cd "$project_path" || exit 1

    echo "Running Linux monitoring..."
    bash linux.sh

    echo "Collecting system information..."

    top_op=$(top -b -n 1 | head -n 5)
    ls_cpu=$(lscpu)

    echo "Running Python CPU monitoring..."

    python3 cpu.py \
        --cpu-archi \
        --data \
        --top-output "$top_op" \
        --lscpu-output "$ls_cpu"

else
    echo "ERROR: Project directory does not exist: $project_path"
    exit 1
fi

echo "Monitoring completed: $(date)"
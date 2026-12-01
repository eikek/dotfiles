#!/usr/bin/env bash


filter="$1"
if [ -z "$filter" ]; then
    echo "Give a filter."
    exit 1
fi

declare -a folders=("/storage/self/primary/DCIM/Camera" "/storage/EEFD-FD5E/DCIM/Camera" "/storage/EEFD-FD5E/DCIM/Family" "/storage/EEFD-FD5E/DCIM/Personal")

for folder in "${folders[@]}"
do
    if adb shell stat "$folder" 2>/dev/null >/dev/null; then
        echo "Checking folder ${folder}..."
        for f in $(adb ls "$folder" | grep "$filter" | cut -d' ' -f4); do
            adb pull "$folder/$f"
        done
    fi
done

#!/usr/bin/env bash

# takes a list of video files and one audio file
# concatenates all videos and attachs the given audio

set -e

audio_file="$(readlink -fe "$1")"
shift

tmpfile="$(mktemp)"
trap 'rm -f "$tmpfile"' EXIT INT TERM

read -p "Title: " vtitle
read -p "Date: " vdate


count=0
length=0
for v in $@; do
    vf="$(readlink -ef "$v")"
    echo "file '$vf'" >> "$tmpfile"
    d=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$vf")
    length=$(awk -v s="$length" -v d="$d" 'BEGIN{print s + d}')
    # count=$((count+1))
    # if (( count == 1 )) then
    #    break
    # fi
done


# # no re-encode, but requires all videos to be same codec and format
# ffmpeg -f concat -safe 0 -i "$tmpfile" -an -i "$audio_file" \
#        -filter_complex "[1:a]aloop=loop=-1:size=2147483647,atrim[a];[0:v]setpts=PTS-STARTPTS[v]" \
#        -map "[v]" -map "[a]" -c:v copy -c:a aac -shortest output.mp4


ffmpeg -f concat -safe 0 -i "$tmpfile" \
       -i "$audio_file" \
       -filter_complex "\
[0:v]drawtext=text='$vtitle':fontcolor=white:fontsize=88:x=(w-text_w)/2:y=(h-text_h)/2:shadowcolor=black:shadowx=5:shadowy=5:enable='between(t,0,10)',\
drawtext=text='$vdate':fontcolor=white:fontsize=88:x=(w-text_w)/2:y=(h-text_h)/2+88:shadowcolor=black:shadowx=5:shadowy=5:enable='between(t,0,10)'[v]; \
[1:a]aloop=loop=-1:size=2G,atrim[a] \
" \
       -map "[v]" -map "[a]" -c:v libx264 -c:a aac -shortest -t "$length" output.mp4

#!/bin/bash
# Usage: endcard/add_endcard.sh IN.mp4 OUT.mp4   (1080x1920, 50 fps). Run it once per video.
set -e
here="$(cd "$(dirname "$0")" && pwd)"
d=$(ffprobe -v error -select_streams v -show_entries stream=duration -of csv=p=0 "$1" | tr -d ',')
ffmpeg -v error -y -i "$1" -i "$here/EndCard_1_Pop.mp4" -filter_complex "
[0:v]fps=50,scale=1080:1920,setsar=1,format=yuvj420p,setpts=PTS-STARTPTS[v0];[1:v]fps=50,setsar=1,format=yuvj420p,setpts=PTS-STARTPTS[v1];
[0:a]aresample=48000,aformat=channel_layouts=stereo,apad,atrim=0:$d,afade=t=out:st=$(awk "BEGIN{print $d-0.12}"):d=0.12,asetpts=PTS-STARTPTS[a0];
[1:a]aresample=48000,aformat=channel_layouts=stereo,volume=3dB,apad,atrim=0:2,asetpts=PTS-STARTPTS[a1];
[v0][a0][v1][a1]concat=n=2:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -preset medium -crf 17 -c:a aac -b:a 256k -movflags +faststart "$2"

#!/bin/sh
nums=`seq 0 $2`
wc -c `for i in $nums; do
    if [ -e "$1"/$i.moves ]; then
        echo "$1"/$i.moves
    fi
done`
#!/bin/sh
CSOKOBIE="/mnt/oldsys/home/mat/docs/dev/games/sokobie/build/sokobie/csokobie"
LSETFILE="$1".txt
LSET="$1"

for i in `seq 0 $2`; do
    if [ -e "$LSET"/$i.moves ]; then
        if $CSOKOBIE -v -I "$LSETFILE" -l $((i+1)) -M "$LSET/$i.moves" \
            | grep -q -e "Solved: yes"; then
            echo "Correct moves for $LSET $i"
        else
            echo "INCORRECT moves for $LSET $i !!!"
            exit 1
        fi
    fi
done
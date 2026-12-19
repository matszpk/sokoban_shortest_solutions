#!/bin/sh

SATGEN="/home/mat/docs/src/mysat/build/satgen/satgen"
PARALLEL_N=12

LSETFILE="$1"
LEVEL_S="$2"
LEVEL_E="$3"
LSET="${LSETFILE%.txt}"

LSET="${LSETFILE%.txt}"
mkdir "$LSET" 2> /dev/null
for LEVEL in `seq $LEVEL_S $LEVEL_E`; do
    if $SATGEN -M sokoban -P levelno=$LEVEL:moves=1 testxxx.cnf "$LSETFILE"; then
        if ! [ -e "$LSET/$LEVEL.moves" ] && ! [ -e "$LSET/$LEVEL.outmap" ]; then
            echo "Running sokoban for $LSET $LEVEL"
            ./sokoban.sh "$LSETFILE" $LEVEL > "$LSET/$LEVEL.sokout" &
            while [[ $(jobs -r -p | wc -l) -ge $PARALLEL_N ]]; do
                wait -n
            done
        fi
    else
        break
    fi
done

wait

rm -f testxxx.cnf
rm -f "$LSET"/*.sokout
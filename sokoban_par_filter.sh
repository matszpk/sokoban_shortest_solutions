#!/bin/sh
CSOKOBIE="/mnt/oldsys/home/mat/docs/dev/games/sokobie/build/sokobie/csokobie"
SATGEN="/home/mat/docs/src/mysat/build/satgen/satgen"
PARALLEL_N=16

CELLS_S="$1"
CELLS_E="$2"

for LSETFILE in *.txt; do
    LSET="${LSETFILE%.txt}"
    if [ "$LSET" == microban ] || [ "$LSET" == masmicroban ]; then
        continue
    fi
    mkdir "$LSET" 2> /dev/null
    echo "Levelset $LSET"
    for LEVEL in `seq 0 10000`; do
        if $SATGEN -M sokoban -P levelno=$LEVEL:moves=1 testyyy.cnf "$LSETFILE"; then
            CHARS=`$CSOKOBIE -I "$LSETFILE" -l $((LEVEL+1)) | grep -e "^[//#]"|wc -c`
            LINES=`$CSOKOBIE -I "$LSETFILE" -l $((LEVEL+1)) | grep -e "^[//#]"|wc -l`
            if ! [ -e "$LSET/$LEVEL.moves" ] && ! [ -e "$LSET/$LEVEL.outmap" ]; then
                CELLS=$((CHARS-LINES))
                echo "Level $LSET $LEVEL dimensions: $(((CHARS-LINES)/LINES)) $((LINES)): $CELLS"
                if [ $CELLS_S -le $CELLS ] && [ $CELLS -le $CELLS_E ]; then
                    echo "Running sokoban for $LSET $LEVEL"
                    ./sokoban.sh "$LSETFILE" $LEVEL > "$LSET/$LEVEL.sokout" &
                    while [[ $(jobs -r -p | wc -l) -ge $PARALLEL_N ]]; do
                        wait -n
                    done
                fi
            else
                echo "Ignoring $LSET $LEVEL"
            fi
        else
            break
        fi
    done
done

wait

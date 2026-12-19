#!/bin/sh

#SOLVER="/home/mat/docs/src/sat_solvers/picosat-965/picosat"
#SOLVER_OPTS="-v"
SOLVER="/home/mat/docs/src/sat_solvers/kissat-rel-4.0.4/build/kissat"
SOLVER_OPTS=""
SATMAP="/home/mat/docs/src/mysat/build/satmap/satmap"
SATGEN="/home/mat/docs/src/mysat/build/satgen/satgen"
PARALLEL_N=16
RESULTEXT="result"

LSETFILE="$1"
LSET="${LSETFILE%.txt}"
LEVEL="$2"
mkdir "$LSET" 2> /dev/null

MOVES=1

while true; do
    echo "Solving $LSET $LEVEL for $MOVES moves"
    $SATGEN -M sokoban -O "$LSET/$LEVEL.outmap" -P levelno=$LEVEL:moves=$MOVES \
        "$LSET/$LEVEL.cnf" "$LSETFILE"
    $SOLVER $SOLVER_OPTS "$LSET/$LEVEL.cnf" > "$LSET/$LEVEL.result"
    if grep -qe "s SATISFIABLE" "$LSET/$LEVEL.result"; then
        echo "Solved $LSET $LEVEL for $MOVES moves!"
        mv "$LSET/$LEVEL.outmap" "$LSET/${LEVEL}_final.outmap"
        mv "$LSET/$LEVEL.result" "$LSET/${LEVEL}_final.result"
        break
    fi
    MOVES=$((MOVES<<1))
done

# optimize
MOVES_S=$(((MOVES>>1) + 1))
MOVES_E=$((MOVES + 1))

FMOVES=$MOVES
while [ $MOVES_S -lt $((MOVES_E-1)) ]; do
    echo "Range $MOVES_S $MOVES_E"
    MOVES=$(((MOVES_S + MOVES_E)>>1))
    echo "Solving $LSET $LEVEL for $MOVES moves"
    $SATGEN -M sokoban -O "$LSET/$LEVEL.outmap" -P levelno=$LEVEL:moves=$MOVES \
        "$LSET/$LEVEL.cnf" "$LSETFILE"
    $SOLVER $SOLVER_OPTS "$LSET/$LEVEL.cnf" > "$LSET/$LEVEL.result"
    if grep -qe "s SATISFIABLE" "$LSET/$LEVEL.result"; then
        echo "Optimizing solved $LSET $LEVEL for $MOVES moves!"
        mv "$LSET/$LEVEL.outmap" "$LSET/${LEVEL}_final.outmap"
        mv "$LSET/$LEVEL.result" "$LSET/${LEVEL}_final.result"
        MOVES_E=$MOVES
        FMOVES=$MOVES
    else
        MOVES_S=$MOVES
    fi
done

if [ $MOVES_S -ne $MOVES ]; then
    MOVES=$MOVES_S
    echo "Solving $LSET $LEVEL for $MOVES moves"
    $SATGEN -M sokoban -O "$LSET/$LEVEL.outmap" -P levelno=$LEVEL:moves=$MOVES \
        "$LSET/$LEVEL.cnf" "$LSETFILE"
    $SOLVER $SOLVER_OPTS "$LSET/$LEVEL.cnf" > "$LSET/$LEVEL.result"
    if grep -qe "s SATISFIABLE" "$LSET/$LEVEL.result"; then
        echo "Optimizing solved $LSET $LEVEL for $MOVES moves!"
        mv "$LSET/$LEVEL.outmap" "$LSET/${LEVEL}_final.outmap"
        mv "$LSET/$LEVEL.result" "$LSET/${LEVEL}_final.result"
        FMOVES=$MOVES
    fi
fi

echo "Moves $FMOVES"

$SATMAP "$LSET/${LEVEL}_final.outmap" "$LSET/${LEVEL}_final.result" > "$LSET/$LEVEL.moves"

rm -f "$LSET/$LEVEL.cnf"
rm -f "$LSET/$LEVEL.outmap"
rm -f "$LSET/$LEVEL.result"
rm -f "$LSET/${LEVEL}_final.outmap"
rm -f "$LSET/${LEVEL}_final.result"

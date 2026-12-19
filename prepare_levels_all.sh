#!/bin/sh
DEST=`realpath -E "$2"`
cd "$1"
for i in *.txt; do
    if ! [ -e "$DEST/$i" ]; then
        echo "Convert $i to  $DEST/$i"
        cat "$i" | sed -e "s/\(^ *\w.*\)/;\1/" > "$DEST/$i"
    fi
done
cd "$OLDPWD"
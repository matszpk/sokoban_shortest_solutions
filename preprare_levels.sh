#!/bin/sh
cat $1 | sed -e "s/\(^ *\w.*\)/;\1/" > $2
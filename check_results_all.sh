#!/bin/sh
(for i in *.txt; do d=${i%%.txt}; echo $d; ./check_results.sh $d 5000; done) | grep "INCORRECT"

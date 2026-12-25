#!/bin/bash
# One program on the published chip (64 KiB memory) in Verilator, one thread: last cycle, fingerprints of the memory, both buses at
# every cycle in BUS. The chip is the one built by lr10-program/count_cycles.sh (OUT/obj/VMain).
# Usage: bash run_published.sh OUT WORDS.hex BUS.txt [MAX_CYCLES]
# Exit 0 only if it prints "Test passed"; a wrong result ends with "Test failed" and exit 1. Prints of the chip after an unexpected
# mmio write (report programs) are cut out.
set -uo pipefail
out=$1; words=$(readlink -f "$2"); bus=$(realpath "$3")
said=$(cd "$out" && ./obj/VMain +binary="$words" +max-cycles="${4:-2000000}" +bus="$bus" 2>&1); code=$?
echo "$said" | grep -E "Test (passed|failed)|N4A4|Finished|rror" | cut -c1-300 | head -8
[ $code = 0 ] && echo "$said" | grep -q "Test passed"

#!/bin/bash
# compila i lotti B=$1 in obj_$1
B=$1; mkdir -p obj_$B
ls *.cpp | xargs -P${2:-2} -I{} sh -c "[ -f obj_$B/\$(basename {} .cpp).o ] || g++ -O3 -march=native -std=c++17 -DBL=$B -I. -c {} -o obj_$B/\$(basename {} .cpp).o -Wno-psabi"
g++ -o lotti_b$B obj_$B/*.o

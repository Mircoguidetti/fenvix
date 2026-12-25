#!/bin/bash
# A compiled program as a shared library (native_gen.cpp). Usage: bash native.sh PROGRAM.fnxm OUT.so        (the pieces stay in OUT.so.d)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); D=$2.d; rm -rf "$D"; mkdir -p "$D"; export HERE
g++ -std=c++17 -O2 "$HERE/native_gen.cpp" -o "$D/native_gen"
"$D/native_gen" "$1" "$D"
cd "$D"; ls ./*.cpp | xargs -P "${JOBS:-4}" -I{} g++ -std=c++17 "${OPT:--O2}" -fno-strict-aliasing -march=native -fPIC -I"$HERE" -c {}
g++ -shared -o "$2.new" ./*.o; mv "$2.new" "$2"; ls -la "$2" | awk '{print $5 " bytes"}'

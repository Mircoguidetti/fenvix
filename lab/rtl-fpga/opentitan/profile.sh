#!/bin/bash
# Builds fast-cp-tN, the fastest variant found: threads balanced, then C++ compiled, on a run of the first 500,000 cycles of one program.
# Usage: bash profile.sh SETUP_FOLDER IMAGES_FOLDER LOG_FOLDER THREADS      three builds and two runs, about 20 minutes on 4 CPUs
# Needs what build_sim.sh needs, and the profiling runtime of clang (package libclang-rt-18-dev, or RESOURCE_DIR).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); setup=$1; images=$2; logs=$3; n=$4; program=csrng_edn_concurrency_test
last() { ls -td "$logs"/"$1"-t"$n"-"$program"-500000.*/ | head -1; }      # the folder of the run just made
bash "$here/build_sim.sh" build "$setup" fast-prof "$n"
bash "$here/measure.sh" "$setup/fast-prof-t$n" "$images" "$program" "$logs" 500000
export THREAD_PROFILE; THREAD_PROFILE=$(last fast-prof)profile.vlt
bash "$here/build_sim.sh" build "$setup" fast-gen "$n"
bash "$here/measure.sh" "$setup/fast-gen-t$n" "$images" "$program" "$logs" 500000
# the tool of the system's clang 18: the one that ambiente.sh puts first in the PATH comes with CIRCT and refuses the format
/usr/bin/llvm-profdata-18 merge -o "$logs/clang.profdata" "$(last fast-gen)"*.profraw
CLANG_PROFILE=$logs/clang.profdata bash "$here/build_sim.sh" build "$setup" fast-cp "$n"
! grep -q PROFOUTOFDATE "$setup/fast-cp-t$n/verilator.log" || { echo "the profile of the threads does not match"; exit 1; }

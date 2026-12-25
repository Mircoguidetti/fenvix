#!/bin/bash
# Builds the Verilator bench of OpenTitan (chip_sim_tb), with Verilator 5.054, in one of these variants.
# Usage: bash build_sim.sh setup OT_FOLDER SETUP_FOLDER                 FuseSoC writes the file list, once
#        bash build_sim.sh build SETUP_FOLDER VARIANT THREADS [JOBS]    -> SETUP_FOLDER/VARIANT-tN/Vchip_sim_tb
# VARIANT: opentitan  the options of OpenTitan (chip_sim.core), with only what 5.054 needs: C++17, --no-timing and -Wno-ENUMVALUE
#          fast       no trace, no RVFI, -O3 --x-assign fast --x-initial fast --no-assert, clang -O3 -march=native
#          fast-gcc   as fast, with g++
#          fast-prof  as fast, and a run writes profile.vlt, the cost of each piece of the threads
#          fast-tp    as fast, with the threads balanced on THREAD_PROFILE=profile.vlt
#          fast-gen   as fast-tp, and a run writes a clang profile (*.profraw); without THREAD_PROFILE as fast
#          fast-cp    as fast-gen, compiled on CLANG_PROFILE=x.profdata (llvm-profdata merge of the same clang 18, not the one of CIRCT) in place of writing one
# Needs fusesoc (setup) and verilator (build) in the PATH, libelf, and lz4 for the trace of "opentitan".
# RESOURCE_DIR, when set, is a clang resource folder that holds the profiling runtime (fast-gen).
# DEV_LIBS, when set, is a folder with their usr/include and usr/lib (nothing is installed in the system).
set -euo pipefail
case ${1:-} in
setup)
  ot=$(cd "$2" && pwd); mkdir -p "$3"; out=$(cd "$3" && pwd)
  [ "$(git -C "$ot" rev-parse HEAD)" = 9f20940d494a223cc950a5b98f748fb28109d458 ] || { echo "not the commit of the plan"; exit 2; }
  fusesoc --cores-root="$ot" run --flag=fileset_top --target=sim --setup --build-root="$out" lowrisc:dv:chip_verilator_sim > "$out/setup.log" 2>&1 \
    || { tail -20 "$out/setup.log"; exit 1; } ;;
build)
  root=$(cd "$2" && pwd); variant=$3; threads=$4; jobs=${5:-$(nproc)}; dir=$root/$variant-t$threads
  [ "$(verilator --version | cut -d' ' -f2)" = 5.054 ] || { echo "Verilator 5.054 is needed"; exit 2; }
  [ ! -e "$dir" ] || { echo "$dir exists already"; exit 2; }
  tp=${THREAD_PROFILE:+$(realpath "$THREAD_PROFILE")}; cp=${CLANG_PROFILE:+$(realpath "$CLANG_PROFILE")}
  mkdir "$dir"; cd "$dir"; list=$(ls "$root"/sim-verilator/*.vc)      # beside sim-verilator: the paths of the list are ../src/...
  elf=${DEV_LIBS:-}
  common=(-CFLAGS "-std=c++17 -DVL_USER_STOP -DTOPLEVEL_NAME=chip_sim_tb ${elf:+-I$elf/usr/include}"
          -LDFLAGS "-pthread -lutil ${elf:+-L$elf/usr/lib/x86_64-linux-gnu} -lelf"
          -DDISABLE_PRIM_CDC_RAND_DELAY --no-timing -Wno-ENUMVALUE --unroll-count 512 -Wall -Wno-fatal --threads "$threads")
  case $variant in
    opentitan) cp "$list" files.vc; make=()
      options=(--trace --trace-fst --trace-structs --trace-params --trace-max-array 1024 -CFLAGS "-Wall -DVM_TRACE_FMT_FST") ;;
    fast|fast-gcc|fast-prof|fast-tp|fast-gen|fast-cp) grep -vx -- '-DRVFI=1' "$list" > files.vc; make=(OPT_FAST="-O3 -march=native" OPT_SLOW=-O1 OPT_GLOBAL="-O3 -march=native")
      [ "$variant" = fast-gcc ] || make+=(CXX=clang++ LINK=clang++)
      options=(-O3 --x-assign fast --x-initial fast --no-assert)
      case $variant in
        fast-prof) options+=(--prof-pgo) ;;
        fast-tp|fast-gen|fast-cp) if [ -n "$tp" ]; then options+=("$tp"); elif [ "$variant" = fast-tp ]; then echo "THREAD_PROFILE is missing"; exit 2; fi
          case $variant in
            fast-gen) flags="-fprofile-generate -fprofile-update=atomic ${RESOURCE_DIR:+-resource-dir=$RESOURCE_DIR}" ;;      # atomic: the threads share the counters
            fast-cp) flags="-fprofile-use=${cp:?CLANG_PROFILE is missing} -Wno-profile-instr-unprofiled" ;;
            *) flags= ;;
          esac
          options+=(-CFLAGS "$flags" -LDFLAGS "$flags") ;;
      esac ;;
    *) echo "unknown variant"; exit 2 ;;
  esac
  { echo "verilator -f files.vc ${common[*]} ${options[*]}"; echo "make ${make[*]:-}"; } > options.txt; cat options.txt
  start=$SECONDS
  verilator -f files.vc "${common[@]}" "${options[@]}" > verilator.log 2>&1 || { grep -A6 '%Error' verilator.log | head -40; exit 1; }
  echo "verilator $((SECONDS - start)) s"; start=$SECONDS
  make -j "$jobs" -f Vchip_sim_tb.mk "${make[@]}" > make.log 2>&1 || { grep -m10 -A5 'error' make.log; tail -3 make.log; exit 1; }
  echo "make $((SECONDS - start)) s"; ls -l Vchip_sim_tb ;;
*) sed -n '2,/^set/p' "$0"; exit 2 ;;
esac

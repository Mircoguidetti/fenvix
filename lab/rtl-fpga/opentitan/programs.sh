#!/bin/bash
# Compiles the two programs of O1a for the Verilator environment of OpenTitan and collects their memory images.
# Usage: bash programs.sh EMPTY_FOLDER IMAGES_FOLDER      (needs the servers of Bazel: run by .github/workflows/opentitan.yml)
set -euo pipefail
commit=9f20940d494a223cc950a5b98f748fb28109d458
tests="csrng_edn_concurrency_test otp_ctrl_mem_access_test"
mkdir -p "$1" "$2"; out=$(cd "$2" && pwd); cd "$1"; [ -z "$(ls -A)" ] || { echo "the folder is not empty"; exit 2; }
git init -q .; git fetch -q --depth 1 https://github.com/lowRISC/opentitan "$commit"; git checkout -q FETCH_HEAD
targets=(); for t in $tests; do targets+=("//sw/device/tests:${t}_sim_verilator"); done
# DISABLE_VERILATOR_BUILD: the simulator is built apart, with Verilator 5.054; here only the software
./bazelisk.sh build --define DISABLE_VERILATOR_BUILD=true --show_progress_rate_limit=30 --curses=no "${targets[@]}"
bin=$(./bazelisk.sh info --define DISABLE_VERILATOR_BUILD=true bazel-bin 2> /dev/null)
for t in $tests; do
  s=$bin/sw/device/tests/${t}_sim_verilator.bash; cp -L "$s" "$out/"; cat "$s"
  # every image that the test script names, and the ELF of the program
  grep -oE '[A-Za-z0-9_./-]+\.vmem' "$s" | sort -u | while read -r f; do
    for r in "$s.runfiles/lowrisc_opentitan/$f" "$bin/$f" "$f"; do [ ! -e "$r" ] || { cp -L "$r" "$out/"; break; }; done; done
  find "$bin/sw/device/tests/" -maxdepth 1 -name "${t}*sim_verilator*" \( -name '*.elf' -o -name '*.vmem' \) -exec cp -L {} "$out/" \;
done
cd "$out"; ls -l
# printed for images_from_log.py: the disassembly is large and stays out
for f in *.vmem *.elf; do echo "FILE-BEGIN $f $(sha256sum < "$f" | cut -d' ' -f1)"; xz -9e -c "$f" | base64 -w 200; echo "FILE-END $f"; done

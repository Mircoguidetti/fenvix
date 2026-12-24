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
for t in $tests; do
  s=$(./bazelisk.sh cquery --define DISABLE_VERILATOR_BUILD=true --output=files "//sw/device/tests:${t}_sim_verilator" 2> /dev/null | grep '\.bash$' | head -1)
  echo "script: $s"; cat "$s"
  # the images that the script loads (ROM, OTP, flash) are in the runfiles of the test
  find -L "$s.runfiles" "${s%.bash}.runfiles" \( -name '*.vmem' -o -name "${t}*.elf" \) -type f 2> /dev/null | sort -u | while read -r f; do echo "$f"; cp -Lf "$f" "$out/"; done
  [ -n "$(ls "$out"/${t}*.vmem 2> /dev/null)" ] || { echo "no image of $t: what the folders hold:"; find -L "$(dirname "$s")" -maxdepth 2 -name "${t}*" | head -40; exit 1; }
done
cd "$out"; ls -l
# printed for images_from_log.py: the disassembly is large and stays out
for f in *.vmem *.elf; do echo "FILE-BEGIN $f $(sha256sum < "$f" | cut -d' ' -f1)"; xz -9e -c "$f" | base64 -w 200; echo "FILE-END $f"; done

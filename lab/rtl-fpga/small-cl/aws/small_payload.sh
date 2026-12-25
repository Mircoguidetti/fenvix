#!/bin/bash
# The 20 hours of the small circuit on the f2.6xlarge: the payload of f2-exchange-prep/aws/on_machine.sh, which starts it as root in the folder of the
# downloaded files (this one, small-sources.tar.xz, small-recordings.tar.xz: aws/pack.py) and stops it with SIGTERM to all its processes.
#   prepare   huge pages, AWS SDK, our program, our image $FNX_AGFI, XDMA driver for its PCI number, every word of the memories, every recording once.
#             Each step has its own limit; together they are under PREP_MAX_MIN
#   run       small_run long: until RUN_MAX_MIN is almost over. Exit code: that of small_run (0 only if all of it is done and right)
#   reload    started by small_run when the FPGA is lost: the image again, and the driver finds the card
# In $FNX_OUT: summary.txt, results.jsonl, progress.txt of the run; prepare/ the same of the preparation, and the logs. The lines SMALL|... go on the console too.
set -u
FILES=$PWD; D=$(dirname "$FNX_OUT")/small; AWS=$D/aws-fpga; SRC=$D/src; REC=$D/recordings; P=$FNX_OUT/prepare; SELF=$FILES/$(basename "$0")
AWS_COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063
DEVICE=0xf010                                                                 # cl_id_defines.vh of CL_TEMPLATE, which our synthesis uses
GIT_MIN=5 SDK_MIN=5 GCC_MIN=1 PAGES_MIN=1 IMAGE_MIN=4 XDMA_MIN=10 MEMORY_MIN=5 SHORT_MIN=5; CARD_S=30; END_BEFORE_MIN=10
MIN_S=${FNX_MIN_S:-60}
RUN=$D/small_run; DEV=/dev; OPTIONS=()                                        # OPTIONS: of small_run, only in the tests

say() { echo "FNX|$*" | cut -c1-300 | tee -a "$FNX_LOG" >> "$FNX_CON"; }
limit() { local m=$1; shift; timeout -k 10 $((m * MIN_S)) "$@"; }             # limit <minutes> <command>: SIGTERM, then SIGKILL
last() { tail -n 1 "$1" 2>/dev/null | tr -cd ' -~' | cut -c1-180; }

# ------------------------------------------------------------------ what the tests replace: there is no FPGA and no network there
get_sdk() {
  mkdir -p "$AWS" && cd "$AWS" && git init -q . && { git remote add origin https://github.com/aws/aws-fpga.git 2>/dev/null; true; } &&
    git sparse-checkout set --cone sdk shared developer_resources/runtime_ami_builder && limit $GIT_MIN git fetch -q --depth 1 origin $AWS_COMMIT && git checkout -q FETCH_HEAD &&
    [ "$(git rev-parse HEAD)" = $AWS_COMMIT ]
}
build_sdk() { cd "$AWS/sdk/userspace" && limit $SDK_MIN ./mkall_fpga_mgmt_tools.sh; }
pages() { limit $PAGES_MIN bash "$SRC/exchange-shell/host/prepare_machine.sh"; }
tool() { "$AWS/sdk/userspace/fpga_mgmt_tools/src/$1" "${@:2}"; }
export -f tool; export AWS LD_LIBRARY_PATH=$AWS/sdk/userspace/lib/so PATH=$AWS/sdk/userspace/fpga_mgmt_tools/src:$PATH                # the tools call each other by name
driver() { cd "$AWS" && limit $XDMA_MIN developer_resources/runtime_ami_builder/scripts/install_xdma_driver.sh -d $DEVICE; }

# ------------------------------------------------------------------ steps
build_run() {                                                                 # no -Werror: the gcc of Rocky 8 may warn where ours does not
  local s=$AWS/sdk/userspace h=$SRC/small-cl/host x=$SRC/f2-exchange-prep/host
  limit $GCC_MIN gcc -std=c11 -O2 -msse4.2 -Wall -Wextra -isystem "$s/include" -o "$RUN" "$h/run.c" "$h/board.c" "$h/words.c" "$h/from-host-v4/aws.c" "$SRC/exchange-shell/host/exchange_platform.c" \
    "$x/mixed_platform.c" "$x/peers.c" "$x/replay.c" -L"$s/lib" -lfpga_mgmt -lrt -lpthread
}
image() {                                                                     # our image in slot 0, and the FPGA that answers with our PCI number
  local d
  limit 1 bash -c 'tool fpga-clear-local-image -S 0 -H'
  limit $IMAGE_MIN bash -c 'tool fpga-load-local-image -S 0 -I "$1" -H' - "$FNX_AGFI" || return 1
  d=$(limit 1 bash -c 'tool fpga-describe-local-image -S 0 -R -H'); echo "$d"
  grep -qE "^AFI +0 +$FNX_AGFI +loaded" <<<"$d" || { echo "$FNX_AGFI is not loaded"; return 1; }
  awk -v id=$DEVICE '$1 == "AFIDEVICE" && tolower($4) == id { found = 1 } END { exit !found }' <<<"$d" || { echo "no FPGA with the PCI number $DEVICE: another image, or another CL"; return 1; }
}
card() {                                                                      # the files of the driver, which come a moment after the card
  local i; for ((i = 0; i < CARD_S * 2; i++)); do compgen -G "$DEV/xdma*_h2c_0" > /dev/null && compgen -G "$DEV/xdma*_c2h_0" > /dev/null && return 0; sleep 0.5; done
  echo "no $DEV/xdma*_h2c_0: the driver has not taken the card"; return 1
}
machine() { local x; for x in lscpu "uname -a" "gcc --version" lsmod "modinfo xdma" "lspci -vvd 1d0f:" "ls -l $DEV/" dmesg; do echo "== $x"; timeout 20 $x 2>&1 | tail -n 500; done > "$P/machine.txt"; }
step() { # step <name> <command...>: its output in prepare/<name>.log; not 0: the preparation ends here
  local name=$1 since; shift; since=$(date +%s)
  ( "$@" ) > "$P/$name.log" 2>&1; local rc=$?
  say "prepare|$name|codice=$rc|$(($(date +%s) - since))s$([ $rc = 0 ] || echo "|$(last "$P/$name.log")")"
  [ $rc = 0 ] || exit 1
}
unpack() {
  mkdir -p "$SRC" "$REC" && tar -xJf "$FILES/small-sources.tar.xz" -C "$SRC" && tar -xJf "$FILES/small-recordings.tar.xz" -C "$REC" && (cd "$SRC/small-cl/host/from-host-v4" && sha256sum -c SHA256SUMS)
}
memory_test() { limit $MEMORY_MIN "$RUN" memory "$REC" --out "$P" "${OPTIONS[@]}"; }
short_test() { limit $SHORT_MIN "$RUN" short "$REC" --out "$P" "${OPTIONS[@]}" --reload "bash '$SELF' reload"; }

[ -z "${FNX_SMALL_TEST:-}" ] || . "$FNX_SMALL_TEST"                           # tests only
case "${1:-}" in
  prepare)
    mkdir -p "$P"; trap machine EXIT                                          # also when a step fails: this machine will not be there any more
    [[ "${FNX_AGFI:-}" =~ ^agfi-[0-9a-f]+$ ]] || { say "ERRORE|manca FNX_AGFI, la nostra immagine"; exit 1; }
    step files unpack
    step pages pages                                                          # first: later the memory may be in pieces
    step sdk_files get_sdk
    step sdk build_sdk
    step program build_run
    step image image
    step driver driver
    step card card
    step memory memory_test
    step short short_test
    grep -h '^SMALL|' "$P/summary.txt" | sed 's/^SMALL|//' | while read -r l; do say "SMALL|$l"; done;;
  run)
    . "$FILES/limits.sh"; [ -z "${FNX_LIMITS:-}" ] || . "$FNX_LIMITS"
    # it ends by itself before on_machine.sh ends it. It turns the exchange off by itself when it gets SIGTERM, which goes to all of us: here we only wait for it
    trap 'told=1' TERM
    "$RUN" long "$REC" --out "$FNX_OUT" --minutes "$(awk "BEGIN { print ($RUN_MAX_MIN - $END_BEFORE_MIN) * $MIN_S / 60 }")" "${OPTIONS[@]}" --reload "bash '$SELF' reload" & R=$!
    told=0; wait $R; rc=$?
    while [ $told = 1 ]; do told=0; wait $R; w=$?; [ $w = 127 ] || rc=$w; done                    # a signal ends `wait`, not small_run. 127: it had already ended
    dmesg 2>/dev/null | tail -n 300 > "$FNX_OUT/dmesg.txt"
    grep -h '^SMALL|' "$FNX_OUT/summary.txt" 2>/dev/null | sed 's/^SMALL|//' | while read -r l; do say "SMALL|$l"; done
    exit $rc;;
  reload) { date -u +%FT%TZ; image && card; } >> "$FNX_OUT/reload.log" 2>&1;;
  *) echo "small_payload.sh prepare|run|reload"; exit 2;;
esac

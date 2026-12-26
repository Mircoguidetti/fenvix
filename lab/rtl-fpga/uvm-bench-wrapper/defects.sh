#!/bin/bash
# Proof 5: a wrapper with a fault put in it, and the bench has to see it. Usage: bash defects.sh WORK HEX OUT
#   Builds and runs that are already in OUT are not repeated.
#   8 agents, seed 1, at most 200000 cycles (the good run takes 171000): a chip that waits for ever is stopped by the bench.
#   late: every output one cycle late (-DFNXG_RITARDO, made for this in guscio_comune.cpp); mem_address, mem_data, core_port: one wrong
#   bit in one cycle (defect.py). WRAPPER_DIR as in build.sh. The run without a defect is one of the 12 of proof 3.
source "$(dirname "$0")/common.sh"; W=$(cd "$1" && pwd); HEX=$2; mkdir -p "$3"; O=$(cd "$3" && pwd); G=${WRAPPER_DIR:-$W/zero.wrapper}
for d in late mem_address mem_data core_port; do
  [ ! -x "$O/$d/obj/Vtb" ] || continue
  if [ $d = late ]; then bash "$HERE/build.sh" "$W" zero wrapper uvm "$O/$d" -CFLAGS -DFNXG_RITARDO
  else
    python3 -I "$HERE/defect.py" "$G/guscio_FnxTop.sv" "$W/zero/tile_tl.svh" $d 100 "$O/$d.sv"
    WRAPPER_SV=$O/$d.sv bash "$HERE/build.sh" "$W" zero wrapper uvm "$O/$d"
  fi
done
for d in late mem_address mem_data core_port; do     # a build that was already there can be of another wrapper
  [ "$(cat "$O/$d/wrapper.txt")" = "$(python3 -I "$HERE/wrapper_hash.py" "$G")" ] || { echo "$d: a build of another wrapper"; exit 1; }
done
for d in late mem_address mem_data core_port; do echo "$d"; done | HEX=$HEX O=$O HERE=$HERE xargs -P "${PAR:-3}" -I{} bash -c 'echo "8 1 +MAX_CYCLES=200000" | bash "$HERE/runs.sh" "$O/{}" "$HEX"'
# paste: a run stopped by too many errors can print its report more than once, and run.sh then writes more numbers, on more lines
for d in late mem_address mem_data core_port; do
  echo "$d | $(cat "$O/$d/lines/"* | paste -sd' ' | sed 's/ | walltime [^|]*//') | engine $(sed -n 's/^guscio FnxTop: \([0-9]*\) Vcycle$/\1/p' "$O/$d/logs/"*) of $(sed -n 's/^FP end \([0-9]*\) .*/\1/p' "$O/$d/logs/"*) cycles | $(grep -h '^DEFECT' "$O/$d/logs/"* || echo 'every cycle')"
done
echo "side B: $(cat "$O/late/wrapper.txt")"

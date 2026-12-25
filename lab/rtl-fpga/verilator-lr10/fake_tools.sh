#!/bin/bash
# Writes in folder $1 a fake Verilator, numactl and llvm-profdata, for test_bench.sh and aws/test_machine.sh.
# The fake model prints what the real one prints on the 3x3 chip with either program (5% faster with the one where every core works), with a speed that depends only on configuration, threads and placement.
# File $FAULTS, one fault a line: "folder which-run crash|kill|hang|slow|cycle|print" (which-run: number or "all") or "folder verilate|compile|stale|wait".
F=$1; mkdir -p "$F"
cat > "$F/model" <<'M'
#!/bin/bash
me=$(basename "$(dirname "$(readlink -f "$0")")"); conf=${me%-*}; n=${me##*-}; place=${FAKE_PLACE:-auto}
[ "$n" = "$FNX_THREADS" ] || { echo "asked for $FNX_THREADS threads, built for $n"; exit 9; }
echo "$place" > "$(dirname "$0")/place"; echo x >> "$(dirname "$0")/count"; k=$(wc -l < "$(dirname "$0")/count"); fault=
while read -r who which what; do [ "$who" = "$me" ] && { [ "$which" = all ] || [ "$which" = "$k" ]; } && fault=$what; done < "${FAULTS:-/dev/null}"
[ "$fault" = hang ] && sleep 600
[ "$fault" = slow ] && sleep 6
[ "$fault" = kill ] && kill -KILL $$
[ "$fault" = crash ] && kill -SEGV $$
case $me in profgen-*) echo '`verilator_config' > profile.vlt;; ccgen-*) echo raw > "$LLVM_PROFILE_FILE";; esac
case "$*" in
  *all-cores*) c=231334; more=1.05; p=9e19329c6fc59880; rest='letture 12016 scritture 5416 ultimo_ciclo_scrittura 230521'; top=8159; all=557d70bdd8e26dec;;
  *) c=389456; more=1; p=8b7017ce210b3f79; rest='letture 2328 scritture 80 ultimo_ciclo_scrittura 377725'; top=4935; all=d0c0852f3046718b;;
esac
[ "$fault" = cycle ] && c=$((c-1)); [ "$fault" = print ] && p=${p%?}8
echo "WINDOW 50000 5.0000"; echo "@    $c: Test passed"
awk -v c=$c -v f="$conf" -v n="$n" -v p="$place" -v more=$more 'BEGIN {d = n - 20; if (d < 0) d = -d; k = 10 - d / 10; if (p == "pinned") k += .5
  if (f == "paper") k *= .8; if (f == "guide-gcc") k *= .9; if (f == "thread-pgo") k *= 1.1; if (f == "full-pgo") k *= 1.3
  k *= more
  printf "TIMED cycles %d seconds %.4f khz %.4f\n", c, c / k / 1000, k}'
echo "N4A4 SIZE 8192 max_addr $top $rest impronta_scritture $p impronta_64KiB $all"
M
cat > "$F/verilator" <<'V'
#!/bin/bash
[ "$1" = --version ] && { echo "Verilator fake"; exit; }; FAULTS=${FAULTS:-/dev/null}
[ "$FAULTS" = /dev/null ] || echo "$*" >> "$FAULTS.commands"; prev=; for a in "$@"; do [ "$prev" = --Mdir ] && d=$a; prev=$a; done; me=$(basename "$d")
grep -q "^$me verilate" "$FAULTS" && { echo "%Error: fake"; exit 1; }
grep -q "^$me stale" "$FAULTS" && echo "%Warning-PROFOUTOFDATE: profile.vlt:1: fake"
grep -q "^$me wait" "$FAULTS" && sleep 600
echo > "$d/VMain.cpp"; echo > "$d/VMain.h"; echo "- allocated 1.0 MB"
printf 'VMain:\n\t@echo "$(CXX) $(OPT_FAST) | $(USER_LDFLAGS)" > how\n\t@! grep -q "^$(notdir $(CURDIR)) compile" $(or $(FAULTS),/dev/null) || { echo "error: fake"; exit 1; }\n\t@cp %s/model VMain\n' "$(cd "$(dirname "$0")" && pwd)" > "$d/VMain.mk"
V
printf '#!/bin/bash\n[ "$1" = -C ] && [ "$VERILATOR_NUMA_STRATEGY" = none ] || exit 9\nshift 2; FAKE_PLACE=pinned exec "$@"\n' > "$F/numactl"
printf '#!/bin/bash\ncat "${@:4}" > "$3"\n' > "$F/llvm-profdata"
chmod +x "$F"/*

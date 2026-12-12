#!/bin/bash
# Livello disco: byte freddi veri -> swap su file di disco (priorita' 200 > zram 100), DRAM liberata e latenza di rilettura.
# Uso: pageout_disk.sh <file_freddi>
set -u
G=${G:-/tmp/claude-0/s/867835953231/scratchpad/g2}; IN=$1
C=/sys/fs/cgroup/memory/process_api/01a266bd-a97e-75fd-99fb-6145b2b39ae4/claude-code-bash/pgtest
mkdir -p $G/swap $C
SZ=$(( $(stat -c %s $IN) / 1048576 + 512 ))
[ -f $G/swap/swapfile ] || { dd if=/dev/zero of=$G/swap/swapfile bs=1M count=$SZ status=none; chmod 600 $G/swap/swapfile; mkswap $G/swap/swapfile >/dev/null; }
swapon -p 200 $G/swap/swapfile
echo -1 > $C/memory.limit_in_bytes
coproc P { echo $BASHPID > $C/cgroup.procs; exec $G/bin/pageout_disk $IN; }
read -r L <&${P[0]}; echo "$L"
grep -E "^(rss|swap|cache|swapcached|active_anon|inactive_anon) " $C/memory.stat | tr '\n' ' '; echo " <- cgroup prima del recupero"
U=$(cat $C/memory.usage_in_bytes); RSS=$(awk '$1=="rss"{print $2}' $C/memory.stat)
echo $(( RSS + 2*1048576 )) > $C/memory.limit_in_bytes 2>/dev/null || echo "limite rifiutato"
grep -E "^(rss|swap|cache|swapcached|active_anon|inactive_anon) " $C/memory.stat | tr '\n' ' '; echo " <- cgroup dopo il recupero (usage prima=$U dopo=$(cat $C/memory.usage_in_bytes))"
echo -1 > $C/memory.limit_in_bytes
echo go >&${P[1]}
read -r L <&${P[0]}; echo "$L"
wait
swapoff $G/swap/swapfile

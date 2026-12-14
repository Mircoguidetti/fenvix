#!/bin/bash
# Prova A: latenza di un page fault maggiore per backend di swap. Da eseguire come root.
# Uscite: risultati/A/fault_<backend>.csv (ns per pagina), risultati/A/log.txt
D=$(cd "$(dirname "$0")" && pwd); . $D/comune.sh
O=$D/risultati/A; mkdir -p $O
MB=${MB:-1024}; S=${S:-30000}
gcc -O2 -Wall -o /usr/local/bin/faultlat $D/faultlat.c || { log "compilazione fallita"; exit 1; }
info_sistema > $O/sistema.txt 2>&1
echo 0 > /proc/sys/vm/page-cluster   # niente readahead di swap: si misura la singola pagina
CG=/sys/fs/cgroup/poolA; mkdir -p $CG
for b in disco nbd ram nvmetcp zswap disco; do
  f=$O/fault_$b.csv; [ -f $f ] && f=$O/fault_${b}_ripetuto.csv
  log "=== backend $b"
  if ! swap_su $b; then log "backend $b NON disponibile"; continue; fi
  echo max > $CG/memory.high
  sh -c "echo \$\$ > $CG/cgroup.procs; exec faultlat $MB $S $f $CG" 2>&1 | sed "s/^/  [$b] /"
  log "fatto $b ($(wc -l < $f 2>/dev/null) righe)"
done
swap_tutto_via
log "fine prova A"

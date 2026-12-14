#!/bin/bash
# Prova B: rallentamento di Redis/memcached dentro una VM QEMU/KVM mentre l'host sposta la memoria della VM in swap.
# Uso (root): prova_b.sh <redis|memcached> <disco|nbd|nvmetcp|zswap|damon>
# Il processo qemu sta nel cgroup /sys/fs/cgroup/poolvm; si abbassa memory.high: 100 (3 volte),95,90,...,30 % della memoria
# del cgroup misurata dopo il caricamento (per "damon": DAMON_RECLAIM con min_age che scende, swap su disco;
# se il kernel non ha DAMON_RECLAIM: memory.reclaim proattivo a ritmo fisso, che sale passo dopo passo).
# Giro 2: dischi della VM con cache=none (la cache del disco dell'host non finisce nel cgroup), misure da 60 s.
# Uscite: risultati/B_<carico>_<backend>/livelli.csv + uscite grezze di memtier.
D=$(cd "$(dirname "$0")" && pwd); . $D/comune.sh
CAR=$1; BK=$2; O=$D/risultati/${GIRO:-giro2}/B_${CAR}_${BK}; mkdir -p $O/grezzi; exec > >(tee -a $O/log.txt) 2>&1
N=${N:-1600000}; ASSEST=${ASSEST:-8}; LIVELLI=${LIVELLI:-"100 100 100 95 90 85 80 75 70 65 60 55 50 45 40 35 30"}; SMP=${SMP:-2}; RISC=${RISC:-20}; DUR=${DUR:-60}; VMMB=${VMMB:-3072}; LIMITE=${LIMITE:-3000}
PINVM=""; PINMT=""; [ "${PIN:-0}" = 1 ] && { PINVM="taskset -c 0"; PINMT="taskset -c 1"; }   # giro 3: VM sulla CPU 0, memtier sulla CPU 1
W=/mnt/poolw; mkdir -p $W; CG=/sys/fs/cgroup/poolvm; mkdir -p $CG
info_sistema > $O/sistema.txt 2>&1
command -v memtier_benchmark >/dev/null || { log "memtier mancante"; exit 1; }
SBK=$BK; [ $BK = damon ] && SBK=disco
swap_su $SBK || { log "backend $BK non disponibile"; exit 1; }
[ $BK = damon ] && zswap_set N
{ echo "--- DAMON"; grep -i damon /boot/config-$(uname -r); ls /sys/kernel/mm/damon /sys/module/damon_reclaim 2>&1; } >> $O/sistema.txt 2>&1

porta_ok() { timeout 3 bash -c "exec 3<>/dev/tcp/$1/$2; printf '$3\r\n' >&3; head -c 8 <&3" 2>/dev/null | grep -q "$4"; }
if [ $CAR = redis ]; then PROTO=redis; GP=6379; FP=16379; CMD=PING; ATT=PONG; else PROTO=memcache_text; GP=11211; FP=21211; CMD=version; ATT=VERS; fi

avvia_vm() {
  cd $W
  [ -s noble.img ] || curl -fsSL --retry 3 -o noble.img https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img || return 1
  qemu-img create -q -f qcow2 -b noble.img -F qcow2 disk.qcow2 10G || return 1
  local altro=memcached; [ $CAR = memcached ] && altro=redis-server
  cat > user-data <<UD
#cloud-config
password: pool
chpasswd: {expire: false}
package_update: true
packages: [redis-server, memcached]
runcmd:
  - systemctl disable --now unattended-upgrades apt-daily.timer apt-daily-upgrade.timer snapd.service snapd.socket || true
  - sed -i 's/^bind .*/bind 0.0.0.0/; s/^protected-mode yes/protected-mode no/; s/^save /# save /; s/^appendonly .*/appendonly no/' /etc/redis/redis.conf
  - sh -c 'echo "save \"\"" >> /etc/redis/redis.conf'
  - sed -i 's/^-l .*/-l 0.0.0.0/; s/^-m .*/-m 2400/' /etc/memcached.conf
  - sh -c 'echo "-t 2" >> /etc/memcached.conf'
  - systemctl restart redis-server memcached
  - systemctl disable --now $altro
  - sh -c 'echo POOL_PRONTO > /dev/ttyS0'
UD
  printf 'instance-id: pool1\nlocal-hostname: pool\n' > meta-data
  printf 'version: 2\nethernets:\n  e0:\n    match: {macaddress: "52:54:00:12:34:01"}\n    dhcp4: true\n  e1:\n    match: {macaddress: "52:54:00:12:34:02"}\n    addresses: [192.168.77.2/24]\n' > network-config
  cloud-localds -N network-config seed.iso user-data meta-data || return 1
  ip tuntap add dev tap0 mode tap 2>/dev/null; ip addr add 192.168.77.1/24 dev tap0 2>/dev/null; ip link set tap0 up
  modprobe vhost_net 2>/dev/null; local VH=on; [ -c /dev/vhost-net ] || VH=off
  sh -c "echo \$\$ > $CG/cgroup.procs; exec $PINVM qemu-system-x86_64 -enable-kvm -cpu host -smp $SMP -m $VMMB -display none -monitor none \
    -serial file:$O/vm_serial.log -drive file=$W/disk.qcow2,if=virtio,cache=none -drive file=$W/seed.iso,if=virtio,format=raw,readonly=on,cache=none \
    -netdev user,id=n0,hostfwd=tcp:127.0.0.1:$FP-:$GP -device virtio-net-pci,netdev=n0,mac=52:54:00:12:34:01 \
    -netdev tap,id=n1,ifname=tap0,script=no,downscript=no,vhost=$VH -device virtio-net-pci,netdev=n1,mac=52:54:00:12:34:02" > $O/qemu.log 2>&1 &
  local t=0
  while [ $t -lt 900 ]; do
    sleep 10; t=$((t+10))
    if grep -aq POOL_PRONTO $O/vm_serial.log 2>/dev/null; then
      if porta_ok 192.168.77.2 $GP $CMD $ATT; then H=192.168.77.2; P=$GP; break; fi
      if porta_ok 127.0.0.1 $FP $CMD $ATT; then H=127.0.0.1; P=$FP; break; fi
    fi
    pgrep -f qemu-system >/dev/null || { log "qemu morto"; cat $O/qemu.log; return 1; }
  done
  [ -n "${H:-}" ] || return 1
  log "VM pronta dopo $t s, servizio su $H:$P (vhost=$VH)"
  MODO=vm
}
avvia_proc() {   # ripiego: il servizio gira come processo dell'host nel cgroup
  pkill -f qemu-system; sleep 2
  if [ $CAR = redis ]; then P=6390; sh -c "echo \$\$ > $CG/cgroup.procs; exec redis-server --port $P --bind 127.0.0.1 --save '' --appendonly no --protected-mode no" > $O/servizio.log 2>&1 &
  else P=11290; sh -c "echo \$\$ > $CG/cgroup.procs; exec memcached -u root -l 127.0.0.1 -p $P -m 2400 -t 2" > $O/servizio.log 2>&1 & fi
  H=127.0.0.1; sleep 3; porta_ok $H $P $CMD $ATT || return 1
  MODO=processo; log "ripiego: servizio come processo su $H:$P"
}
H=""; MODO=""
avvia_vm || avvia_proc || { log "nessun servizio avviato"; exit 1; }
echo max > $CG/memory.high

MT="$PINMT memtier_benchmark -s $H -p $P -P $PROTO --hide-histogram -d 1000 --random-data --key-minimum=1 --key-maximum=$N"
log "carico dei dati: $N chiavi da 1000 byte (100 connessioni, ordine intercalato)"
timeout 900 $MT --ratio=1:0 --key-pattern=P:P --requests=allkeys --threads=2 --clients=50 > $O/grezzi/popola.txt 2>&1
log "popola: $(python3 $D/parse_memtier.py $O/grezzi/popola.txt)"
PAT="--key-pattern=G:G"   # gaussiana, media al centro, dev. std. = (max-min)/6 (predefinito memtier)
CARICO="$MT --ratio=1:10 $PAT --threads=2 --clients=8 --print-percentiles=50,99,99.9"
timeout $((RISC+100)) $CARICO --test-time=$RISC > $O/grezzi/riscaldamento.txt 2>&1
M100=$(cat $CG/memory.current); log "memoria del cgroup a regime (100%): $M100 byte"
echo "M100=$M100 MODO=$MODO H=$H" > $O/parametri.txt
st() { local s=$CG/memory.stat; echo "$(cat $CG/memory.current),$(cat $CG/memory.swap.current),$(cat $CG/memory.zswap.current 2>/dev/null || echo 0),$(awk '$1=="zswapped"{print $2}' $s),$(awk '$1=="anon"{print $2}' $s),$(awk '$1=="file"{print $2}' $s)"; }
mf() { awk '$1=="pgmajfault"{print $2}' $CG/memory.stat; }
CSV=$O/livelli.csv
echo "carico,backend,modo,passo,livello_pct,parametro,high_bytes,durata_reclaim_s,mem_current,swap_current,zswap_current,zswapped,anon,file,majflt,ops,p50_ms,p99_ms,avg_ms" > $CSV
misura() {  # $1 passo $2 livello $3 min_age $4 high $5 durata_reclaim
  timeout $((ASSEST+90)) $CARICO --test-time=$ASSEST > /dev/null 2>&1   # assestamento dopo il cambio di livello
  local f0=$(mf); local g=$O/grezzi/passo$1.txt
  timeout $((DUR+90)) $CARICO --test-time=$DUR > $g 2>&1
  local f1=$(mf); local r=$(python3 $D/parse_memtier.py $g | tr ' ' ',')
  echo "$CAR,$BK,$MODO,$1,$2,$3,$4,$5,$(st),$((f1-f0)),$r" | tee -a $CSV
}
if [ $BK != damon ]; then
  i=0
  for L in ${LIVELLI//,/ }; do
    i=$((i+1)); [ $SECONDS -gt $LIMITE ] && { log "tempo finito, mi fermo a $L%"; break; }
    if [ $L = 100 ]; then HB=max; PR=base; else HB=$((M100*L/100)); PR=NA; fi
    t0=$(date +%s.%N); timeout 600 sh -c "echo $HB > $CG/memory.high"; t1=$(date +%s.%N)
    misura $i $L $PR $HB $(python3 -c "print(round($t1-$t0,2))")
  done
else
  PP=/sys/module/damon_reclaim/parameters
  if [ -d $PP ]; then
    # tutta la RAM fisica (la regione predefinita e' solo il blocco piu' grande di System RAM)
    rs=$(grep -E '^[0-9a-f]+-[0-9a-f]+ : System RAM' /proc/iomem | head -1 | cut -d- -f1); re=$(grep -E '^[0-9a-f]+-[0-9a-f]+ : System RAM' /proc/iomem | tail -1 | cut -d- -f2 | cut -d' ' -f1)
    echo $((16#$rs)) > $PP/monitor_region_start; echo $((16#$re + 1)) > $PP/monitor_region_end
    echo 1000 > $PP/wmarks_high; echo 999 > $PP/wmarks_mid; echo 0 > $PP/wmarks_low   # attivo sempre (la RAM libera del runner e' >50%)
    echo 100 > $PP/quota_ms
    for p in $(ls $PP); do echo "$p=$(cat $PP/$p 2>/dev/null)"; done > $O/damon_parametri_iniziali.txt
    i=0; acceso=0
    for A in base base base 120 60 30 15 8 4 2; do
      i=$((i+1)); [ $SECONDS -gt $LIMITE ] && { log "tempo finito, mi fermo a min_age $A"; break; }
      if [ $A = base ]; then misura $i 100 base max 0; continue; fi
      echo $((A*1000000)) > $PP/min_age
      if [ $acceso = 0 ]; then echo Y > $PP/enabled; acceso=1; else echo Y > $PP/commit_inputs; fi
      s=$((A + A/2 + 40)); log "DAMON min_age=$A s: assestamento $s s con il carico acceso"
      timeout $((s+90)) $CARICO --test-time=$s > /dev/null 2>&1
      misura $i NA $A max $s
      echo "min_age=$A $(for p in nr_reclaimed_regions bytes_reclaimed_regions nr_quota_exceeds kdamond_pid; do echo -n "$p=$(cat $PP/$p 2>/dev/null) "; done)" >> $O/damon_stato.txt
    done
    echo N > $PP/enabled
  else
    log "DAMON_RECLAIM non c'e' nel kernel: ripiego su memory.reclaim proattivo a ritmo fisso (ogni 2 s), il ritmo sale a ogni passo"
    BK=reclaimritmo; i=0; RP=""
    for R in base base base 2 4 8 16 32 64; do   # MB/s
      i=$((i+1)); [ $SECONDS -gt $LIMITE ] && break
      [ -n "$RP" ] && kill $RP 2>/dev/null
      if [ $R = base ]; then misura $i 100 base max 0; continue; fi
      ( while :; do echo $((R*2))M > $CG/memory.reclaim 2>/dev/null; sleep 2; done ) & RP=$!
      log "reclaim a $R MB/s: assestamento 120 s con il carico acceso"; timeout 210 $CARICO --test-time=120 > /dev/null 2>&1
      misura $i NA $R max 120
    done
    kill $RP 2>/dev/null
  fi
fi
if [ "${FINALE:-0}" = 1 ] && [ $BK != damon ] && [ $BK != reclaimritmo ]; then
  echo max > $CG/memory.high; log "controllo deriva: memory.high=max, carico acceso 120 s, poi 2 misure 'finale'"
  timeout 210 $CARICO --test-time=120 > /dev/null 2>&1
  misura $((i+1)) 100 finale max 0; misura $((i+2)) 100 finale max 0
fi
log "fine; swap usato: $(swapon --show --noheadings | tr '\n' ' ')"
pkill -f qemu-system; pkill -x redis-server; pkill -x memcached
true

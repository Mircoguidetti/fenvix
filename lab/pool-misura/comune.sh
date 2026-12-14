# Funzioni comuni (da eseguire come root). Backend di swap:
#  disco  = file di swap sul disco del runner (NVMe virtuale Azure, ~170 us a 4K QD1)
#  nbd    = dispositivo nbd servito da nbd-server via TCP su 127.0.0.1, dati in tmpfs (RAM): "RAM di un altro server" senza il filo di rete
#  ram    = /dev/ram0 (brd), disco in RAM nel kernel: costo minimo del solo software di swap
#  nvmetcp= NVMe/TCP su 127.0.0.1 (target nel kernel, nvmet) sopra un brd: come nbd ma senza processo utente
#  zswap  = disco + zswap acceso (compressione in RAM, configurazione Linux esistente)
#  damon  = disco + DAMON_RECLAIM (configurazione Linux esistente)
SWAPMB=${SWAPMB:-4096}
log() { echo "[$(date -u +%T)] $*"; }

zswap_set() { [ -w /sys/module/zswap/parameters/enabled ] && echo "$1" > /sys/module/zswap/parameters/enabled; log "zswap enabled=$(cat /sys/module/zswap/parameters/enabled 2>/dev/null)"; }

swap_tutto_via() {
  swapoff -a 2>/dev/null
  nbd-client -d /dev/nbd0 >/dev/null 2>&1
  pkill -x nbd-server 2>/dev/null
  umount /mnt/nbdram 2>/dev/null
  if [ -n "${NVMEDEV:-}" ]; then nvme disconnect -n nqn.2026-12.pool:ram >/dev/null 2>&1; NVMEDEV=""; fi
  true
}

swap_su() {
  local b=$1
  swap_tutto_via
  zswap_set N
  case $b in
    disco|zswap|damon)
      [ -f /swapdisco ] || { fallocate -l ${SWAPMB}M /swapdisco && chmod 600 /swapdisco && mkswap /swapdisco >/dev/null; }
      swapon /swapdisco || return 1
      [ $b = zswap ] && zswap_set Y ;;
    nbd)
      modprobe nbd nbds_max=2 || return 1
      mkdir -p /mnt/nbdram && mount -t tmpfs -o size=$((SWAPMB+256))M tmpfs /mnt/nbdram || return 1
      truncate -s ${SWAPMB}M /mnt/nbdram/swap.img
      printf '[generic]\n  user = root\n  group = root\n  allowlist = true\n[swap]\n  exportname = /mnt/nbdram/swap.img\n  trim = true\n' > /etc/nbd-pool.conf
      nbd-server -C /etc/nbd-pool.conf || return 1
      sleep 1
      nbd-client 127.0.0.1 /dev/nbd0 -N swap -b 4096 || nbd-client 127.0.0.1 10809 /dev/nbd0 -N swap -b 4096 || return 1
      sleep 1; mkswap /dev/nbd0 >/dev/null && swapon /dev/nbd0 || return 1 ;;
    ram)
      [ -b /dev/ram0 ] || modprobe brd rd_nr=2 rd_size=$((SWAPMB*1024)) || return 1
      mkswap /dev/ram0 >/dev/null && swapon /dev/ram0 || return 1 ;;
    nvmetcp)
      [ -b /dev/ram1 ] || modprobe brd rd_nr=2 rd_size=$((SWAPMB*1024)) || return 1
      modprobe nvmet && modprobe nvmet-tcp && modprobe nvme-tcp || return 1
      local C=/sys/kernel/config/nvmet N=nqn.2026-12.pool:ram
      mountpoint -q /sys/kernel/config || mount -t configfs none /sys/kernel/config
      if [ ! -d $C/subsystems/$N ]; then
        mkdir $C/subsystems/$N && echo 1 > $C/subsystems/$N/attr_allow_any_host
        mkdir $C/subsystems/$N/namespaces/1 && echo /dev/ram1 > $C/subsystems/$N/namespaces/1/device_path && echo 1 > $C/subsystems/$N/namespaces/1/enable
        mkdir $C/ports/1 && echo 127.0.0.1 > $C/ports/1/addr_traddr && echo tcp > $C/ports/1/addr_trtype && echo 4420 > $C/ports/1/addr_trsvcid && echo ipv4 > $C/ports/1/addr_adrfam
        ln -s $C/subsystems/$N $C/ports/1/subsystems/$N || return 1
      fi
      local prima=$(ls /dev/nvme*n* 2>/dev/null)
      nvme connect -t tcp -a 127.0.0.1 -s 4420 -n $N || return 1
      sleep 2
      NVMEDEV=$(for d in $(ls /dev/nvme*n1 2>/dev/null); do echo "$prima" | grep -qx $d || echo $d; done | head -1)
      [ -b "$NVMEDEV" ] || return 1
      mkswap $NVMEDEV >/dev/null && swapon $NVMEDEV || return 1 ;;
    *) return 1 ;;
  esac
  log "swap attivo: $(swapon --show --noheadings | tr '\n' ' ')"
}

info_sistema() {
  echo "data: $(date -u)"; echo "runner: ${RUNNER_NAME:-} ${ImageOS:-} ${ImageVersion:-}"; uname -a
  echo "CPU: $(nproc) x $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2)"; free -m
  echo "THP: $(cat /sys/kernel/mm/transparent_hugepage/enabled) defrag: $(cat /sys/kernel/mm/transparent_hugepage/defrag)"
  echo "page-cluster: $(cat /proc/sys/vm/page-cluster) swappiness: $(cat /proc/sys/vm/swappiness)"
  for p in enabled compressor zpool max_pool_percent shrinker_enabled; do echo "zswap $p: $(cat /sys/module/zswap/parameters/$p 2>/dev/null)"; done
  echo "DAMON nel kernel: $(grep -E 'CONFIG_DAMON(_RECLAIM|_PADDR)?=' /boot/config-$(uname -r) 2>/dev/null | tr '\n' ' ') param: $(ls /sys/module/damon_reclaim/parameters 2>/dev/null | tr '\n' ' ')"
  swapon --show
}

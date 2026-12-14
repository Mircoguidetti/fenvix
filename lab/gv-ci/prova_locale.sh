#!/bin/bash
# Prova locale, solo con programmi gia' installati (niente download di codice di terzi).
# Confronta: nativo (questo container, che e' esso stesso una VM Firecracker: kernel *-fc)
#        contro gVisor runsc (systrap, rootless, rete spenta) lanciato nello stesso container.
# Carichi tipici della CI:
#   go_std   = compila la libreria standard di Go da zero (cache vuota): migliaia di file e processi
#   git      = git clone locale (senza hardlink) del repo fenvix: molti file piccoli
#   py       = compileall della libreria standard di Python (cache in cartella nuova)
#   forkexec = 2000 volte /bin/true (come DigitalOcean)
#   cpu      = ciclo di calcolo puro (controllo: deve costare uguale)
# Uso: prova_locale.sh <runsc> <ripetizioni>   Uscita: prova_locale.tsv
RUNSC=$1; N=${2:-3}; OUT=$(dirname $0)/prova_locale.tsv
W=/tmp/gvbench; mkdir -p $W
REPO=/home/user/fenvix
cat > $W/carichi.sh <<'IN'
#!/bin/bash
set -e
W=/tmp/gvbench; c=$1
case $c in
  go_std)   rm -rf $W/gocache && GOCACHE=$W/gocache GOFLAGS=-buildvcs=false HOME=/root /usr/local/go/bin/go build -a std ;;
  git)      rm -rf $W/clone && git clone -q --no-local /home/user/fenvix $W/clone ;;
  py)       rm -rf $W/pyc && PYTHONPYCACHEPREFIX=$W/pyc /usr/local/bin/python3 -m compileall -q -j 4 -f $(/usr/local/bin/python3 -c 'import sysconfig;print(sysconfig.get_paths()["stdlib"])') >/dev/null 2>&1 || true ;;
  forkexec) for i in $(seq 2000); do /bin/true; done ;;
  vuoto)    true ;;
  cpu)      /usr/local/bin/python3 -c 's=0
for i in range(30000000): s+=i' ;;
esac
IN
chmod +x $W/carichi.sh
[ -f $OUT ] || echo -e "carico\tmodo\tgiro\tsecondi\tdata_utc" > $OUT
for g in $(seq $N); do
  for c in vuoto go_std git py forkexec cpu; do
    for m in nativo gvisor; do
      t0=$(date +%s.%N)
      if [ $m = nativo ]; then $W/carichi.sh $c; else $RUNSC --rootless --network=none --platform=systrap do $W/carichi.sh $c; fi >/dev/null 2>&1 || echo "ERRORE $c $m" >&2
      t1=$(date +%s.%N)
      s=$(awk -v a=$t0 -v b=$t1 'BEGIN{printf "%.2f", b-a}')
      echo -e "$c\t$m\t$g\t$s\t$(date -u +%FT%TZ)" | tee -a $OUT
    done
  done
done

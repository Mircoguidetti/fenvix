#!/bin/bash
# Prova su questa macchina (gratis) di lancia.sh (solo la parte che prepara lo user-data) e di sulla_macchina.sh, senza
# AWS e senza FPGA: gli strumenti dell'SDK, lspci, setpci, sysctl, shutdown e poweroff sono finti; il programma di
# misura è quello vero (misura.c) contro la piattaforma finta (cl_tst.sv di AWS in Verilator, banco/); misura.c e
# piattaforma_vera.c si compilano davvero contro l'SDK di AWS al commit fissato (banco/prendi_aws.sh).
# Uso: bash aws/test_macchina.sh
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); F3=$(cd "$QUI/.." && pwd); RADICE=$(cd "$F3/../../.." && pwd)
AWSF=${FNX_AWS_FPGA:-/home/claude/ext/aws-fpga}
[ "$(git -C $AWSF rev-parse HEAD 2>/dev/null)" = c0671419010779e0ebcc136987ba2c8fd167b063 ] || { echo "manca aws-fpga al commit: bash banco/prendi_aws.sh"; exit 1; }
[ -f $AWSF/sdk/userspace/lib/libfpga_mgmt.a ] || { echo "manca l'SDK compilato: (cd $AWSF/sdk/userspace && ./mkall_fpga_mgmt_tools.sh)"; exit 1; }
P=$(bash $F3/banco/costruisci.sh /tmp/fnx-3a-macchina) || { echo "costruzione della finta fallita"; exit 1; }
T=$(mktemp -d); mkdir -p $T/bin $T/str; ok=1
for c in shutdown poweroff sysctl; do printf '#!/bin/sh\necho "STUB %s $*" >> %s/stub.log\n' $c $T > $T/bin/$c; chmod +x $T/bin/$c; done
printf '#!/bin/sh\necho f2.6xlarge\n' > $T/bin/curl; chmod +x $T/bin/curl
printf '#!/bin/sh\n[ -f %s/xdma_ok ] && echo "xdma 86016 0"\nexit 0\n' $T > $T/bin/lsmod; chmod +x $T/bin/lsmod
cat > $T/bin/lspci <<EOS
#!/bin/sh
echo "34:00.0 Memory controller: Amazon.com, Inc. Device f001"
[ -f $T/bm ] && echo "Control: I/O- Mem+ BusMaster+ SpecCycle-" || echo "Control: I/O- Mem+ BusMaster- SpecCycle-"
echo "NUMA node: 0"
EOS
printf '#!/bin/sh\necho "STUB setpci $*" >> %s/stub.log\n[ -f %s/setpci_inutile ] || touch %s/bm\n' $T $T $T > $T/bin/setpci
cat > $T/str/fpga-load-local-image <<EOS
#!/bin/bash
echo "STUB load \$*" >> $T/stub.log
[ -f $T/carica_fallisce ] && exit 1
while [ \$# -gt 0 ]; do [ "\$1" = -I ] && echo \$2 > $T/caricata; shift; done
rm -f $T/bm
EOS
printf '#!/bin/sh\nrm -f %s/caricata\n' $T > $T/str/fpga-clear-local-image
cat > $T/str/fpga-describe-local-image <<EOS
#!/bin/bash
A=\$(cat $T/caricata 2>/dev/null || echo "No AFI")
case "\$A" in agfi-09d63a981b83fa3ea) ID=0xf001; SH=0x10052623;; agfi-0925b211f5a81b071) ID=0xf002; SH=0x10212415;; *) ID=0x9048; SH=0x10052623;; esac
[ "\$A" = "No AFI" ] && S="cleared           1" || S="loaded            0"
printf 'Type  FpgaImageSlot  FpgaImageId             StatusName    StatusCode   ErrorName    ErrorCode   ShVersion\n'
printf 'AFI          0       %-22s  %s        ok               0       %s\n' "\$A" "\$S" \$SH
printf 'Type  FpgaImageSlot  VendorId    DeviceId    DBDF\nAFIDEVICE    0       0x1d0f      %s      0000:34:00.0\n' \$ID
EOS
chmod +x $T/bin/* $T/str/*
# programma di misura: il vero misura.c sulla finta, con i guasti comandati da file
cat > $T/misura.sh <<EOS
#!/bin/bash
echo "\$*" >> $T/argomenti.log
env | grep -E '^(FNX_CLI|PATH|LD_LIBRARY_PATH)=' > $T/env-misura.txt
[ -f $T/guasto_sempre ] && export FNX_GUASTO=slverr
case "\$*" in *M1*) [ -f $T/guasto_una ] && { rm $T/guasto_una; export FNX_GUASTO=slverr; };; esac   # il guasto tocca la chiamata PCIM
[ -f $T/xdma_ok ] || export FNX_SENZA_DMA=1
case "\$*" in *"--base 0x1100"*) export FNX_FINTA_SDE=1; unset FNX_GUASTO;; esac   # piano C1: la finta fa cl_sde, che risponde
[ -f $T/molti_errori ] && { echo "FNX|INIZIO_MISURA|finta"; for i in 1 2 3 4 5 6 7 8 9 10; do echo "FNX|ERRORE|prova \$i"; done; echo "FNX|FINE_MISURA|errori=10"; exit 1; }
FNX_GIRI_BARRIERA=2000 exec $P --campioni 20 "\$@"
EOS
printf '#!/bin/sh\necho "installato"\ntouch %s/xdma_ok\n' $T > $T/xdma.sh; chmod +x $T/misura.sh $T/xdma.sh
echo 8 > $T/huge
# 1. lancia.sh prepara lo user-data dai file del repository
OUT=$(FNX_SHA=0123456789abcdef FNX_LOCALE=$RADICE FNX_SOLO_USERDATA=1 FNX_CARTELLA=$T bash $QUI/lancia.sh)
echo "$OUT" | tail -2; UD=$(echo "$OUT" | sed -n 's/^solo user-data: //p')
grep -q '__[A-Z]*__' $UD && { echo "FALLITO: segnaposto rimasto"; exit 1; }
grep -q '^TETTO_MIN=120; DOPO_FINE_MIN=15; FNX_SHA=0123456789abcdef;' $UD || { echo "MANCA: tempi e commit nello user-data"; ok=0; }
ferma_freno() { for p in $(pgrep -f "sleep $1; poweroff -f"); do pkill -P $p; kill $p; done 2>/dev/null || true; }
gira() { # $1 = nome del caso; il resto = variabili in più
  local n=$1; shift; rm -rf $T/fnx; : > $T/stub.log; : > $T/argomenti.log; : > $T/con.txt; rm -f $T/caricata $T/bm $T/xdma_ok
  env "$@" FNX_CON=$T/con.txt FNX_DIR=$T/fnx FNX_SORGENTE=$F3/misura FNX_AWS_FPGA=$AWSF FNX_STRUMENTI=$T/str \
    FNX_MISURA=$T/misura.sh FNX_XDMA=$T/xdma.sh FNX_HUGE=$T/huge PATH=$T/bin:$PATH bash $UD
  cp $T/con.txt $T/con-$n.txt; }
c() { grep -qF -- "$2" $T/con-$1.txt || { echo "MANCA ($1): $2"; ok=0; }; }
no() { grep -qF -- "$2" $T/con-$1.txt && { echo "ERRATO ($1): c'è $2"; ok=0; }; }
s() { grep -qF -- "$2" $T/stub.log || { echo "MANCA ($1, comandi): $2"; ok=0; }; }
righe() { # la riga di controllo conta proprio le righe FNX della console
  local a v; a=$(sed -n 's/.*|righe=\([0-9]*\)|.*/\1/p' $T/con-$1.txt); v=$(grep -c '^FNX|' $T/con-$1.txt)
  [ "$a" = "$v" ] || { echo "ERRATO ($1): righe=$a ma la console ne ha $v"; ok=0; }; }
# caso 1: tutto bene; il bus master è spento dopo il caricamento -> setpci
gira normale
c normale 'FNX|INIZIO|'; c normale '|f2.6xlarge|commit=0123456789ab'; c normale 'FNX|M9|'; c normale 'FNX|file|4 file al commit, impronte giuste'
c normale 'FNX|immagine|agfi-09d63a981b83fa3ea|0000:34:00.0|numa=0|BusMaster-|0x10052623'; c normale 'FNX|bus_master|setpci 4.w=6|ora BusMaster+'
c normale 'FNX|pagine_grandi|8'; c normale 'FNX|M1|beat=1|'; c normale 'FNX|M3|in_volo=32|'; c normale 'FNX|FINE_MISURA|errori=0'
c normale 'FNX|xdma|codice=0|1_moduli'; c normale 'FNX|M7|h2c'; c normale 'FNX|FINE|'; c normale '|pcim=si|'; c normale '|errori=0'
no normale 'FNX|ERRORE'; no normale 'agfi-0925b211f5a81b071'; no normale 'FNX|riprova'; righe normale
s normale 'STUB shutdown -h +120'; s normale 'STUB shutdown -h +15'; s normale 'STUB setpci -s 0000:34:00.0 4.w=6'
s normale 'STUB sysctl -q vm.nr_hugepages=8'; s normale 'STUB load -S 0 -I agfi-09d63a981b83fa3ea -H'
grep -q 'STUB shutdown -c' $T/stub.log && { echo "ERRATO: il tetto viene annullato"; ok=0; }
[ "$(sed -n 1p $T/argomenti.log)" = "--solo M8,M6" ] && [ "$(sed -n 2p $T/argomenti.log)" = "--solo M5,M1,M2,M3,M4" ] && [ "$(sed -n 3p $T/argomenti.log)" = "--solo M7" ] \
  || { echo "ERRATO (normale): argomenti $(tr '\n' ';' < $T/argomenti.log)"; ok=0; }
[ -x $T/fnx/misura ] || { echo "MANCA: misura compilata contro l'SDK"; ok=0; }
[ $(grep -c '^FNX|' $T/con-normale.txt) -le 60 ] || { echo "ERRATO: più di 60 righe sulla console"; ok=0; }
pgrep -f "^bash -c sleep 7200; poweroff -f$" >/dev/null || { echo "MANCA: secondo freno a 7200 s"; ok=0; }
ferma_freno 7200
# caso 2: il primo tentativo PCIM fallisce (SLVERR) -> si ricarica l'immagine e si riprova, poi tutto bene
touch $T/guasto_una; gira riprova; ferma_freno 7200
c riprova 'FNX|riprova|tentativo 1 fallito'; c riprova '|pcim=si|'; no riprova 'agfi-0925b211f5a81b071'
[ $(grep -c 'STUB load -S 0 -I agfi-09d63a981b83fa3ea' $T/stub.log) = 3 ] || { echo "ERRATO (riprova): caricamenti $(grep -c 'STUB load' $T/stub.log) invece di 3"; ok=0; }
righe riprova
# caso 3: PCIM fallisce sempre -> M7 lo stesso, poi piano C1 con cl_sde
touch $T/guasto_sempre; gira c1; ferma_freno 7200; rm -f $T/guasto_sempre
c c1 'FNX|riprova|tentativo 2 fallito'; c c1 'FNX|immagine|agfi-0925b211f5a81b071|'; c c1 '|pcim=no|'; c c1 'FNX|M7|h2c'
grep -qx -- '--base 0x1100 --ocl 0x2000=0x8 --solo M5,M1,M2,M3,M4' $T/argomenti.log || { echo "MANCA (c1): argomenti di cl_sde"; ok=0; }
righe c1; c c1 'FNX|OCL|0x2000=0x8|riletto=0x8'; c c1 'FNX|M1|beat=64|'
# il conto a 8 FPGA dalla console del piano C1: M5 dalla chiamata C1, M8 e M6 dalla loro chiamata (non buttate)
O8=$(python3 $F3/conto/otto.py $T/con-c1.txt $F3/risultati/taratura.txt)
grep -q "^PCIM diretto: t_x(8) fra" <<<"$O8" && grep -q "^con l'host (BAR4" <<<"$O8" || { echo "ERRATO (c1): conto a 8 FPGA incompleto: $O8" | head -5; ok=0; }
 [ $(grep -c '^FNX|' $T/con-c1.txt) -le 80 ] || { echo "ERRATO (c1): $(grep -c '^FNX|' $T/con-c1.txt) righe sulla console"; ok=0; }
# caso 3b: una chiamata con molti errori -> sulla console al più 6 righe di errore per chiamata e una riga che dice quante altre
touch $T/molti_errori; gira errori; ferma_freno 7200; rm -f $T/molti_errori
c errori 'FNX|ERRORE|altre 4 righe di errore in misura.log'; righe errori
[ $(grep -c '^FNX|ERRORE|prova ' $T/con-errori.txt) = $((6 * $(grep -c . $T/argomenti.log))) ] || { echo "ERRATO (errori): non 6 righe per chiamata"; ok=0; }
# caso 4: un file arriva diverso dal commit -> si ferma prima di toccare la FPGA
mkdir -p $T/sorg; cp $F3/misura/* $T/sorg/; echo "// diverso" >> $T/sorg/misura.c
rm -rf $T/fnx; : > $T/stub.log; : > $T/con.txt
FNX_CON=$T/con.txt FNX_DIR=$T/fnx FNX_SORGENTE=$T/sorg FNX_AWS_FPGA=$AWSF FNX_STRUMENTI=$T/str FNX_MISURA=$T/misura.sh \
  FNX_XDMA=$T/xdma.sh FNX_HUGE=$T/huge PATH=$T/bin:$PATH bash $UD; cp $T/con.txt $T/con-file.txt; ferma_freno 7200
c file 'FNX|ERRORE|file misura.c mancante o diverso dal commit'; c file '|file|righe='; no file 'FNX|immagine'
grep -q 'STUB load' $T/stub.log && { echo "ERRATO (file): immagine caricata"; ok=0; }
s file 'STUB shutdown -h +15'; righe file
# caso 5: l'immagine non si carica -> errore, niente misure PCIM né C1 a vuoto
touch $T/carica_fallisce; gira carica; ferma_freno 7200; rm -f $T/carica_fallisce
c carica 'FNX|ERRORE|immagine agfi-09d63a981b83fa3ea non caricata'; c carica '|pcim=no|'; no carica 'FNX|INIZIO_MISURA'; righe carica
# caso 6: setpci non accende il bus master -> non si misura su quella immagine
touch $T/setpci_inutile; gira bm; ferma_freno 7200; rm -f $T/setpci_inutile
c bm 'FNX|bus_master|setpci 4.w=6|ora BusMaster-'; no bm 'FNX|INIZIO_MISURA|'; righe bm
# caso 7b: due nodi NUMA -> M1 e M2 di nuovo col buffer sull'altro nodo (numactl finto che registra e lancia)
mkdir -p $T/nodi/node0 $T/nodi/node1
printf '#!/bin/bash\necho "STUB numactl $1 $2" >> %s/stub.log\nshift 2\nexec "$@"\n' $T > $T/bin/numactl; chmod +x $T/bin/numactl
gira numa FNX_NODI=$T/nodi; ferma_freno 7200
c numa 'FNX|M9|altro_nodo|fpga sul nodo 0, buffer sul nodo 1'; c numa 'FNX|M1_ALTRO|beat=1|'; c numa 'FNX|M2_ALTRO|beat=64|'
s numa 'STUB numactl --cpunodebind=0 --membind=1'; righe numa
grep -qx -- '--solo M1,M2 --campioni 2000' $T/argomenti.log || { echo "MANCA (numa): argomenti"; ok=0; }
c normale 'FNX|M9|nodi=1|altro socket STIMATO'; rm -f $T/bin/numactl
# caso 7c: gli strumenti VERI dell'SDK (non installati) con il PATH e la libreria che mette sulla_macchina.sh: qui non
# c'è la FPGA, quindi devono rispondere "pci-device-missing" (codice 20), non "command not found" né "cannot open
# shared object"; si ferma prima di toccare la FPGA (FNX_SOLO_STRUMENTI)
uno() { local n=$1; shift; rm -rf $T/fnx; : > $T/stub.log; : > $T/con.txt
  env FNX_CON=$T/con.txt FNX_DIR=$T/fnx FNX_SORGENTE=$F3/misura FNX_AWS_FPGA=$AWSF FNX_MISURA=$T/misura.sh \
    FNX_XDMA=$T/xdma.sh FNX_HUGE=$T/huge PATH=$T/bin:$PATH "$@" bash $UD; cp $T/con.txt $T/con-$n.txt; ferma_freno 7200; }
uno veri FNX_STRUMENTI=$AWSF/sdk/userspace/fpga_mgmt_tools/src FNX_SOLO_STRUMENTI=1
c veri '|strumenti codice=20|Error: (20) pci-device-missing'; c veri '|solo_strumenti|'; no veri 'FNX|ERRORE'
# caso 7d: strumenti che non trovano fpga-local-cmd (com'era prima della correzione) -> ERRORE e fine, niente immagine
mkdir -p $T/rotti; printf '#!/bin/sh\necho "fpga-describe-local-image: line 18: fpga-local-cmd: command not found"\nexit 127\n' > $T/rotti/fpga-describe-local-image
chmod +x $T/rotti/*; uno rotti FNX_STRUMENTI=$T/rotti
c rotti 'FNX|ERRORE|strumenti SDK non utilizzabili'; c rotti '|strumenti|'; no rotti 'FNX|immagine'
# caso 7e: misura riceve FNX_CLI (contatori della shell) e il PATH con gli strumenti
grep -q "^FNX_CLI=$T/str/fpga-describe-local-image$" $T/env-misura.txt && grep -q "^PATH=$T/str:" $T/env-misura.txt \
  || { echo "MANCA: FNX_CLI o PATH per misura"; ok=0; }
# caso 7: il secondo freno chiama davvero poweroff -f allo scadere (qui dopo 1 s)
gira freno FNX_FRENO_S=1
for i in 1 2 3 4 5; do grep -q 'STUB poweroff -f' $T/stub.log && break; sleep 1; done
grep -q 'STUB poweroff -f' $T/stub.log || { echo "MANCA: secondo freno (poweroff -f)"; ok=0; }
[ $ok = 1 ] && echo "TEST MACCHINA: OK" || { echo "TEST MACCHINA: FALLITO"; tail -30 $T/con-normale.txt; exit 1; }
rm -rf $T

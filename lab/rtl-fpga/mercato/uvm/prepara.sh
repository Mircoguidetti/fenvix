#!/bin/bash
# Prepara la prova UVM (punto 5) in una cartella di lavoro FUORI dal repo, a 0 euro, con strumenti presi così come sono.
# Uso: bash prepara.sh /home/claude/uvmprova
# Scarica: OpenTitan (solo le cartelle servono, commit fisso), UVM 1.2, UVM 2020.3.1, uvm-verilator 2020.3.2, esempio Antmicro.
# Genera con regtool di OpenTitan (non modificato) i due file che FuseSoC produrrebbe: pacchetto RAL e asserzioni CSR della UART.
# Costruisce la lista dei file (uart_abs.f) con elenco_file.py (risolutore dei .core senza FuseSoC).
set -eu
unset CDPATH; QUI=$(cd "$(dirname "$0")" && pwd)
[ -n "${1:-}" ] || { echo "manca la cartella di lavoro"; exit 2; }
mkdir -p -- "$1"; W=$(cd -- "$1" && pwd); [ "$W" -ef "$1" ] || { echo "cartella di lavoro $1 non utilizzabile"; exit 2; }   # assoluta: finisce dentro uart_abs.f
case "$W" in *[!A-Za-z0-9/._+-]*) echo "la cartella di lavoro può contenere solo lettere, cifre e / . _ + -: $W"; exit 2;; esac
cd "$W"
prendi() { # cartella url commit [percorsi sparsi...]
  local d=$1 u=$2 c=$3; shift 3
  # già pronta solo se il checkout è finito (HEAD esiste); uno scaricamento interrotto si rifà da capo
  # si cancella solo uno scaricamento interrotto di questo script (git lo legge, nessun HEAD, origine = $u);
  # qualsiasi altra cosa non si tocca
  if [ -d "$d/.git" ]; then
    git -C "$d" rev-parse -q --verify HEAD >/dev/null && return 0
    git -C "$d" rev-parse --git-dir >/dev/null || { echo "git non legge $d: non lo tocco"; exit 2; }
    # e solo se l'origine è quella che mette questo script (config --get: remote get-url applicherebbe insteadOf)
    [ "$(git -C "$d" config --get remote.origin.url)" = "$u" ] || { echo "$d non viene da $u: non lo tocco"; exit 2; }
    rm -rf -- "$d"
  elif [ -e "$d" ]; then echo "$d esiste e non è uno scaricamento: non lo tocco"; exit 2; fi
  git init -q "$d"; git -C "$d" remote add origin "$u"
  if [ $# -gt 0 ]; then git -C "$d" sparse-checkout set "$@"; fi
  git -C "$d" fetch -q --depth 1 --filter=blob:none origin "$c"
  git -C "$d" checkout -q FETCH_HEAD
}
prendi ot https://github.com/lowRISC/opentitan 77efd231dc925f61f449cf517f8a46563731aba5 \
  hw/dv hw/formal hw/ip/csrng/rtl hw/ip/edn/rtl hw/ip/lc_ctrl/rtl hw/ip/otp_ctrl/rtl hw/ip/prim hw/ip/prim_generic \
  hw/ip/rv_dm/rtl hw/ip/tlul hw/ip/uart hw/lint hw/top_earlgrey/data hw/top_earlgrey/ip hw/top_earlgrey/rtl \
  hw/vendor/pulp_riscv_dbg util
prendi uvm12   https://github.com/gchinna/uvm-1.2 a3cb91138ffdf73e76cdc022905ab589247d0632
prendi uvmcore https://github.com/accellera-official/uvm-core 78c06547a2a0a29b3dc9dcafae62b75b2ff61544
prendi uvmv    https://github.com/chipsalliance/uvm-verilator 5d72b6618acfddece7f09382a032ccbc05862fdc
prendi ex      https://github.com/antmicro/verilator-uvm-example e2c9b49ab9a99298190dd1fb580bd59e2c0a7dd8

# Pacchetti Python con versione fissata, solo già compilati, in una cartella isolata
[ -x venvot/bin/python ] || python3 -m venv venvot
venvot/bin/pip install -q --only-binary :all: hjson==3.1.0 mako==1.3.10 mistletoe==0.9.0 pyyaml==6.0.2 \
  tabulate==0.9.0 semantic_version==2.10.0 systemrdl-compiler==1.32.1 peakrdl-systemrdl==1.0.1 pycryptodome==3.23.0

# File generati (in FuseSoC li fanno i "generator"; qui regtool di OpenTitan così com'è)
mkdir -p gen
( cd ot && ../venvot/bin/python util/regtool.py -s -t ../gen hw/ip/uart/data/uart.hjson \
  && ../venvot/bin/python util/regtool.py -f -t ../gen hw/ip/uart/data/uart.hjson )
ls gen/uart_ral_pkg.sv gen/uart_csr_assert_fpv.sv

# Lista dei file: risolutore + inserimento dei due file generati + percorsi assoluti
venvot/bin/python -I "$QUI/elenco_file.py" ot lowrisc:dv:uart_sim sim tool_verilator > uart.f
awk -v W="$W" '
  /^\+incdir\+/ {print "+incdir+" W "/" substr($0,9); ni=1; next}
  ni==1 {print "+incdir+" W "/gen"; ni=2}
  /uart_env_pkg.sv$/ {print W "/gen/uart_ral_pkg.sv"}
  {print W "/" $0}
  END {print W "/gen/uart_csr_assert_fpv.sv"}' uart.f > uart_abs.f
wc -l uart.f uart_abs.f

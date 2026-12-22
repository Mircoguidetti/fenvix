#!/bin/bash
# Fase 3, P10: prove gratis del test della simulazione con il kit AWS (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §6.3).
# 1. la traccia del repo è quella che fai_traccia.py rifà oggi (stessa CL, stesso programma);
# 2. il test chiama le funzioni di sh_dpi_tasks.svh con argomenti che esistono e guarda segnali che esistono in sh_bfm.sv
#    (kit AWS al commit c0671419, file controllati con sha256);
# 3. il test, con il banco finto tb_finto.sv (stesse firme, stessa gerarchia tb.card.fpga.sh, CL vera di fase 3), in
#    Verilator --timing: PASS con la traccia, anche con pause a caso sui canali (altri tempi), e FAIL con ognuna delle
#    tracce cambiate.
# Uso: bash test_kit.sh   (rc 0 = tutto passato). Variabile: FNX_AWS_HDK (clone del kit, predefinito /home/claude/ext/aws-fpga-hdk)
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
AWS=${FNX_AWS_HDK:-/home/claude/ext/aws-fpga-hdk}
source /home/claude/strumenti/ambiente.sh
case "$(verilator --version)" in "Verilator 5.054"*) ;; *) echo "ERRORE: serve Verilator 5.054" >&2; exit 1;; esac
[ "$(git -C "$AWS" rev-parse HEAD 2>/dev/null)" = c0671419010779e0ebcc136987ba2c8fd167b063 ] \
  || { echo "ERRORE: manca il kit AWS al commit c0671419 in $AWS" >&2; exit 1; }
(cd "$AWS" && sha256sum -c --quiet - <<SUM) || { echo "ERRORE: file del kit diversi da quelli letti" >&2; exit 1; }
1aa8c7e0a897234555ca3b8223f1b67b8aebc3d46ed780ec530354a6b24c7083  hdk/common/verif/include/common_base_test.svh
d400554f98e130dc34e9ba231b566b3a8fc12d6282a2e328e8fe4a2a8262c025  hdk/common/shell_stable/design/interfaces/cl_ports.vh
39383e5214df1dfd3b3cae2f786bcf627c399123f45e86ffe72953cca1703756  hdk/common/verif/models/fpga/fpga.sv
44d48b7b0b951d8eb1d6b41d04f66dc154439bf961f9a9662630fe64c508ae25  hdk/common/verif/models/fpga/card.sv
474e452027a1c737c2ad8d97ec1177718cdf3b828f9e319398ec1896594a89ff  hdk/common/verif/tb/sv/tb.sv
65e96e068e29e44f1c358881c5cf57ad8bde8480a35e9d5129152562f4ef46fd  hdk/common/verif/include/sh_dpi_tasks.svh
db5207a1cea9969368f64cc2d2963b5ed5d1aa2afe6a7b769640d470230a1ac5  hdk/common/verif/models/sh_bfm/sh_bfm.sv
SUM
PY=/home/claude/strumenti/venv/bin/python
T=$(mktemp -d /tmp/p10-test-kit.XXXX)
trap 'rm -rf "$T"' EXIT
ok=1

# 1. traccia rifatta uguale
$PY "$QUI/fai_traccia.py" --uscita "$T/rifatta.txt.gz" > "$T/fai.log" 2>&1 || { cat "$T/fai.log"; echo "FALLITO: fai_traccia.py"; exit 1; }
if cmp -s <(zcat "$QUI/traccia.txt.gz") <(zcat "$T/rifatta.txt.gz"); then echo "traccia: rifatta uguale a quella del repo"
else echo "FALLITO: la traccia rifatta è diversa da quella del repo"; ok=0; fi

# 2. firme e segnali del kit
$PY "$QUI/prova_test.py" firme "$AWS" "$QUI/fnx_cl_f2_base_test.sv" || ok=0

# 3. banco finto
SORG=$(cd "$QUI/../../banco" && $PY -c "import rtl_cl; print(' '.join(rtl_cl.SORGENTI_RTL))")
mkdir -p "$T/finto"
zcat "$QUI/traccia.txt.gz" > "$T/finto/traccia.txt"
verilator --binary --timing -j 4 -Wno-fatal -Wno-lint -Wno-style -Wno-TIMESCALEMOD --x-assign 0 --x-initial 0 \
  --Mdir "$T/finto/obj" --top-module tb -I"$AWS/hdk/common/verif/include" \
  -DFNX_TRACCIA="\"$T/finto/traccia.txt\"" -DFNX_AVANZAMENTO="\"$T/finto/avanzamento.txt\"" \
  $SORG "$QUI/tb_finto.sv" "$QUI/fnx_cl_f2_base_test.sv" -CFLAGS -O1 > "$T/verilator.log" 2>&1 \
  || { tail -40 "$T/verilator.log"; echo "FALLITO: compilazione del banco finto"; exit 1; }
# avvisi dal test: nessuno (quelli della CL sono del lint di P9)
if grep -E "^%(Warning|Error)" "$T/verilator.log" | grep -E "fnx_cl_f2_base_test.sv|tb_finto.sv" | grep -q .; then
  grep -E "^%(Warning|Error)" "$T/verilator.log" | grep -E "fnx_cl_f2_base_test.sv|tb_finto.sv"
  echo "FALLITO: avvisi di Verilator nel test o nel banco finto"; ok=0
else echo "lint: nessun avviso di Verilator nel test e nel banco finto"; fi
N=$(zcat "$QUI/traccia.txt.gz" | head -1 | awk '{print $3}')
for s in 0 7 12345; do
  (cd "$T/finto" && ./obj/Vtb +FNXF_SEME=$s +verilator+seed+$s > "sim-$s.log" 2>&1)
  F=$(grep '^FINE|' "$T/finto/avanzamento.txt"); echo "$F" > "$T/finto/fine-$s.txt"
  if grep -q '\*\*\* TEST PASSED \*\*\*' "$T/finto/sim-$s.log" && [[ "$F" == "FINE|errori=0|ops=$N/$N|protocollo=0|"* ]]; then
    echo "banco finto, seme $s: PASS, $F"
  else echo "FALLITO: banco finto, seme $s: $F"; tail -5 "$T/finto/sim-$s.log"; ok=0; fi
done
# con pause a caso i tempi devono cambiare, se no il seme non fa niente
T0=$(grep -o 'FINE|.*|t=[^|]*' "$T/finto/fine-0.txt" | sed 's/.*|t=//')
T7=$(grep -o 'FINE|.*|t=[^|]*' "$T/finto/fine-7.txt" | sed 's/.*|t=//')
[ "$T0" != "$T7" ] && echo "tempi diversi con le pause: seme 0 $T0, seme 7 $T7" || { echo "FALLITO: le pause non cambiano i tempi"; ok=0; }
$PY "$QUI/prova_test.py" alterazioni "$T/finto/obj/Vtb" "$T/finto/traccia.txt" "$T/finto" || ok=0

[ $ok = 1 ] && { echo "test_kit: PASSATO"; exit 0; } || { echo "test_kit: FALLITO"; exit 1; }

#!/bin/bash
# U5, proposta 2 della ricognizione (../RICOGNIZIONE.md): i tre banchi UVM pubblici con un chip vero, costruiti e fatti
# girare in Verilator 5.054 senza guscio, con il chip rotto apposta per vedere che il banco se ne accorge; poi i loro chip
# nel convertitore di N5 (n5-clock/fnxir2/converti2.py, usato da fuori) con tempo e memoria; per l'adder anche il
# traffico del banco UVM rigiocato nel modello FNX-IR v2 (rigioca_adder.py, con il guscio di prova di N5).
# Nessun file dei banchi viene cambiato: si passano variabili a make, una lista di file nostra (regfile, perché la sua
# lista nomina un file che nel repository non c'è) o si chiama verilator con le stesse opzioni senza la traccia FST
# (regfile: --trace-fst chiede lz4.h, che sulla macchina non c'è). I chip rotti sono copie in CARTELLA.
# Strumenti: lab/rtl-fpga/installa.sh già lanciato (Verilator 5.054, circt-verilog, z3 in venv/bin); python3.11 con la
# sua libpython (MMU); rete verso github.com e raw.githubusercontent.com.
# Tempo: circa 17 minuti (MMU: 2,5 min di costruzione l'una, due costruzioni; conversione della MMU 2-2,5 min e 3,9-4,3 GiB).
# Uso: bash rifai_banchi.sh CARTELLA_NUOVA
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
N5=$QUI/../../../n5-clock/fnxir2
W=$1
[ -e "$W" ] && { echo "$W esiste già: serve una cartella nuova"; exit 2; }
mkdir -p "$W"; W=$(cd "$W" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
export PATH=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin:$PATH   # z3 per randomize()
R=$W/risultato.txt
: > "$R"
scrivi() { echo "$*" | tee -a "$R"; }
prendi() { mkdir -p "$W/$1"; git -C "$W/$1" init -q; git -C "$W/$1" fetch -q --depth 1 "$2" "$3"; git -C "$W/$1" checkout -q FETCH_HEAD; }

prendi uvmvlt https://github.com/chipsalliance/uvm-verilator 5d72b6618acfddece7f09382a032ccbc05862fdc
prendi uvm12 https://github.com/gchinna/uvm-1.2 a3cb91138ffdf73e76cdc022905ab589247d0632
prendi regfile https://github.com/iamavolk/UVM_3.1_Testbench f6afd72589ca4fb7bcdc39d34edab8faf99dc748
prendi adder https://github.com/cheajguevara/Verilator_UVM 41aed9ff3f99de03dba6046ad0d961e4303bcb1c
prendi mmu https://github.com/tenstorrent/tt-riscv-mmu-tb b0847b7d0fc7680977fcf64699926adcfe10f7cb
# sottomoduli della MMU ai commit registrati nel repository del banco (git ls-tree HEAD external rtl)
prendi mmu/rtl/openc910 https://github.com/akumartt/openc910 f3bbd357013f4eec5c302087565f21f51d4489f4
prendi mmu/external/tt-whisper-mmu https://github.com/tenstorrent/tt-whisper-mmu ad5ce96d23e86f92353129f5938ab741319e4698
prendi mmu/external/tt-whisper-mmu/whisper https://github.com/tenstorrent/whisper 934df59aee2a2296e014738303e50cf678d0fa4c
prendi mmu/external/mem-manager https://github.com/tenstorrent/mem-manager 585efffd1a79f43388339c193cdae420f32acad4
prendi mmu/external/riescue https://github.com/tenstorrent/riescue c78c55ed0e879ce3b4b297c153e02731ba70c46a
for s in rtl/openc910 external/tt-whisper-mmu external/mem-manager external/riescue; do
  atteso=$(git -C "$W/mmu" ls-tree HEAD "$s" | awk '{print $3}')
  [ "$atteso" = "$(git -C "$W/mmu/$s" rev-parse HEAD)" ] || { echo "sottomodulo $s non al commit registrato"; exit 1; }
done
atteso=$(git -C "$W/mmu/external/tt-whisper-mmu" ls-tree HEAD whisper | awk '{print $3}')
[ "$atteso" = "$(git -C "$W/mmu/external/tt-whisper-mmu/whisper" rev-parse HEAD)" ] || { echo "whisper non al commit"; exit 1; }

# --- regfile (iamavolk) ---
U=$W/uvmvlt/src
cd "$W/regfile"
printf 'tb/tb_pkg.sv\ntb/tb_top.sv\ntb/regfile.sv\ntb/regfile_if.sv\n' > "$W/regfile.f"   # tb_extras_pkg.sv non c'è
verilator -j 0 -CFLAGS -O0 -Wno-fatal -Wno-lint --Mdir .obj_dir --binary --build-jobs 4 --quiet-stats --quiet-build \
  --timescale 1ns/1ps --timing --top-module tb_top +incdir+$U +incdir+$PWD/tb +define+UVM_NO_DPI \
  +define+UVM_REPORT_DISABLE_FILE_LINE $U/uvm_pkg.sv -f "$W/regfile.f" > "$W/regfile-build.log" 2>&1
for t in reg_test reg_write_only_test; do
  ok=0; m=0; sk=0
  for s in $(seq 1 20); do
    L=$W/regfile-$t-$s.log
    ./.obj_dir/Vtb_top +UVM_TESTNAME=$t +verilator+quiet +verilator+seed+$s +UVM_VERBOSITY=UVM_HIGH > "$L" 2>&1 || true
    grep -qE "UVM_ERROR : +0$" "$L" && grep -qE "UVM_FATAL : +0$" "$L" && ok=$((ok + 1))
    m=$((m + $(grep -c "matched:" "$L" || true))); sk=$((sk + $(grep -c "skipping check" "$L" || true)))
  done
  scrivi "regfile $t: 20 semi, $ok con UVM_ERROR 0 e UVM_FATAL 0; letture controllate $m, saltate (lette prima di una scrittura) $sk"
done
cd "$W"
python3 -I "$QUI/memoria.py" python3 -I "$N5/converti2.py" verilog --top regfile_porte regfile/tb/regfile_if.sv \
  regfile/tb/regfile.sv "$QUI/regfile_porte.sv" --clock clk=2 -o "$W/regfile.fnx2" > "$W/conv-regfile.log" 2>&1 || true
scrivi "regfile nel convertitore di N5: $(head -c 300 "$W/conv-regfile.log" | tr '\n' ' ')"
scrivi "  $(grep MEMORIA "$W/conv-regfile.log")"
python3 -I "$QUI/memoria.py" python3 -I "$N5/converti2.py" verilog --top regfile_riscritto "$QUI/regfile_riscritto.sv" \
  --clock clk=2 -o "$W/regfile_riscritto.fnx2" > "$W/conv-regfile-riscritto.log" 2>&1 || true
scrivi "regfile riscritto da noi (prova, non il chip del cliente): $(head -c 300 "$W/conv-regfile-riscritto.log" | tr '\n' ' ')"

# --- adder (cheajguevara) ---
cd "$W/adder"
make compile UVM_HOME=$U VERILATOR=verilator > "$W/adder-build.log" 2>&1
for s in 1 2 3; do
  L=$W/adder-$s.log
  ./obj_dir/Vtb_top +UVM_TESTNAME=adder_test +verilator+seed+$s > "$L" 2>&1 || true
  scrivi "adder seme $s: $(grep -E 'UVM_ERROR :|UVM_FATAL :' "$L" | tr -s ' ' | tr '\n' ' ') PASS $(grep -c 'PASS:' "$L" || true) FAIL $(grep -c 'FAIL:' "$L" || true)"
done
cd "$W"
python3 -I "$QUI/memoria.py" python3 -I "$N5/converti2.py" verilog --top adder adder/rtl/adder.sv --clock clk=2 \
  -o "$W/adder.fnx2" > "$W/conv-adder.log" 2>&1
scrivi "adder nel convertitore di N5: $(grep -v MEMORIA "$W/conv-adder.log" | head -c 300 | tr '\n' ' ')"
scrivi "  $(grep MEMORIA "$W/conv-adder.log")"
scrivi "adder, traffico del banco UVM rigiocato nel modello: $(python3 -I "$QUI/rigioca_adder.py" "$W/adder" "$U" "$W/rig-adder" | tr '\n' ' ')"
scrivi "adder rotto (sum + 1 nel chip del banco, modello dal chip giusto): $(python3 -I "$QUI/rigioca_adder.py" "$W/adder" "$U" "$W/rig-adder-rotto" rotto | tr '\n' ' ' || true)"

# --- MMU di C910 (Tenstorrent) ---
python3.11 -m venv "$W/py311"
"$W/py311/bin/pip" install -q --only-binary :all: astor==0.8.1 intervaltree==3.2.1 pybind11==3.1.0 pysv==0.3.1 \
  sortedcontainers==2.4.0 z3-solver==5.5.0.0
mkdir -p "$W/lz4inc" "$W/libs"
for f in lz4.h lz4frame.h lz4hc.h; do curl -fsSL -o "$W/lz4inc/$f" "https://raw.githubusercontent.com/lz4/lz4/v1.9.4/lib/$f"; done
sha256sum -c - <<EOF
c1614ecf7ada7b0be1acb560d4239595f96fbb7aa6a79a7c40cb358753830be6  $W/lz4inc/lz4.h
47501e4925d60c0f87c7bfc68c8b9e0e4d942eea786e35d2c5bfbf5e9deab561  $W/lz4inc/lz4frame.h
6bc1efeb79571807da2ca084809de1760e0cd87064e40eccf9624d95088dce7d  $W/lz4inc/lz4hc.h
EOF
ln -s /usr/lib/x86_64-linux-gnu/liblz4.so.1 "$W/libs/liblz4.so"   # la libreria c'è, manca solo il nome per il linker
V=(SIM=verilator VERILATOR_UVM=1 UVM_ROOT=$W/uvm12 VLT_PY=$W/py311/bin/python PYBIN_DIR=$W/py311/bin
   VERILATOR=$(command -v verilator) PY_INC=/usr/include/python3.11 PY_SHLIB=/usr/lib/x86_64-linux-gnu/libpython3.11.so.1.0
   VERILATOR_SOLVER=$W/py311/bin/z3)
C=(VERILATOR_JOBS=4 "CXX=g++ -I$W/lz4inc" "VLT_LDFLAGS_OVERRIDE=-LDFLAGS -L$W/libs")
cp -r "$W/mmu" "$W/mmu_rotto"   # copia prima di costruire: il chip rotto ha un bit della PA dell'IFU invertito
F=$W/mmu_rotto/rtl/openc910/C910_RTL_FACTORY/gen_rtl/mmu/rtl/ct_mmu_iutlb.v
grep -c "^assign mmu_ifu_pa\[PPN_WIDTH-1:0\] = iutlb_pa_aft_bypass\[PPN_WIDTH-1:0\];" "$F" | grep -qx 1
sed -i 's/^assign mmu_ifu_pa\[PPN_WIDTH-1:0\] = iutlb_pa_aft_bypass\[PPN_WIDTH-1:0\];/assign mmu_ifu_pa[PPN_WIDTH-1:0] = iutlb_pa_aft_bypass[PPN_WIDTH-1:0] ^ 1;/' "$F"
cd "$W/mmu"
make compile "${V[@]}" "${C[@]}" > "$W/mmu-build.log" 2>&1
for t in mmu_base_test mmu_ifu_test mmu_lsu_test mmu_ifu_lsu_test mmu_tlb_inv_test; do
  make run-only "${V[@]}" TEST=$t > "$W/mmu-$t.log" 2>&1 || true
  scrivi "mmu $t: $(grep -E '^RUN (PASS|FAIL)' "$W/mmu-$t.log" | head -1); $(grep -o 'SB summary: .*' "$W/mmu-$t.log" | tail -1)"
done
cd "$W/mmu_rotto"
make compile "${V[@]}" "${C[@]}" > "$W/mmu-rotto-build.log" 2>&1
make run-only "${V[@]}" TEST=mmu_ifu_test > "$W/mmu-rotto-ifu.log" 2>&1 || true
scrivi "mmu rotta, mmu_ifu_test: $(grep -E '^RUN (PASS|FAIL)' "$W/mmu-rotto-ifu.log" | head -1); $(grep -o 'SB summary: .*' "$W/mmu-rotto-ifu.log" | tail -1)"
# chip della MMU nel convertitore: i file del chip della lista del banco (prima di "// Testbench") in un file solo,
# nello stesso ordine, perché le definizioni di cpu_cfig.h servono a tutti i file (Verilator li legge come un'unità)
cd "$W/mmu"
sed '/\/\/ Testbench/,$d' filelist.f | grep -v '^//\|^+\|^ *$' > "$W/mmu_rtl.txt"
for f in $(cat "$W/mmu_rtl.txt"); do cat "$f"; echo; done > "$W/mmu_unico.v"
python3 -I "$QUI/memoria.py" python3 -I "$N5/converti2.py" verilog --top ct_mmu_top "$W/mmu_unico.v" \
  --clock forever_cpuclk=2 -o "$W/mmu.fnx2" > "$W/conv-mmu.log" 2>&1 || true
scrivi "mmu nel convertitore di N5 ($(wc -l < "$W/mmu_rtl.txt") file, $(wc -l < "$W/mmu_unico.v") righe): $(grep -v MEMORIA "$W/conv-mmu.log" | head -c 400 | tr '\n' ' ')"
scrivi "  $(grep MEMORIA "$W/conv-mmu.log")"
echo "fine: $R"

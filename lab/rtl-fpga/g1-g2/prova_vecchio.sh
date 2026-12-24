#!/bin/bash
# G1, prova delle porte come sono scritte nel sorgente (revisori dei giri 2 e 3).
# 1) chip/vecchio.v, porte alla vecchia maniera (anche con il segno solo in `reg signed`), intervalli crescenti e
#    spostati, valore iniziale; banco/tb_vecchio.sv scrive uscite e bit letti con il nome gerarchico al tempo 0, al
#    tempo 1 e a ogni discesa del clock. rtl = chip in Verilator; gus = guscio generato; intervalli = guscio dello
#    stesso FNX-IR con --nessun-segno (intervalli [w-1:0] e niente segno, il guscio di prima); senza-inizio = guscio
#    generato a cui si toglie il valore iniziale dalla dichiarazione delle uscite (com'era prima del giro 2).
#    gus deve dare la stessa traccia di rtl; intervalli una traccia diversa (se no il banco non vede gli intervalli);
#    senza-inizio si deve fermare al tempo 0 (le uscite non valgono il valore iniziale del registro).
# 2) chip/tipi.v, porte con un tipo con nome (typedef in un package, typedef di typedef, enum, parametro di tipo,
#    typedef signed, [0:0]); banco/tb_tipi.sv. gus uguale a rtl. Il guscio intervalli con il banco intero non si deve
#    costruire (legge dut.q1[0] e q1 non ha [0:0]); con il banco senza dut.q1[0] (+define+SENZA_Q1) deve dare una
#    traccia diversa dal chip con lo stesso banco (rtl-senza-q1).
# 3) banco/tb_scrivi.sv scrive da fuori l'uscita q di vecchio: rtl va avanti da 0x40, gus deve fermarsi con il
#    messaggio "scritta da fuori".
# 4) chip/pos.v con banco/tb_pos.sv, che collega le porte per posizione (ordine clk, q, d, k, e): gus uguale a rtl;
#    il guscio senza sorgente (--nessun-segno, porte in ordine clock, ingressi, uscite) diverso. Con +define+SCRIVI_K il
#    banco forza da fuori l'uscita k, che nel chip è un registro e nel FNX-IR una costante: rtl va avanti, gus si ferma.
# 5) banco/tb_scrivi.sv con +define+TEMPO0 scrive l'uscita q al tempo 0: rtl va avanti da 0x40, gus si deve fermare.
# 6) chip/bl.v, uscita scritta con `=` in un always con il fronte, con banco/tb_bl.sv (q[0] fa da clock a un'altra
#    istanza e a un processo del banco): gus uguale a rtl; il guscio senza sorgente (--nessun-segno: non sa che q cambia
#    con `=`, la scrive con `<=`) diverso. Lo stesso banco con tre varianti del chip (modulo bl): bl_corpo e bl_sempre
#    (fronte nel corpo del blocco: `always begin @(posedge clk); ...` e `initial forever @(posedge clk) ...`) devono
#    essere viste come `=`, bl_ombra (variabile locale con il nome della porta, la porta con `<=`) no; gus uguale a rtl.
#    Anche bl_funzione (q scritta dall'argomento output di una funzione) e bl_xref (q scritta con il nome gerarchico
#    `bl.q`) devono essere viste come `=`.
# 7) chip/ar.v (reset asincrono su un registro interno) e chip/ar_xref.v (lo stesso con `ar.clk`, `ar.rst`): genera.py si
#    deve fermare con il messaggio "più di un fronte".
# 8) chip/mem_fuori.v (scrittura in memoria con un indice più largo, avviso H6 del convertitore) e chip/sva.sv
#    (asserzione concorrente scartata dal convertitore): genera.py si deve fermare con il messaggio "il convertitore ha
#    accettato"; mem_fuori con --accetta-rapporto si ferma lo stesso al confronto a ingressi a caso (la differenza c'è
#    davvero), con anche --senza-confronto fa il guscio e scrive l'avviso nel resoconto e nel modulo.
# 10) chip/tagliato.v (indice già tagliato nell'albero di Verilator): solo il confronto con Verilator a ingressi a caso
#    lo prende, genera.py si deve fermare; chip/caso_pieno.v (`(* full_case *)`, che il simulatore ignora): genera.py
#    toglie l'attributo prima del convertitore e non si ferma (giro 15); bl_corpo senza --senza-confronto
#    si deve fermare perché il Verilator del confronto non si costruisce. chip/reset_ni.v (reset attivo basso `rst_ni`,
#    il guasto solo dopo 15 cicli fuori dal reset): si deve fermare nella corsa "reset attivi bassi"; chip/generato.v
#    (registri in un generate, nomi che la fase 1 non traduce): non si ferma, confronto solo sulle uscite.
#    chip/reset_axi.v (`aresetn` attivo basso e `sw_rst` attivo alto): si deve fermare nella corsa con quei due versi.
#    chip/reset_lungo.v (come reset_ni, ma il guasto solo dopo 300 cicli fuori dal reset): si deve fermare nella corsa
#    "reset attivi bassi, reset rari solo nel primo quarto". chip/reset_quattro.v (4 reset, tre attivi bassi e uno
#    alto): si deve fermare nella corsa con quei versi. chip/scala.v (`timescale e `define nel file del chip) con
#    banco/tb_scala.sv compilato dopo, senza `timescale suo: il guscio deve dare la stessa riga del chip.
#    chip/timer.v (si aggiorna ogni 300 cicli fuori dal reset) e chip/trappola.v (un processore in miniatura che va in
#    trap con un'istruzione a caso fino al reset): si devono fermare tutti e due. chip/registro_fisso.v (full_case dietro
#    un indirizzo fisso a 32 bit) con banco/tb_registro.sv, chip/unita.sv (`timeunit` fuori dal modulo) con
#    banco/tb_unita.sv e chip/spinta.v (`unconnected_drive pull1`) con banco/tb_spinta.sv: chip e guscio, compilati
#    prima del banco, devono dare le stesse righe (giro 15). Lo stesso chip/stella_spazio.v (`always @(* )` con uno
#    spazio, poi un full_case) con banco/tb_stella_spazio.sv e chip/unita_dentro.sv (`timeunit` dentro il modulo) con
#    banco/tb_unita.sv; chip/attributo_include/attributo_include.v (full_case solo da un include): nel giro 16 genera.py
#    si doveva fermare, dalla revisione da capo passa (sotto). chip/attributo_tre.v (`(* keep, parallel_case, full_case = 1 *)`) con banco/tb_registro.sv:
#    "2 tolti" e le righe del chip; chip/unico_tutti.sv (`unique case` con tutti i valori, senza `default`): genera.py
#    non si ferma (giro 17). chip/macro_banco.v (`timescale e una macro del banco scelti con `ifdef LUNGO) con
#    banco/tb_macro_banco.sv: senza +define+ le righe del chip; con +define+LUNGO il chip fa 20 cicli e il guscio pure
#    (giro 18; dal giro 35 il guscio ripete l'`ifdef del chip). chip/macro_verilator.v (`ifdef VERILATOR) con
#    banco/tb_macro_verilator.sv: il guscio prende il ramo di Verilator, "q 41"; chip/macro_header/macro_header.v (la
#    macro la definisce il suo header, incluso anche da banco/tb_macro_header.sv compilato prima): il guscio non si
#    deve fermare e deve dare la riga del chip (giro 19). chip/macro_serie.v (valore di serie `ifndef PASSO) e
#    chip/macro_dentro.v (`ifdef USA_DSP dentro `ifdef FPGA) con i loro banchi: senza define le righe del chip; con
#    +define+PASSO=8'h05, e con +define+FPGA +define+USA_DSP, il chip cambia e il guscio non si deve costruire (giro 20).
#    chip/macro_corpo.v (`ifdef GRANDE dentro il corpo di un `define) con +define+GRANDE, e chip/macro_header con
#    banco/prima_macro_header_tolta.sv compilato prima (include l'header e toglie MH_VELOCE): il chip cambia e il guscio
#    non si deve costruire (giro 21). chip/macro_tolta.v (`undef alla fine) dopo banco/prima_macro_tolta.sv, con
#    banco/tb_macro_tolta.sv: chip e guscio devono dare "MT_PIU non definita" (giro 22).
#    Revisione da capo (23/12): chip/attributo_include ora passa ("2 tolti", il full_case dell'include si vede nel testo
#    unico di Verilator); chip/ordine/ (macro di def.v provata in ordine.v), chip/precisione.v e chip/precisione_due/
#    (sotto-modulo con una precisione più fine) e chip/separati/ (header dato con -I) con i loro banchi: chip e guscio
#    devono dare la stessa riga; chip/separati senza -I: genera.py si deve fermare. Giro 23 (stato del tempo misurato
#    con le sonde): chip/precisione_dentro.sv (`timeprecision` più fine in un sotto-modulo), chip/tempo_coda.v
#    (`timescale in fondo), chip/tempo_defs/ (file di `define con un suo `timescale), chip/tempo_resetall.v, chip/parole.v
#    (`begin_keywords), chip/cartella_lavoro/ (include cercato nella cartella di lavoro, genera.py e banco chiamati da
#    lì) e chip/serie_header/ senza define: chip e guscio devono dare la stessa riga; chip/serie_header con
#    +define+PASSO=8'h05: il chip cambia e il guscio non si deve costruire. Giri 24-25: chip/eredita/ e
#    chip/guardia_provata/ con e senza il loro file prima, chip/undefineall.v senza e con +define+VELOCE,
#    chip/undefineall_coda.v, chip/undefineall_ramo.v, chip/undefineall_macro.v e chip/resetall_spinta.v con il loro file
#    prima, chip/verilator_timing.v da solo: le righe del chip o il guscio fermato; chip/macro_parametro.v, chip/macro_incollata.v e chip/include_mancante.v: genera.py si
#    deve fermare.
#    Round 26 (bench macros measured with the Verilator preprocessor): chip/macro_name_next_line.v,
#    chip/macro_name_from_macro.v, chip/comment_backslash_param.v and chip/directive_in_string.v with +define+ of the
#    macro they test, chip/guard_untaken/ with the header read before: the chip changes and the wrapper must not build;
#    chip/guard_around_include/ with the header read before, chip/undef_in_macro.v after a file that defines TB_LUNGO,
#    chip/endmodule_same_line.v and chip/comment_backslash_macro.v: chip and wrapper must give the same line;
#    chip/guard_around_include/ with +define+X_PASSO=8'd5 (a command-line define wins over the chip's own `define in
#    Verilator): the chip changes and the wrapper must not build. chip/header_untaken_branch/ with +define+HH_A
#    +define+HH_B (HH_B tested only in a header read when HH_A is defined): the chip changes and the wrapper must not
#    build; without defines both give the same line.
#    Round 27: chip/guard_other_header/ and chip/guard_tested_next_line/ with their file before (it includes a header
#    whose guard the chip tests), chip/three_names.v with +define+NA +define+NB, chip/pasted_name.v with +define+VELOCE,
#    chip/redefined_at_end.v with +define+PASSO=8'd2, 
#    chip/verilator_macro.v with +define+SV_COV_OK=2: the chip changes and the wrapper must not build; the same chips
#    without them, chip/line_macro.v, chip/protect_comment/, chip/undef_last_file/ and chip/two_files_redefine/: chip
#    and wrapper must give the same line. chip/define_value_at_end.v (also with +define+SEL=VERILATOR)
#    and chip/state_after_chip.v (also after a file that defines TB_LUNGO): the same line.
#    Round 28: chip/unit_import.sv, chip/unit_localparam.sv (declarations outside the modules) and
#    chip/macro_call_ifdef.v (`ifdef on a macro call): genera.py must stop. chip/verilator_timing_name.v with
#    --no-timing, chip/verilator_name.v with -UVERILATOR, chip/verilator_macro_value.v with +define+SV_COV_OK=8'd5: the chip
#    changes and the wrapper must not build; the same chips without them, chip/define_after_chip.v (also after a file
#    that defines TB_LUNGO), chip/define_in_body.v, chip/directive_after_endmodule.v, chip/unused_macro_left.v (also
#    after its file before), chip/macro_body_define.v and chip/module_name_clash.v: chip and wrapper must give the
#    same line; chip/module_name_clash.v after a bench file with its own module inc8: the chip changes and the wrapper
#    must not build.
#    Round 29: chip/unit_import_sameline.sv (a declaration after a directive on one line) and
#    chip/indirect_call_ifdef.v (`ifdef on a macro call through another macro): genera.py must stop.
#    chip/comment_body_define.v, chip/undef_body_line.v (also after a file that defines TB_N), chip/end_label.v,
#    chip/escaped_sub.v, chip/body_empty_last_line.v, chip/package_import.sv (benches that import the chip package)
#    and chip/tipi.v with a bench that uses its package: chip and wrapper must give the same line.
#    chip/clock_glitch.v (two rising edges in one time step): the wrapper must stop while running.
#    chip/guard_bench_value/ (found by fuzz_env.py): after a bench file that defines the header's guard with its own
#    value the chip keeps that value, and the wrapper too.
#    Round 30: chip/package_timescale/ (a package with its own `timescale and a task with a delay),
#    chip/end_label_directive.v and chip/comment_directive.v (a directive after `endmodule : name` or after a
#    comment), chip/hierarchy.v with a bind with no connection into its sub-modules (same %m paths), chip/bind_sub.v
#    with a bind with no connection, chip/generate_else_if.v (generate if / else if), chip/top_parameter.v with the same parameter value: chip and wrapper must give
#    the same lines. chip/bind_inner.v and chip/bind_sub.v with a bind connected to an inner name,
#    chip/hierarchy.v with a hierarchical read and chip/top_parameter.v with another value (-Wno-PINNOTFOUND): the
#    wrapper must not build.
#    Before round 31: chip/enum_port.sv (ports with an enum type of a package; .name(), %p and $typename read on the
#    DUT's ports): chip and wrapper must give the same line.
#    Round 31: chip/bind_package_names.sv (a bench bind that uses names the chip imports from a package),
#    chip/tree_order.sv (instance arrays and loops up, down and with a step, bind with no connection),
#    chip/enum_parameter.sv (enum and signed parameters, enum outputs left at X with --senza), chip/type_parameter.sv
#    (type parameters, also with the same types given by the bench) and chip/sub_versions.v (versions of a sub-module
#    with other widths or instances): chip and wrapper must give the same lines, all of them. chip/bind_own_names.sv
#    with a bind that uses an enum literal, one from a range, one of an enum without a name, a type, a `let`, a
#    function, a name in a generate block, and chip/type_parameter.sv with another type: the wrapper must not build.
#    chip/stops/: genera.py must stop on a reserved name, a string parameter and a real value.
#    Round 32: chip/packed_parameter.sv (packed, ascending, unsigned and struct parameters read by the bench),
#    chip/escaped_import.sv (an escaped name with // before an import) and chip/keyword_name.v (Verilog 2001 with a
#    signal `import`): the same lines. chip/shared_names.sv (a signal with the name of an instance of another module,
#    the second name of a `localparam type`, an enum in one, an array of enums, a function that returns a package type, a
#    type that hides one of an imported package)
#    with a bind that uses each name, chip/packed_parameter.sv with `.K(2.0)`, chip/keyword_name.v with a bind on
#    `\import `: the wrapper must not build. chip/stops/type_parameter_struct.sv: genera.py must stop. The wrappers of
#    tree_order, bind_package_names and enum_parameter give no warning of their own with -Wall.
#    Rounds 33 and 34: see the comment in each chip; the cases of round 35 are in prova_casi.sh. Since round 35 the wrapper
#    repeats the chip's directives (directives.py): it stops with FNX_GUSCIO_FERMO_macro_X_not_the_one_of_the_chip where
#    a macro gives the chip another text, FNX_GUSCIO_FERMO_la_macro_X_... where a bench macro selects another branch.
# 9) chip/bit_fuori.v (bit di un vettore letto e scritto con un indice che può uscire) e chip/unico.sv (`unique case`):
#    il convertitore non dice niente, genera.py si deve fermare lo stesso (dall'albero di Verilator). chip/bit_dentro.v
#    (indici variabili che non possono uscire) con banco/tb_bit.sv: genera.py non si ferma, gus uguale a rtl.
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/prova_vecchio.txt.
# Uso: bash prova_vecchio.sh LAVORO [CICLI]
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
CICLI=${2:-3000}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
J=$(nproc)
# The independent cases of the long lists below run J at a time, one job each. A case that sets rc_* variables writes
# them to a file, and `wait_pool` reads them back. FNX_POOL=1 runs one case at a time, as before.
POOL=${FNX_POOL:-$J}
PJ=$(( POOL > 1 ? 1 : J ))     # verilator -j inside a pool job
mkdir -p "$LAV/rc"; rm -f "$LAV"/rc/*
# a check must never read the log of an earlier run in the same folder (state review of round 31)
rm -f "$LAV"/corsa-*.log "$LAV"/costruisci-*.log "$LAV"/genera-*.log "$LAV"/traccia-*.txt
rm -rf "$LAV"/gen-* "$LAV"/obj-*
pool() {  # pool COMMAND...: run it in the background when one of the POOL places is free
  while [ "$(jobs -rp | wc -l)" -ge "$POOL" ]; do wait -n || true; done
  "$@" &
}
wait_pool() {
  wait
  if compgen -G "$LAV/rc/failed-*" > /dev/null; then
    for f in "$LAV"/rc/failed-*; do echo "genera.py failed: ${f##*/failed-}"; cat "$LAV/genera-${f##*/failed-}.log"; done
    exit 1
  fi
  local f
  for f in "$LAV"/rc/*.sh; do [ -f "$f" ] && source "$f"; done
}
gen_job() {  # gen_job NAME RC-VARIABLE ARGUMENTS...: genera.py; with "-" it must succeed
  local n=$1 v=$2 r; shift 2
  "$PY" -I "$QUI/genera.py" "$@" > "$LAV/genera-$n.log" 2>&1; r=$?
  if [ "$v" != - ]; then echo "$v=$r" > "$LAV/rc/gen-$n.sh"; elif [ $r -ne 0 ]; then touch "$LAV/rc/failed-$n"; fi
}
gen_ok() {  # gen_ok NAME TOP FILES...: genera.py must succeed
  local n=$1 t=$2; shift 2
  "$PY" -I "$QUI/genera.py" --top "$t" --verilog "$@" -o "$LAV/gen-$n" > "$LAV/genera-$n.log" 2>&1 || touch "$LAV/rc/failed-$n"
}
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J --x-initial 0 --x-assign 0 --top-module tb"
esito=0
gen_two() {  # the wrapper of a chip, then the one without the source from the same FNX-IR
  gen_job "$1" - --top "$1" --verilog "$QUI/chip/$1.v" -o "$LAV/gen-$1"
  gen_job "$1-intervalli" - --top "$1" --fnx "$LAV/gen-$1/$1.fnx" --nessun-segno -o "$LAV/gen-$1-intervalli"
}
for chip in vecchio tipi pos bl; do pool gen_two $chip; done
pool gen_job "ar" rc_ar --top ar --verilog "$QUI/chip/ar.v" -o "$LAV/gen-ar"
pool gen_job "ar_xref" rc_arx --top ar --verilog "$QUI/chip/ar_xref.v" -o "$LAV/gen-ar_xref"
pool gen_job "mem_fuori" rc_mf --top mw --verilog "$QUI/chip/mem_fuori.v" -o "$LAV/gen-mem_fuori"
pool gen_job "mem_fuori-solo-accetta" rc_mfs --top mw --verilog "$QUI/chip/mem_fuori.v" -o "$LAV/gen-mem_fuori-solo-accetta" --accetta-rapporto
pool gen_job "mem_fuori-accetta" rc_mfa --top mw --verilog "$QUI/chip/mem_fuori.v" -o "$LAV/gen-mem_fuori-accetta" --accetta-rapporto \
  --senza-confronto
pool gen_job "sva" rc_sva --top sva --verilog "$QUI/chip/sva.sv" -o "$LAV/gen-sva"
pool gen_job "bit_fuori" rc_bf --top bf --verilog "$QUI/chip/bit_fuori.v" -o "$LAV/gen-bit_fuori"
pool gen_job "unico" rc_un --top un --verilog "$QUI/chip/unico.sv" -o "$LAV/gen-unico"
pool gen_job "tagliato" rc_tg --top tg --verilog "$QUI/chip/tagliato.v" -o "$LAV/gen-tagliato"
pool gen_job "caso_pieno" rc_cp --top cp --verilog "$QUI/chip/caso_pieno.v" -o "$LAV/gen-caso_pieno"
pool gen_job "bl_corpo-confronto" rc_bcc --top bl --verilog "$QUI/chip/bl_corpo.v" -o "$LAV/gen-bl_corpo-confronto"
pool gen_job "reset_ni" rc_rn --top rn --verilog "$QUI/chip/reset_ni.v" -o "$LAV/gen-reset_ni"
pool gen_job "reset_axi" rc_ra --top ra --verilog "$QUI/chip/reset_axi.v" -o "$LAV/gen-reset_axi"
pool gen_job "reset_lungo" rc_rl --top rl --verilog "$QUI/chip/reset_lungo.v" -o "$LAV/gen-reset_lungo"
pool gen_job "reset_quattro" rc_r4 --top r4 --verilog "$QUI/chip/reset_quattro.v" -o "$LAV/gen-reset_quattro"
pool gen_job "timer" rc_tm --top tm --verilog "$QUI/chip/timer.v" -o "$LAV/gen-timer"
pool gen_job "trappola" rc_tr --top tr --verilog "$QUI/chip/trappola.v" -o "$LAV/gen-trappola"
pool gen_job "scala" - --top sc --verilog "$QUI/chip/scala.v" -o "$LAV/gen-scala"
pool gen_job "generato" rc_gn --top gn --verilog "$QUI/chip/generato.v" -o "$LAV/gen-generato"
pool gen_job "bit_dentro" - --top bd --verilog "$QUI/chip/bit_dentro.v" -o "$LAV/gen-bit_dentro"
for v in bl_corpo bl_sempre bl_ombra bl_funzione bl_xref; do
  F=$QUI/chip/$v.v; [ -f "$F" ] || F=$QUI/chip/$v.sv
  # bl_corpo e bl_sempre hanno il fronte nel corpo del blocco: il Verilator del confronto della fase 1 (--no-timing)
  # non li costruisce, quindi qui senza confronto (il guscio lo prova contro il chip con tb_bl.sv)
  SC=""; case $v in bl_corpo|bl_sempre) SC=--senza-confronto;; esac
  pool gen_job "$v" - --top bl --verilog "$F" -o "$LAV/gen-$v" $SC
done
wait_pool
# il guscio di vecchio senza il valore iniziale nella dichiarazione delle uscite
mkdir -p "$LAV/gen-vecchio-senza-inizio"
cp "$LAV/gen-vecchio/guscio_vecchio.cpp" "$LAV/gen-vecchio-senza-inizio/"
sed -E "s/^(  output reg .*) = [0-9]+'h[0-9a-f]+(,?)$/\1\2/" "$LAV/gen-vecchio/guscio_vecchio.sv" \
  > "$LAV/gen-vecchio-senza-inizio/guscio_vecchio.sv"
[ "$(diff "$LAV/gen-vecchio/guscio_vecchio.sv" "$LAV/gen-vecchio-senza-inizio/guscio_vecchio.sv" | grep -c '^>')" -eq 3 ] \
  || { echo "senza-inizio: il sed non ha tolto i 3 valori iniziali della dichiarazione (quello di s è in un `initial`)"; esito=1; }
gus() { echo "$LAV/$1/guscio_$2.sv $LAV/$1/guscio_$2.cpp $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI
     -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"; }
corsa() {  # corsa NOME BANCO SORGENTI... (esce dalla prova se non si costruisce, tranne con SI_FERMA=1: allora 99)
  local v=$1 b=$2; shift 2
  # shellcheck disable=SC2068
  $VL ${DEFINE:-} -Mdir "$LAV/obj-$v" "$QUI/banco/$b.sv" $@ > "$LAV/costruisci-$v.log" 2>&1 || {
    [ "${SI_FERMA:-0}" = 1 ] && return 99
    echo "$v: costruzione fallita, $LAV/costruisci-$v.log"; exit 1; }
  "$LAV/obj-$v/Vtb" +CICLI="$CICLI" +TRACCIA="$LAV/traccia-$v.txt" > "$LAV/corsa-$v.log" 2>&1
}
corsa vecchio-rtl tb_vecchio "$QUI/chip/vecchio.v" || { echo "vecchio-rtl: corsa fallita"; esito=1; }
for v in gus intervalli; do
  d=gen-vecchio-$v; [ $v = gus ] && d=gen-vecchio
  corsa vecchio-$v tb_vecchio $(gus $d vecchio) || { echo "vecchio-$v: corsa fallita"; esito=1; }
done
corsa vecchio-senza-inizio tb_vecchio $(gus gen-vecchio-senza-inizio vecchio); rc_senza_inizio=$?
corsa tipi-rtl tb_tipi "$QUI/chip/tipi.v" || { echo "tipi-rtl: corsa fallita"; esito=1; }
corsa tipi-gus tb_tipi $(gus gen-tipi tipi) || { echo "tipi-gus: corsa fallita"; esito=1; }
SI_FERMA=1 corsa tipi-intervalli-q1 tb_tipi $(gus gen-tipi-intervalli tipi); rc_q1=$?
DEFINE=+define+SENZA_Q1 corsa tipi-rtl-senza-q1 tb_tipi "$QUI/chip/tipi.v" || { echo "tipi-rtl-senza-q1: corsa fallita"; esito=1; }
DEFINE=+define+SENZA_Q1 corsa tipi-intervalli tb_tipi $(gus gen-tipi-intervalli tipi) || { echo "tipi-intervalli: corsa fallita"; esito=1; }
corsa pos-rtl tb_pos "$QUI/chip/pos.v" || { echo "pos-rtl: corsa fallita"; esito=1; }
corsa pos-gus tb_pos $(gus gen-pos pos) || { echo "pos-gus: corsa fallita"; esito=1; }
corsa pos-intervalli tb_pos $(gus gen-pos-intervalli pos) || { echo "pos-intervalli: corsa fallita"; esito=1; }
DEFINE=+define+SCRIVI_K corsa scrivik-rtl tb_pos "$QUI/chip/pos.v"; rc_k_rtl=$?
DEFINE=+define+SCRIVI_K corsa scrivik-gus tb_pos $(gus gen-pos pos); rc_k_gus=$?
DEFINE=+define+TEMPO0 corsa scrivi0-rtl tb_scrivi "$QUI/chip/vecchio.v"; rc_s0_rtl=$?
DEFINE=+define+TEMPO0 corsa scrivi0-gus tb_scrivi $(gus gen-vecchio vecchio); rc_s0_gus=$?
corsa bl-rtl tb_bl "$QUI/chip/bl.v" || { echo "bl-rtl: corsa fallita"; esito=1; }
corsa bl-gus tb_bl $(gus gen-bl bl) || { echo "bl-gus: corsa fallita"; esito=1; }
corsa bl-intervalli tb_bl $(gus gen-bl-intervalli bl) || { echo "bl-intervalli: corsa fallita"; esito=1; }
for v in bl_corpo bl_sempre bl_ombra bl_funzione bl_xref; do
  F=$QUI/chip/$v.v; [ -f "$F" ] || F=$QUI/chip/$v.sv
  corsa $v-rtl tb_bl "$F" || { echo "$v-rtl: corsa fallita"; esito=1; }
  corsa $v-gus tb_bl $(gus gen-$v bl) || { echo "$v-gus: corsa fallita"; esito=1; }
done
corsa bit_dentro-rtl tb_bit "$QUI/chip/bit_dentro.v" || { echo "bit_dentro-rtl: corsa fallita"; esito=1; }
corsa bit_dentro-gus tb_bit $(gus gen-bit_dentro bd) || { echo "bit_dentro-gus: corsa fallita"; esito=1; }
corsa scrivi-rtl tb_scrivi "$QUI/chip/vecchio.v"; rc_scrivi_rtl=$?
corsa scrivi-gus tb_scrivi $(gus gen-vecchio vecchio); rc_scrivi_gus=$?
# il chip (o il guscio) prima del banco, così il banco eredita il `timescale e il `define del file del chip
run_first() {  # prima NOME TOP CHIP BANCO: genera, poi chip e guscio prima del banco; rc_prima_NOME = 0 se le righe tb_ sono uguali
  local n=$1 t=$2 c=$3 b=$4 r=1
  "$PY" -I "$QUI/genera.py" --top "$t" --verilog "$QUI/chip/$c" -o "$LAV/gen-$n" > "$LAV/genera-$n.log" 2>&1 \
    || { touch "$LAV/rc/failed-$n"; return; }
  # shellcheck disable=SC2046
  ${VL/-j $J/-j $PJ} -Mdir "$LAV/obj-$n-rtl" "$QUI/chip/$c" "$QUI/banco/$b" > "$LAV/costruisci-$n-rtl.log" 2>&1 \
    && "$LAV/obj-$n-rtl/Vtb" > "$LAV/corsa-$n-rtl.log" 2>&1 \
    && ${VL/-j $J/-j $PJ} -Mdir "$LAV/obj-$n-gus" $(gus "gen-$n" "$t") "$QUI/banco/$b" > "$LAV/costruisci-$n-gus.log" 2>&1 \
    && "$LAV/obj-$n-gus/Vtb" > "$LAV/corsa-$n-gus.log" 2>&1 \
    && [ -n "$(grep '^tb_' "$LAV/corsa-$n-rtl.log")" ] \
    && [ "$(grep '^tb_' "$LAV/corsa-$n-rtl.log")" = "$(grep '^tb_' "$LAV/corsa-$n-gus.log")" ] && r=0
  echo "rc_prima_$n=$r" > "$LAV/rc/first-$n.sh"
}
prima() { pool run_first "$@"; }
prima registro_fisso rb registro_fisso.v tb_registro.sv
prima unita tu unita.sv tb_unita.sv
prima spinta ud spinta.v tb_spinta.sv
prima stella_spazio rc stella_spazio.v tb_stella_spazio.sv
prima unita_dentro tu unita_dentro.sv tb_unita.sv
prima attributo_tre rb attributo_tre.v tb_registro.sv
prima macro_banco mb macro_banco.v tb_macro_banco.sv
prima macro_verilator mv macro_verilator.v tb_macro_verilator.sv
prima macro_serie ms macro_serie.v tb_macro_serie.sv
prima macro_dentro md macro_dentro.v tb_macro_dentro.sv
prima macro_corpo mc macro_corpo.v tb_macro_corpo.sv
wait_pool
con_define() {  # con_define NOME TOP DEFINE...: chip e guscio (già generato da prima) con i define; rc_cd_NOME_rtl/_gus
  local n=$1 t=$2; shift 2
  $VL "$@" -Mdir "$LAV/obj-$n-rtl-def" "$QUI/chip/$n.v" "$QUI/banco/tb_$n.sv" > "$LAV/costruisci-$n-rtl-def.log" 2>&1 \
    && "$LAV/obj-$n-rtl-def/Vtb" > "$LAV/corsa-$n-rtl-def.log" 2>&1
  eval "rc_cd_${n}_rtl=$?"
  # shellcheck disable=SC2046
  $VL "$@" -Mdir "$LAV/obj-$n-gus-def" $(gus "gen-$n" "$t") "$QUI/banco/tb_$n.sv" > "$LAV/costruisci-$n-gus-def.log" 2>&1
  eval "rc_cd_${n}_gus=$?"
}
con_define macro_serie ms "+define+PASSO=8'h05"
con_define macro_dentro md +define+FPGA +define+USA_DSP
con_define macro_corpo mc +define+GRANDE
# il banco compilato prima include lo stesso header del chip: chip e guscio, dopo il banco, devono dare la stessa riga
MH="$QUI/chip/macro_header"
"$PY" -I "$QUI/genera.py" --top mh --verilog "$MH/macro_header.v" -o "$LAV/gen-macro_header" > "$LAV/genera-macro_header.log" 2>&1 \
  || { cat "$LAV/genera-macro_header.log"; exit 1; }
$VL -I"$MH" -Mdir "$LAV/obj-macro_header-rtl" "$QUI/banco/tb_macro_header.sv" "$MH/macro_header.v" \
  > "$LAV/costruisci-macro_header-rtl.log" 2>&1 && "$LAV/obj-macro_header-rtl/Vtb" > "$LAV/corsa-macro_header-rtl.log" 2>&1
rc_mh_rtl=$?
# shellcheck disable=SC2046
$VL -I"$MH" -Mdir "$LAV/obj-macro_header-gus" "$QUI/banco/tb_macro_header.sv" $(gus gen-macro_header mh) \
  > "$LAV/costruisci-macro_header-gus.log" 2>&1 && "$LAV/obj-macro_header-gus/Vtb" > "$LAV/corsa-macro_header-gus.log" 2>&1
rc_mh_gus=$?
# un file compilato prima include l'header del chip e toglie una sua macro: il chip cambia, il guscio non si costruisce
PRE="$QUI/banco/prima_macro_header_tolta.sv" MH="$QUI/chip/macro_header"
$VL -I"$MH" -Mdir "$LAV/obj-macro_header-rtl-tolta" "$PRE" "$QUI/banco/tb_macro_header.sv" "$MH/macro_header.v" \
  > "$LAV/costruisci-macro_header-rtl-tolta.log" 2>&1 && "$LAV/obj-macro_header-rtl-tolta/Vtb" > "$LAV/corsa-macro_header-rtl-tolta.log" 2>&1
rc_mht_rtl=$?
# shellcheck disable=SC2046
$VL -I"$MH" -Mdir "$LAV/obj-macro_header-gus-tolta" "$PRE" "$QUI/banco/tb_macro_header.sv" $(gus gen-macro_header mh) \
  > "$LAV/costruisci-macro_header-gus-tolta.log" 2>&1; rc_mht_gus=$?
# un `undef alla fine del file del chip: con un file prima che definisce la stessa macro, il banco dopo deve vederla
# non definita anche con il guscio
"$PY" -I "$QUI/genera.py" --top mt --verilog "$QUI/chip/macro_tolta.v" -o "$LAV/gen-macro_tolta" > "$LAV/genera-macro_tolta.log" 2>&1 \
  || { cat "$LAV/genera-macro_tolta.log"; exit 1; }
$VL -Mdir "$LAV/obj-macro_tolta-rtl" "$QUI/banco/prima_macro_tolta.sv" "$QUI/chip/macro_tolta.v" "$QUI/banco/tb_macro_tolta.sv" \
  > "$LAV/costruisci-macro_tolta-rtl.log" 2>&1 && "$LAV/obj-macro_tolta-rtl/Vtb" > "$LAV/corsa-macro_tolta-rtl.log" 2>&1
rc_mtl_rtl=$?
# shellcheck disable=SC2046
$VL -Mdir "$LAV/obj-macro_tolta-gus" "$QUI/banco/prima_macro_tolta.sv" $(gus gen-macro_tolta mt) "$QUI/banco/tb_macro_tolta.sv" \
  > "$LAV/costruisci-macro_tolta-gus.log" 2>&1 && "$LAV/obj-macro_tolta-gus/Vtb" > "$LAV/corsa-macro_tolta-gus.log" 2>&1
rc_mtl_gus=$?
# with +define+LUNGO the chip runs 20 cycles; the wrapper (made without LUNGO) repeats the chip's `ifdef LUNGO and must too
$VL +define+LUNGO -Mdir "$LAV/obj-macro_banco-rtl-lungo" "$QUI/chip/macro_banco.v" "$QUI/banco/tb_macro_banco.sv" \
  > "$LAV/costruisci-macro_banco-rtl-lungo.log" 2>&1 && "$LAV/obj-macro_banco-rtl-lungo/Vtb" > "$LAV/corsa-macro_banco-rtl-lungo.log" 2>&1
rc_mb_rtl=$?
# shellcheck disable=SC2046
$VL +define+LUNGO -Mdir "$LAV/obj-macro_banco-gus-lungo" $(gus gen-macro_banco mb) "$QUI/banco/tb_macro_banco.sv" \
  > "$LAV/costruisci-macro_banco-gus-lungo.log" 2>&1 && "$LAV/obj-macro_banco-gus-lungo/Vtb" > "$LAV/corsa-macro_banco-gus-lungo.log" 2>&1
rc_mb_gus=$?
"$PY" -I "$QUI/genera.py" --top ut --verilog "$QUI/chip/unico_tutti.sv" -o "$LAV/gen-unico_tutti" > "$LAV/genera-unico_tutti.log" 2>&1; rc_ut=$?
"$PY" -I "$QUI/genera.py" --top rb --verilog "$QUI/chip/attributo_include/attributo_include.v" -o "$LAV/gen-attributo_include" \
  > "$LAV/genera-attributo_include.log" 2>&1; rc_ai=$?
# shellcheck disable=SC2046
$VL -Mdir "$LAV/obj-scala-rtl" "$QUI/chip/scala.v" "$QUI/banco/tb_scala.sv" > "$LAV/costruisci-scala-rtl.log" 2>&1 \
  && "$LAV/obj-scala-rtl/Vtb" > "$LAV/corsa-scala-rtl.log" 2>&1; rc_sc_rtl=$?
# shellcheck disable=SC2046
$VL -Mdir "$LAV/obj-scala-gus" $(gus gen-scala sc) "$QUI/banco/tb_scala.sv" > "$LAV/costruisci-scala-gus.log" 2>&1 \
  && "$LAV/obj-scala-gus/Vtb" > "$LAV/corsa-scala-gus.log" 2>&1; rc_sc_gus=$?
# revisione da capo: chip di più file con una macro fra i file (ordine), precisione più fine in un sotto-modulo (nello
# stesso file e in due file), header in un'altra cartella dato con -I (separati), precisione dentro un sotto-modulo
# (forma non provata: genera.py si deve fermare). Il chip e il guscio, compilati prima del banco, devono dare la stessa
# riga. coppia NOME TOP "OPZIONI-VERILATOR" "FILE-DEL-CHIP" BANCO ["FILE-PRIMA" [GEN]]: le opzioni valgono per tutti
# e due (anche i +define+), i file prima si compilano
# prima del chip e del guscio; GEN è la cartella del guscio se non è gen-NOME
run_pair() {
  local n=$1 t=$2 o=$3 c=$4 b=$5 p=${6:-} g=${7:-gen-$1}
  # shellcheck disable=SC2086
  ${VL/-j $J/-j $PJ} $o -Mdir "$LAV/obj-$n-rtl" $p $c "$QUI/banco/$b.sv" > "$LAV/costruisci-$n-rtl.log" 2>&1 \
    && "$LAV/obj-$n-rtl/Vtb" > "$LAV/corsa-$n-rtl.log" 2>&1; echo "rc_${n}_rtl=$?" > "$LAV/rc/pair-$n.sh"
  # shellcheck disable=SC2046,SC2086
  ${VL/-j $J/-j $PJ} $o -Mdir "$LAV/obj-$n-gus" $p $(gus $g $t) "$QUI/banco/$b.sv" > "$LAV/costruisci-$n-gus.log" 2>&1 \
    && "$LAV/obj-$n-gus/Vtb" > "$LAV/corsa-$n-gus.log" 2>&1; echo "rc_${n}_gus=$?" >> "$LAV/rc/pair-$n.sh"
}
coppia() { pool run_pair "$@"; }
OR="$QUI/chip/ordine/def.v $QUI/chip/ordine/ordine.v"; P2="$QUI/chip/precisione_due/top.v $QUI/chip/precisione_due/sub.v"
# shellcheck disable=SC2086
pool gen_job "ordine" - --top oc --verilog $OR -o "$LAV/gen-ordine"
pool gen_job "precisione" - --top prec --verilog "$QUI/chip/precisione.v" -o "$LAV/gen-precisione"
# shellcheck disable=SC2086
pool gen_job "precisione_due" - --top prec --verilog $P2 -o "$LAV/gen-precisione_due"
pool gen_job "separati" - --top ic --verilog "$QUI/chip/separati/rtl/ic.v" -I "$QUI/chip/separati/include" -o "$LAV/gen-separati"
pool gen_job "separati-senza-I" rc_sep_senza --top ic --verilog "$QUI/chip/separati/rtl/ic.v" -o "$LAV/gen-separati-senza-I"
TD="$QUI/chip/tempo_defs/defs.v $QUI/chip/tempo_defs/top.v"
for x in "precisione_dentro pd $QUI/chip/precisione_dentro.sv" "tempo_coda prec $QUI/chip/tempo_coda.v" \
         "tempo_defs prec $TD" "tempo_resetall prec $QUI/chip/tempo_resetall.v" "parole bk $QUI/chip/parole.v" \
         "serie_header vs $QUI/chip/serie_header/vs.v" "undefineall ua $QUI/chip/undefineall.v" \
         "undefineall_coda ub $QUI/chip/undefineall_coda.v" "resetall_spinta nd $QUI/chip/resetall_spinta.v" \
         "verilator_timing vt $QUI/chip/verilator_timing.v" "eredita cs $QUI/chip/eredita/sub.sv $QUI/chip/eredita/top.v" \
         "undefineall_ramo pa $QUI/chip/undefineall_ramo.v" "undefineall_macro pa $QUI/chip/undefineall_macro.v" \
         "guardia_provata gu $QUI/chip/guardia_provata/gu.v -I $QUI/chip/guardia_provata/inc" \
         "macro_name_next_line ca $QUI/chip/macro_name_next_line.v" "macro_name_from_macro ca $QUI/chip/macro_name_from_macro.v" \
         "guard_untaken gu $QUI/chip/guard_untaken/gu2.v -I $QUI/chip/guardia_provata/inc" \
         "guard_around_include xg $QUI/chip/guard_around_include/xg.v -I $QUI/chip/guard_around_include/inc" \
         "undef_in_macro pa $QUI/chip/undef_in_macro.v" "comment_backslash_param ma $QUI/chip/comment_backslash_param.v" \
         "directive_in_string ma $QUI/chip/directive_in_string.v" "endmodule_same_line riga $QUI/chip/endmodule_same_line.v" \
         "comment_backslash_macro cm2 $QUI/chip/comment_backslash_macro.v" \
         "header_untaken_branch hh $QUI/chip/header_untaken_branch/hh.v -I $QUI/chip/header_untaken_branch/inc" \
         "guard_other_header ca $QUI/chip/guard_other_header/x5.v -I $QUI/chip/guard_other_header/inc" \
         "guard_tested_next_line ca $QUI/chip/guard_tested_next_line/x6.v -I $QUI/chip/guard_tested_next_line/inc" \
         "three_names ca $QUI/chip/three_names.v" "pasted_name ca $QUI/chip/pasted_name.v" "line_macro ca $QUI/chip/line_macro.v" \
         "protect_comment pa $QUI/chip/protect_comment/pa.v -I $QUI/chip/protect_comment/inc" \
         "undef_last_file pa $QUI/chip/undef_last_file/defs.v $QUI/chip/undef_last_file/top.v" \
         "redefined_at_end rd $QUI/chip/redefined_at_end.v" "state_after_chip pa $QUI/chip/state_after_chip.v" \
         "two_files_redefine wt $QUI/chip/two_files_redefine/sub.v $QUI/chip/two_files_redefine/top.v" \
         "verilator_macro cv $QUI/chip/verilator_macro.v" "define_value_at_end pa $QUI/chip/define_value_at_end.v" \
         "define_in_body ld $QUI/chip/define_in_body.v" "verilator_timing_name vt $QUI/chip/verilator_timing_name.v" \
         "verilator_name vb $QUI/chip/verilator_name.v" "directive_after_endmodule ud $QUI/chip/directive_after_endmodule.v" \
         "verilator_macro_value cv $QUI/chip/verilator_macro_value.v" "define_after_chip pa $QUI/chip/define_after_chip.v" \
         "unused_macro_left ca $QUI/chip/unused_macro_left.v" "macro_body_define pa $QUI/chip/macro_body_define.v" \
         "module_name_clash md $QUI/chip/module_name_clash.v" \
         "comment_body_define cb $QUI/chip/comment_body_define.v" "undef_body_line ub $QUI/chip/undef_body_line.v" \
         "end_label md $QUI/chip/end_label.v" "escaped_sub md $QUI/chip/escaped_sub.v" \
         "body_empty_last_line bs2 $QUI/chip/body_empty_last_line.v" "package_import pk $QUI/chip/package_import.sv" \
         "chip_package tipi $QUI/chip/tipi.v" "clock_glitch ac2 $QUI/chip/clock_glitch.v" \
         "guard_bench_value gb $QUI/chip/guard_bench_value/gb.v -I $QUI/chip/guard_bench_value" \
         "package_timescale wt $QUI/chip/package_timescale/pkg.sv $QUI/chip/package_timescale/top.sv" \
         "end_label_directive ud5 $QUI/chip/end_label_directive.v" "comment_directive ud5 $QUI/chip/comment_directive.v" \
         "bind_inner bd $QUI/chip/bind_inner.v" "bind_sub bs $QUI/chip/bind_sub.v" "hierarchy h $QUI/chip/hierarchy.v" \
         "top_parameter pm $QUI/chip/top_parameter.v" "generate_else_if ei $QUI/chip/generate_else_if.v" \
         "enum_port enum_port $QUI/chip/enum_port.sv" \
         "bind_package_names bpn $QUI/chip/bind_package_names.sv" "bind_own_names bon $QUI/chip/bind_own_names.sv" \
         "tree_order tro $QUI/chip/tree_order.sv" "enum_parameter enp $QUI/chip/enum_parameter.sv --senza cb,cl" \
         "type_parameter typ $QUI/chip/type_parameter.sv" "sub_versions sv $QUI/chip/sub_versions.v" \
         "packed_parameter pkp $QUI/chip/packed_parameter.sv" "keyword_name kwn $QUI/chip/keyword_name.v" \
         "escaped_import esi $QUI/chip/escaped_import.sv" "shared_names shn $QUI/chip/shared_names.sv" \
         "parameter_width pwd $QUI/chip/parameter_width.v" "initial_outputs iou $QUI/chip/initial_outputs.v" \
         "same_block_names sbn $QUI/chip/same_block_names.sv" "netlist_names nln $QUI/chip/netlist_names.v" \
         "guard_state gst $QUI/chip/guard_state/gst.v -I $QUI/chip/guard_state" \
         "time_zero tmz $QUI/chip/time_zero.sv" "netlist_cells nlc $QUI/chip/netlist_cells.v" \
         "header_macros hmc $QUI/chip/header_macros/hmc.v -I $QUI/chip/header_macros" \
         "parameter_text pmt $QUI/chip/parameter_text.sv"; do
  # shellcheck disable=SC2086
  set -- $x; n=$1 t=$2; shift 2
  pool gen_ok "$n" "$t" "$@"
done
wait_pool
# chiamati dalla cartella del chip: l'include si cerca prima lì, come fa Verilator
CL="$QUI/chip/cartella_lavoro"
pool gen_job "macro_parametro" rc_ma --top ma --verilog "$QUI/chip/macro_parametro.v" -o "$LAV/gen-macro_parametro"
pool gen_job "include_mancante" rc_im --top ma --verilog "$QUI/chip/include_mancante.v" -o "$LAV/gen-include_mancante"
pool gen_job "macro_incollata" rc_mi --top ma --verilog "$QUI/chip/macro_incollata.v" -o "$LAV/gen-macro_incollata"
(cd "$CL" && "$PY" -I "$QUI/genera.py" --top ord2 --verilog rtl/top.v -o "$LAV/gen-cartella_lavoro") \
  > "$LAV/genera-cartella_lavoro.log" 2>&1 || { cat "$LAV/genera-cartella_lavoro.log"; exit 1; }
coppia ordine oc "" "$OR" tb_ordine
coppia precisione prec "" "$QUI/chip/precisione.v" tb_precisione
coppia precisione_due prec "" "$P2" tb_precisione_due
coppia separati ic "-I$QUI/chip/separati/include" "$QUI/chip/separati/rtl/ic.v" tb_separati
coppia precisione_dentro pd "" "$QUI/chip/precisione_dentro.sv" tb_precisione_dentro
coppia tempo_coda prec "" "$QUI/chip/tempo_coda.v" tb_precisione
coppia tempo_defs prec "" "$TD" tb_precisione
coppia tempo_resetall prec "" "$QUI/chip/tempo_resetall.v" tb_precisione
coppia parole bk "" "$QUI/chip/parole.v" tb_parole
SH="-I$QUI/chip/serie_header"
coppia serie_header vs "$SH" "$QUI/chip/serie_header/vs.v" tb_serie_header
DEFINE_SH="+define+PASSO=8'h05"
coppia serie_header_def vs "$SH $DEFINE_SH" "$QUI/chip/serie_header/vs.v" tb_serie_header "" gen-serie_header
ER="$QUI/chip/eredita/sub.sv $QUI/chip/eredita/top.v"
coppia undefineall ua "" "$QUI/chip/undefineall.v" tb_undefineall
coppia undefineall_def ua "+define+VELOCE" "$QUI/chip/undefineall.v" tb_undefineall "" gen-undefineall
coppia undefineall_coda ub "" "$QUI/chip/undefineall_coda.v" tb_undefineall_coda "$QUI/banco/prima_undefineall.sv"
coppia resetall_spinta nd "" "$QUI/chip/resetall_spinta.v" tb_resetall_spinta "$QUI/banco/prima_spinta.sv"
coppia verilator_timing vt "" "$QUI/chip/verilator_timing.v" tb_verilator_timing
coppia eredita cs "" "$ER" tb_eredita
coppia eredita_prima cs "" "$ER" tb_eredita "$QUI/banco/prima_eredita.sv" gen-eredita
PU="$QUI/banco/prima_undefineall.sv"
coppia undefineall_ramo pa "" "$QUI/chip/undefineall_ramo.v" tb_undefineall_pa "$PU"
coppia undefineall_macro pa "" "$QUI/chip/undefineall_macro.v" tb_undefineall_pa "$PU"
GP="-I$QUI/chip/guardia_provata/inc"
coppia guardia_provata gu "$GP" "$QUI/chip/guardia_provata/gu.v" tb_guardia_provata
coppia guardia_provata_prima gu "$GP" "$QUI/chip/guardia_provata/gu.v" tb_guardia_provata "$QUI/banco/prima_guardia_provata.sv" gen-guardia_provata
# round 26: each pair as NAME "OPTIONS" "FILE BEFORE" GEN (the chip and bench come from the loop above)
coppia macro_name_next_line ca "" "$QUI/chip/macro_name_next_line.v" tb_macro_name
coppia macro_name_next_line_def ca "+define+VELOCE" "$QUI/chip/macro_name_next_line.v" tb_macro_name "" gen-macro_name_next_line
coppia macro_name_from_macro ca "" "$QUI/chip/macro_name_from_macro.v" tb_macro_name
coppia macro_name_from_macro_def ca "+define+VELOCE" "$QUI/chip/macro_name_from_macro.v" tb_macro_name "" gen-macro_name_from_macro
coppia guard_untaken gu "$GP" "$QUI/chip/guard_untaken/gu2.v" tb_guard_untaken
coppia guard_untaken_before gu "$GP" "$QUI/chip/guard_untaken/gu2.v" tb_guard_untaken "$QUI/banco/prima_guardia_provata.sv" gen-guard_untaken
GA="-I$QUI/chip/guard_around_include/inc"
coppia guard_around_include xg "$GA" "$QUI/chip/guard_around_include/xg.v" tb_guard_around_include
coppia guard_around_include_before xg "$GA" "$QUI/chip/guard_around_include/xg.v" tb_guard_around_include "$QUI/banco/before_guard_around_include.sv" gen-guard_around_include
coppia guard_around_include_def xg "$GA +define+X_PASSO=8'd5" "$QUI/chip/guard_around_include/xg.v" tb_guard_around_include "" gen-guard_around_include
coppia undef_in_macro pa "" "$QUI/chip/undef_in_macro.v" tb_undefineall_pa "$PU"
coppia comment_backslash_param ma "" "$QUI/chip/comment_backslash_param.v" tb_ma_macro
coppia comment_backslash_param_def ma "+define+VELOCE" "$QUI/chip/comment_backslash_param.v" tb_ma_macro "" gen-comment_backslash_param
coppia directive_in_string ma "" "$QUI/chip/directive_in_string.v" tb_ma_macro
coppia directive_in_string_def ma "+define+MS_PASSO" "$QUI/chip/directive_in_string.v" tb_ma_macro "" gen-directive_in_string
coppia endmodule_same_line riga "" "$QUI/chip/endmodule_same_line.v" tb_endmodule_same_line
coppia comment_backslash_macro cm2 "" "$QUI/chip/comment_backslash_macro.v" tb_comment_backslash_macro
HU="-I$QUI/chip/header_untaken_branch/inc"
coppia header_untaken_branch hh "$HU" "$QUI/chip/header_untaken_branch/hh.v" tb_header_untaken_branch
coppia header_untaken_branch_def hh "$HU +define+HH_A +define+HH_B" "$QUI/chip/header_untaken_branch/hh.v" tb_header_untaken_branch "" gen-header_untaken_branch
# round 27
GO="-I$QUI/chip/guard_other_header/inc"; GN="-I$QUI/chip/guard_tested_next_line/inc"
coppia guard_other_header ca "$GO" "$QUI/chip/guard_other_header/x5.v" tb_macro_name
coppia guard_other_header_before ca "$GO" "$QUI/chip/guard_other_header/x5.v" tb_macro_name "$QUI/banco/before_guard_other_header.sv" gen-guard_other_header
coppia guard_tested_next_line ca "$GN" "$QUI/chip/guard_tested_next_line/x6.v" tb_macro_name
coppia guard_tested_next_line_before ca "$GN" "$QUI/chip/guard_tested_next_line/x6.v" tb_macro_name "$QUI/banco/before_guard_tested_next_line.sv" gen-guard_tested_next_line
coppia three_names ca "" "$QUI/chip/three_names.v" tb_macro_name
coppia three_names_def ca "+define+NA +define+NB" "$QUI/chip/three_names.v" tb_macro_name "" gen-three_names
coppia pasted_name ca "" "$QUI/chip/pasted_name.v" tb_macro_name
coppia pasted_name_def ca "+define+VELOCE" "$QUI/chip/pasted_name.v" tb_macro_name "" gen-pasted_name
coppia line_macro ca "" "$QUI/chip/line_macro.v" tb_macro_name
coppia protect_comment pa "-I$QUI/chip/protect_comment/inc" "$QUI/chip/protect_comment/pa.v" tb_undefineall_pa "$PU"
coppia undef_last_file pa "" "$QUI/chip/undef_last_file/defs.v $QUI/chip/undef_last_file/top.v" tb_undef_last_file
coppia redefined_at_end rd "" "$QUI/chip/redefined_at_end.v" tb_redefined_at_end
coppia redefined_at_end_def rd "+define+PASSO=8'd2" "$QUI/chip/redefined_at_end.v" tb_redefined_at_end "" gen-redefined_at_end
coppia state_after_chip pa "" "$QUI/chip/state_after_chip.v" tb_undef_last_file
coppia state_after_chip_before pa "" "$QUI/chip/state_after_chip.v" tb_undef_last_file "$PU" gen-state_after_chip
coppia two_files_redefine wt "" "$QUI/chip/two_files_redefine/sub.v $QUI/chip/two_files_redefine/top.v" tb_two_files_redefine
coppia verilator_macro cv "" "$QUI/chip/verilator_macro.v" tb_verilator_macro
coppia define_value_at_end pa "" "$QUI/chip/define_value_at_end.v" tb_undef_last_file
coppia define_value_at_end_def pa "+define+SEL=VERILATOR" "$QUI/chip/define_value_at_end.v" tb_undef_last_file "" gen-define_value_at_end
# round 28
for x in unit_import:ip:sv unit_localparam:un:sv macro_call_ifdef:fn:v; do
  IFS=: read -r n t e <<< "$x"
  "$PY" -I "$QUI/genera.py" --top "$t" --verilog "$QUI/chip/$n.$e" -o "$LAV/gen-$n" > "$LAV/genera-$n.log" 2>&1
  eval "rc_gen_$n=$?"
done
coppia define_in_body ld "" "$QUI/chip/define_in_body.v" tb_define_in_body
coppia verilator_timing_name vt "" "$QUI/chip/verilator_timing_name.v" tb_verilator_timing_name
coppia verilator_timing_name_def vt "--no-timing" "$QUI/chip/verilator_timing_name.v" tb_verilator_timing_name "" gen-verilator_timing_name
coppia verilator_name vb "" "$QUI/chip/verilator_name.v" tb_verilator_name
coppia verilator_name_def vb "-UVERILATOR" "$QUI/chip/verilator_name.v" tb_verilator_name "" gen-verilator_name
coppia directive_after_endmodule ud "" "$QUI/chip/directive_after_endmodule.v" tb_directive_after_endmodule
coppia verilator_macro_value cv "" "$QUI/chip/verilator_macro_value.v" tb_verilator_macro
coppia verilator_macro_value_def cv "+define+SV_COV_OK=8'd5" "$QUI/chip/verilator_macro_value.v" tb_verilator_macro "" gen-verilator_macro_value
coppia define_after_chip pa "" "$QUI/chip/define_after_chip.v" tb_undef_last_file
coppia define_after_chip_before pa "" "$QUI/chip/define_after_chip.v" tb_undef_last_file "$PU" gen-define_after_chip
coppia unused_macro_left ca "" "$QUI/chip/unused_macro_left.v" tb_macro_name
coppia unused_macro_left_before ca "" "$QUI/chip/unused_macro_left.v" tb_macro_name "$QUI/banco/before_unused_macro_left.sv" gen-unused_macro_left
coppia macro_body_define pa "" "$QUI/chip/macro_body_define.v" tb_macro_body_define
coppia module_name_clash md "" "$QUI/chip/module_name_clash.v" tb_module_name_clash
coppia module_name_clash_before md "" "$QUI/chip/module_name_clash.v" tb_module_name_clash "$QUI/banco/before_module_name_clash.sv" gen-module_name_clash
# round 29
for x in unit_import_sameline:ip:sv indirect_call_ifdef:ic:v; do
  IFS=: read -r n t e <<< "$x"
  "$PY" -I "$QUI/genera.py" --top "$t" --verilog "$QUI/chip/$n.$e" -o "$LAV/gen-$n" > "$LAV/genera-$n.log" 2>&1
  eval "rc_gen_$n=$?"
done
coppia comment_body_define cb "" "$QUI/chip/comment_body_define.v" tb_comment_body_define
coppia undef_body_line ub "" "$QUI/chip/undef_body_line.v" tb_undef_body_line
coppia undef_body_line_before ub "" "$QUI/chip/undef_body_line.v" tb_undef_body_line "$QUI/banco/before_undef_body_line.sv" gen-undef_body_line
coppia end_label md "" "$QUI/chip/end_label.v" tb_module_name_clash
coppia escaped_sub md "" "$QUI/chip/escaped_sub.v" tb_module_name_clash
coppia body_empty_last_line bs2 "" "$QUI/chip/body_empty_last_line.v" tb_body_empty_last_line
coppia package_import pk "" "$QUI/chip/package_import.sv" tb_package_import
coppia package_import_full pk "" "$QUI/chip/package_import.sv" tb_package_import_full "" gen-package_import
coppia chip_package tipi "" "$QUI/chip/tipi.v" tb_chip_package
coppia clock_glitch ac2 "" "$QUI/chip/clock_glitch.v" tb_clock_glitch
coppia guard_bench_value gb "-I$QUI/chip/guard_bench_value" "$QUI/chip/guard_bench_value/gb.v" tb_guard_bench_value
coppia guard_bench_value_before gb "-I$QUI/chip/guard_bench_value" "$QUI/chip/guard_bench_value/gb.v" tb_guard_bench_value "$QUI/banco/before_guard_bench_value.sv" gen-guard_bench_value
# round 30
coppia package_timescale wt "" "$QUI/chip/package_timescale/pkg.sv $QUI/chip/package_timescale/top.sv" tb_package_timescale
coppia end_label_directive ud5 "" "$QUI/chip/end_label_directive.v" tb_end_label_directive
coppia comment_directive ud5 "" "$QUI/chip/comment_directive.v" tb_end_label_directive
coppia bind_inner bd "" "$QUI/chip/bind_inner.v" tb_bind_inner
coppia bind_sub bs "" "$QUI/chip/bind_sub.v" tb_bind_sub
coppia bind_sub_nc bs "" "$QUI/chip/bind_sub.v" tb_bind_sub_nc "" gen-bind_sub
coppia hierarchy h "" "$QUI/chip/hierarchy.v" tb_hierarchy_bind
coppia hierarchy_read h "" "$QUI/chip/hierarchy.v" tb_hierarchy_read "" gen-hierarchy
coppia top_parameter pm "-Wno-PINNOTFOUND" "$QUI/chip/top_parameter.v" tb_top_parameter
coppia top_parameter_same pm "" "$QUI/chip/top_parameter.v" tb_top_parameter_same "" gen-top_parameter
coppia generate_else_if ei "" "$QUI/chip/generate_else_if.v" tb_generate_else_if
coppia enum_port enum_port "" "$QUI/chip/enum_port.sv" tb_enum_port
# round 31
coppia bind_package_names bpn "" "$QUI/chip/bind_package_names.sv" tb_bind_package_names
coppia tree_order tro "" "$QUI/chip/tree_order.sv" tb_tree_order
coppia enum_parameter enp "" "$QUI/chip/enum_parameter.sv" tb_enum_parameter
coppia sub_versions sv "" "$QUI/chip/sub_versions.v" tb_sub_versions
coppia type_parameter typ "" "$QUI/chip/type_parameter.sv" tb_type_parameter
coppia type_parameter_same typ "+define+TYP_P=#(.T(logic[3:0]),.U(typ_pkg::v_t))" "$QUI/chip/type_parameter.sv" tb_type_parameter "" gen-type_parameter
coppia type_parameter_other typ "-Wno-PINNOTFOUND +define+TYP_P=#(.T(logic[7:0]))" "$QUI/chip/type_parameter.sv" tb_type_parameter "" gen-type_parameter
OWN="literal:S2 range:R3 no_name:X1 type:\$bits(w_t) let:next_d function:f(d) block:g.w"
for x in $OWN; do
  coppia "bind_own_${x%%:*}" bon "+define+EXPR=${x#*:}" "$QUI/chip/bind_own_names.sv" tb_bind_own_names "" gen-bind_own_names
done
# round 32
coppia packed_parameter pkp "" "$QUI/chip/packed_parameter.sv" tb_packed_parameter
coppia packed_parameter_real pkp "+define+PKP_P=#(.K(2.0))" "$QUI/chip/packed_parameter.sv" tb_packed_parameter "" gen-packed_parameter
coppia escaped_import esi "" "$QUI/chip/escaped_import.sv" tb_escaped_import "" gen-escaped_import
coppia keyword_name kwn "" "$QUI/chip/keyword_name.v" tb_keyword_name
coppia keyword_name_read kwn +define+KWN_READ "$QUI/chip/keyword_name.v" tb_keyword_name "" gen-keyword_name
SHARED="signal:shn:count type_second:shn_counter:\$bits(cnt_t) type_enum:shn_counter:LRUN enum_array:shn:RUN package_function:shn:next_st(d[0]) hidden_type:shn_timer:\$bits(word_t)"
for x in $SHARED; do
  IFS=: read -r n t e <<< "$x"
  coppia "shared_$n" shn "+define+TARGET=$t +define+EXPR=$e" "$QUI/chip/shared_names.sv" tb_shared_names "" gen-shared_names
done
# round 33
coppia parameter_width pwd "" "$QUI/chip/parameter_width.v" tb_parameter_width
coppia parameter_width_same pwd "+define+PWD_P=#(.OFFSET(-3),.MASK(8'hF0),.TWICE(-6))" "$QUI/chip/parameter_width.v" tb_parameter_width "" gen-parameter_width
WIDTHS="negative_8:.OFFSET(OFF8) sign:.MASK(-8'sd16) wider:.MASK(MASK10) expression_8:.TWICE(8'hFA) real:.OFFSET(-3.0) value:.OFFSET(-4)"
for x in $WIDTHS; do
  coppia "parameter_width_${x%%:*}" pwd "+define+PWD_P=#(${x#*:})" "$QUI/chip/parameter_width.v" tb_parameter_width "" gen-parameter_width
done
coppia initial_outputs iou "" "$QUI/chip/initial_outputs.v" tb_initial_outputs
coppia initial_outputs_write0 iou "+define+WRITE0" "$QUI/chip/initial_outputs.v" tb_initial_outputs "" gen-initial_outputs
coppia same_block_names sbn "" "$QUI/chip/same_block_names.sv" tb_same_block_names
coppia netlist_names nln "" "$QUI/chip/netlist_names.v" tb_netlist_names
GS="-I$QUI/chip/guard_state"
coppia guard_state gst "$GS" "$QUI/chip/guard_state/gst.v" tb_guard_state
for x in a b header; do
  coppia "guard_state_$x" gst "$GS" "$QUI/chip/guard_state/gst.v" tb_guard_state "$QUI/banco/before_guard_state_$x.sv" gen-guard_state
done
for x in reserved_name:rs:v string_parameter:sp:sv real_parameter:rp:v type_parameter_struct:tps:sv \
         parameter_enum_type:pet:sv type_parameter_body:tpb:sv macro_of_itself:moi:v \
         comb_constant:cbc:v initial_only:ino:v netlist_versions:nmv:v netlist_generate:nmb:v; do
  IFS=: read -r n t e <<< "$x"
  pool gen_job "$n" "rc_gen_$n" --top "$t" --verilog "$QUI/chip/stops/$n.$e" -o "$LAV/gen-$n"
done
# round 34
coppia time_zero tmz "" "$QUI/chip/time_zero.sv" tb_time_zero
coppia netlist_cells nlc "" "$QUI/chip/netlist_cells.v" tb_netlist_cells
HM="-I$QUI/chip/header_macros"; HEADERS="same value default string nested guards"
coppia header_macros hmc "$HM" "$QUI/chip/header_macros/hmc.v" tb_header_macros
for x in $HEADERS; do
  coppia "header_macros_$x" hmc "$HM" "$QUI/chip/header_macros/hmc.v" tb_header_macros "$QUI/banco/before_header_macros_$x.sv" gen-header_macros
done
coppia parameter_text pmt "" "$QUI/chip/parameter_text.sv" tb_parameter_text
TEXTS="kept:.PAREN(4'd5),.ZERO(2'd0),.HEX(8'h10),.PLUS(4'd6) same:.OFFSET(8'hFD),.MINUS(-6) signed:.OFFSET(-3) narrow:.MINUS(8'hFA)"
for x in $TEXTS; do
  coppia "parameter_text_${x%%:*}" pmt "+define+PMT_P=#(${x#*:})" "$QUI/chip/parameter_text.sv" tb_parameter_text "" gen-parameter_text
done
# a genera.py stopped by a signal leaves nothing behind: no process of its group, no temporary folder
signal_job() {  # signal_job NAME SIGNAL FOLDER: the signal arrives when genera.py has made FOLDER; result in $LAV/rc/signal-NAME.sh
  local t="$LAV/tmp-signal-$1" p r left seen=no
  rm -rf "$t"; mkdir -p "$t"
  TMPDIR="$t" setsid "$PY" -I "$QUI/genera.py" --top vecchio --verilog "$QUI/chip/vecchio.v" -o "$LAV/gen-signal-$1" \
    > "$LAV/genera-signal-$1.log" 2>&1 & p=$!
  for _ in $(seq 1200); do compgen -G "$t/$3" > /dev/null && { seen=yes; break; }; sleep 0.05; done
  kill -"$2" "$p"; wait "$p"; r=$?; sleep 1
  left="$(find "$t" -mindepth 1 | wc -l) files, $(grep -lsa "TMPDIR=$t" /proc/[0-9]*/environ | wc -l) processes"
  echo "rc_signal_$1='seen $seen, exit $r, $left'" > "$LAV/rc/signal-$1.sh"
}
# while the comparison with Verilator runs, and while the outputs at time 0 are measured
for x in TERM HUP; do
  pool signal_job "$x" "$x" 'fnx_child_*/fnx_confronto_*/v0/obj'; pool signal_job "zero_$x" "$x" 'fnx_child_*/fnx_time_zero_*/obj'
done
coppia verilator_macro_def cv "+define+SV_COV_OK=2" "$QUI/chip/verilator_macro.v" tb_verilator_macro "" gen-verilator_macro
wait_pool
(cd "$CL" && $VL -Mdir "$LAV/obj-cartella_lavoro-rtl" rtl/top.v "$QUI/banco/tb_cartella_lavoro.sv" \
  > "$LAV/costruisci-cartella_lavoro-rtl.log" 2>&1 && "$LAV/obj-cartella_lavoro-rtl/Vtb" > "$LAV/corsa-cartella_lavoro-rtl.log" 2>&1)
rc_cartella_lavoro_rtl=$?
# shellcheck disable=SC2046
$VL -Mdir "$LAV/obj-cartella_lavoro-gus" $(gus gen-cartella_lavoro ord2) "$QUI/banco/tb_cartella_lavoro.sv" \
  > "$LAV/costruisci-cartella_lavoro-gus.log" 2>&1 && "$LAV/obj-cartella_lavoro-gus/Vtb" > "$LAV/corsa-cartella_lavoro-gus.log" 2>&1
rc_cartella_lavoro_gus=$?
diversa() { cmp -s "$LAV/traccia-$1-rtl.txt" "$LAV/traccia-$1-$2.txt" && echo "uguale" || echo "diversa, prima riga diversa: $(diff "$LAV/traccia-$1-rtl.txt" "$LAV/traccia-$1-$2.txt" | sed -n 2p | cut -c1-60)"; }
{
  for chip in vecchio tipi; do
    echo "chip $chip, $CICLI cicli: $(grep intervalli "$LAV/gen-$chip/guscio_$chip.txt")"
    echo "$chip-rtl: $(wc -l < "$LAV/traccia-$chip-rtl.txt") righe, sha256 $(sha256sum "$LAV/traccia-$chip-rtl.txt" | cut -c1-16); prima riga: $(head -1 "$LAV/traccia-$chip-rtl.txt")"
  done
  echo "vecchio-rtl, tempo 1: $(sed -n 2p "$LAV/traccia-vecchio-rtl.txt"); righe con m < 0: $(awk '{print substr($NF,length($NF))}' "$LAV/traccia-vecchio-rtl.txt" | grep -c 1)"
  for v in gus intervalli; do echo "vecchio-$v: traccia $(diversa vecchio $v)"; done
  echo "vecchio-senza-inizio: uscita $rc_senza_inizio, $(grep -m1 -o 'guscio vecchio: .*' "$LAV/corsa-vecchio-senza-inizio.log" | cut -c1-80)"
  echo "tipi-gus: traccia $(diversa tipi gus)"
  echo "tipi-intervalli con il banco intero: uscita $rc_q1 (99 = non si costruisce), $(grep -m1 -o 'Illegal bit or array select[^:]*' "$LAV/costruisci-tipi-intervalli-q1.log")"
  echo "tipi-intervalli senza dut.q1[0]: traccia $(cmp -s "$LAV/traccia-tipi-rtl-senza-q1.txt" "$LAV/traccia-tipi-intervalli.txt" && echo uguale || echo "diversa, prima riga diversa: $(diff "$LAV/traccia-tipi-rtl-senza-q1.txt" "$LAV/traccia-tipi-intervalli.txt" | sed -n 2p | cut -c1-60)")"
  echo "tipi-rtl, righe con qs < 0: $(awk '{print substr($NF,length($NF))}' "$LAV/traccia-tipi-rtl.txt" | grep -c 1)"
  echo "pos: $(grep 'module pos\|^  input\|^  output' "$LAV/gen-pos/guscio_pos.sv" | tr -s ' ' | tr '\n' ' ' | cut -c1-120)"
  echo "pos-rtl: $(wc -l < "$LAV/traccia-pos-rtl.txt") righe; pos-gus: traccia $(diversa pos gus); pos-intervalli (ordine clock, ingressi, uscite): traccia $(diversa pos intervalli)"
  echo "scrivik-rtl (force su k): uscita $rc_k_rtl, $(sed -n 3p "$LAV/traccia-scrivik-rtl.txt"); scrivik-gus: uscita $rc_k_gus, $(grep -m1 -o 'guscio pos: .*' "$LAV/corsa-scrivik-gus.log" | cut -c1-80)"
  echo "scrivi0-rtl (q scritta al tempo 0): uscita $rc_s0_rtl, $(grep 'tb_scrivi:' "$LAV/corsa-scrivi0-rtl.log" | head -2 | tr '\n' ' '); scrivi0-gus: uscita $rc_s0_gus, $(grep -m1 -o 'guscio vecchio: .*' "$LAV/corsa-scrivi0-gus.log" | cut -c1-80)"
  echo "bl: $(grep 'cambiano con =' "$LAV/gen-bl/guscio_bl.txt"); bl-rtl: $(wc -l < "$LAV/traccia-bl-rtl.txt") righe, riga 4: $(sed -n 4p "$LAV/traccia-bl-rtl.txt"); bl-gus: traccia $(diversa bl gus); bl-intervalli (q scritta con <=): traccia $(diversa bl intervalli)"
  echo "ar (reset asincrono interno): genera.py uscita $rc_ar, $(tail -1 "$LAV/genera-ar.log" | cut -c1-90)"
  echo "ar_xref (lo stesso con nomi gerarchici): genera.py uscita $rc_arx, $(tail -1 "$LAV/genera-ar_xref.log" | cut -c1-90)"
  echo "mem_fuori (avviso H6): genera.py uscita $rc_mf, $(grep -m1 -o 'avviso del convertitore: .*' "$LAV/genera-mem_fuori.log" | cut -c1-90)"
  echo "mem_fuori con --accetta-rapporto: genera.py uscita $rc_mfs, $(grep -m1 -o 'ciclo [0-9]*: memoria mem\[[0-9]*\] diversa' "$LAV/genera-mem_fuori-solo-accetta.log") (il confronto a ingressi a caso vede la differenza)"
  echo "mem_fuori con --accetta-rapporto e --senza-confronto: genera.py uscita $rc_mfa, $(grep -c 'ATTENZIONE, accettato' "$LAV/gen-mem_fuori-accetta/guscio_mw.sv" 2>/dev/null) righe nel modulo, resoconto: $(grep -o 'ACCETTATO con --accetta-rapporto' "$LAV/gen-mem_fuori-accetta/guscio_mw.txt" 2>/dev/null)"
  echo "sva (asserzione nel chip): genera.py uscita $rc_sva, $(grep -m1 -o 'scartata dal convertitore.*' "$LAV/genera-sva.log" | cut -c1-90)"
  echo "bit_fuori (indice che può uscire): genera.py uscita $rc_bf, $(grep -c 'indice che può uscire' "$LAV/genera-bit_fuori.log") righe trovate nel sorgente"
  echo "unico (unique case): genera.py uscita $rc_un, $(grep -m1 -o 'case unique.*' "$LAV/genera-unico.log" | cut -c1-90)"
  echo "tagliato: genera.py uscita $rc_tg, $(grep -m1 -o 'ciclo [0-9]*: registro q diverso[^(]*' "$LAV/genera-tagliato.log")"
  echo "caso_pieno: genera.py uscita $rc_cp"
  echo "bl_corpo con il confronto: genera.py uscita $rc_bcc, $(grep -m1 -o 'Verilator del confronto non si costruisce' "$LAV/genera-bl_corpo-confronto.log")"
  echo "bl_corpo senza: $(grep -o 'NON FATTO, --senza-confronto' "$LAV/gen-bl_corpo/guscio_bl.txt"); vecchio: $(grep -o 'confronto con Verilator.*' "$LAV/gen-vecchio/guscio_vecchio.txt" | cut -c1-90)"
  echo "reset_ni: genera.py uscita $rc_rn, $(grep -m1 -o 'corsa "[^"]*", seme [0-9]*): ciclo [0-9]*' "$LAV/genera-reset_ni.log")"
  echo "reset_axi: genera.py uscita $rc_ra, $(grep -m1 -o 'corsa "[^"]*", seme [0-9]*): ciclo [0-9]*' "$LAV/genera-reset_axi.log")"
  echo "reset_lungo: genera.py uscita $rc_rl, $(grep -m1 -o 'corsa "[^"]*", seme [0-9]*): ciclo [0-9]*' "$LAV/genera-reset_lungo.log")"
  echo "reset_quattro: genera.py uscita $rc_r4, $(grep -m1 -o 'corsa "[^"]*", seme [0-9]*): ciclo [0-9]*' "$LAV/genera-reset_quattro.log")"
  echo "timer: genera.py uscita $rc_tm, $(grep -m1 -o 'corsa "[^"]*", seme [0-9]*): ciclo [0-9]*' "$LAV/genera-timer.log")"
  echo "trappola: genera.py uscita $rc_tr, $(grep -m1 -o 'corsa "[^"]*", seme [0-9]*): ciclo [0-9]*' "$LAV/genera-trappola.log")"
  echo "unico_tutti: genera.py uscita $rc_ut"
  echo "macro_banco con +define+LUNGO: chip uscita $rc_mb_rtl, $(grep -m1 -o 'tb_mb: .*' "$LAV/corsa-macro_banco-rtl-lungo.log"); guscio uscita $rc_mb_gus, $(grep -m1 -o 'tb_mb: .*' "$LAV/corsa-macro_banco-gus-lungo.log")"
  echo "macro_header (banco prima, stesso header): chip uscita $rc_mh_rtl, $(grep -m1 -o 'tb_mh: .*' "$LAV/corsa-macro_header-rtl.log"); guscio uscita $rc_mh_gus, $(grep -m1 -o 'tb_mh: .*' "$LAV/corsa-macro_header-gus.log")"
  echo "macro_header con l'header già letto e MH_VELOCE tolta: chip uscita $rc_mht_rtl, $(grep -m1 -o 'tb_mh: .*' "$LAV/corsa-macro_header-rtl-tolta.log"); guscio costruito uscita $rc_mht_gus, $(grep -m1 -o 'FNX_GUSCIO_FERMO_[A-Za-z_]*' "$LAV/costruisci-macro_header-gus-tolta.log")"
  echo "macro_tolta (file prima con la stessa macro): chip uscita $rc_mtl_rtl, $(grep -m1 -o 'tb_mt: .*' "$LAV/corsa-macro_tolta-rtl.log"); guscio uscita $rc_mtl_gus, $(grep -m1 -o 'tb_mt: .*' "$LAV/corsa-macro_tolta-gus.log")"
  for n in macro_serie macro_dentro macro_corpo; do
    echo "$n con i define: chip uscita $(eval echo \$rc_cd_${n}_rtl), $(grep -m1 -o 'tb_[a-z]*: .*' "$LAV/corsa-$n-rtl-def.log"); guscio costruito uscita $(eval echo \$rc_cd_${n}_gus), $(grep -m1 -o 'FNX_GUSCIO_FERMO_[A-Za-z_]*' "$LAV/costruisci-$n-gus-def.log")"
  done
  for n in registro_fisso unita spinta stella_spazio unita_dentro attributo_tre macro_banco macro_verilator macro_serie macro_dentro macro_corpo; do
    echo "$n: chip $(grep '^tb_' "$LAV/corsa-$n-rtl.log" | tr '\n' ' '); guscio $(grep '^tb_\|Vcycle' "$LAV/corsa-$n-gus.log" | tr '\n' ' ')"
  done
  echo "attributo_include (full_case solo dall'include, ora visibile nel testo unico): genera.py uscita $rc_ai, $(grep -o 'che il simulatore ignora: [0-9]* tolti' "$LAV/gen-attributo_include/guscio_rb.txt" 2>/dev/null)"
  for n in ordine precisione precisione_due separati precisione_dentro tempo_coda tempo_defs tempo_resetall parole serie_header cartella_lavoro undefineall undefineall_def undefineall_coda resetall_spinta verilator_timing eredita eredita_prima undefineall_ramo undefineall_macro guardia_provata guardia_provata_prima macro_name_next_line macro_name_next_line_def macro_name_from_macro macro_name_from_macro_def guard_untaken guard_untaken_before guard_around_include guard_around_include_before guard_around_include_def undef_in_macro comment_backslash_param comment_backslash_param_def directive_in_string directive_in_string_def endmodule_same_line comment_backslash_macro header_untaken_branch header_untaken_branch_def guard_other_header guard_other_header_before guard_tested_next_line guard_tested_next_line_before three_names three_names_def pasted_name pasted_name_def line_macro protect_comment undef_last_file redefined_at_end redefined_at_end_def state_after_chip state_after_chip_before two_files_redefine verilator_macro verilator_macro_def define_value_at_end define_value_at_end_def define_in_body verilator_timing_name verilator_timing_name_def verilator_name verilator_name_def directive_after_endmodule verilator_macro_value verilator_macro_value_def define_after_chip define_after_chip_before unused_macro_left unused_macro_left_before macro_body_define module_name_clash module_name_clash_before comment_body_define undef_body_line undef_body_line_before end_label escaped_sub body_empty_last_line package_import package_import_full chip_package clock_glitch guard_bench_value guard_bench_value_before package_timescale end_label_directive comment_directive bind_inner bind_sub bind_sub_nc hierarchy hierarchy_read top_parameter top_parameter_same generate_else_if enum_port bind_package_names tree_order enum_parameter sub_versions type_parameter type_parameter_same type_parameter_other $(for x in $OWN; do echo "bind_own_${x%%:*}"; done) packed_parameter packed_parameter_real escaped_import keyword_name keyword_name_read $(for x in $SHARED; do echo "shared_${x%%:*}"; done) parameter_width parameter_width_same $(for x in $WIDTHS; do echo "parameter_width_${x%%:*}"; done) initial_outputs initial_outputs_write0 same_block_names netlist_names guard_state guard_state_a guard_state_b guard_state_header time_zero netlist_cells header_macros $(for x in $HEADERS; do echo "header_macros_$x"; done) parameter_text $(for x in $TEXTS; do echo "parameter_text_${x%%:*}"; done); do
    echo "$n: chip uscita $(eval echo \$rc_${n}_rtl), $(grep -m1 -o 'tb_[a-z0-9_]*: .*' "$LAV/corsa-$n-rtl.log"); guscio uscita $(eval echo \$rc_${n}_gus), $(grep -m1 -o 'tb_[a-z0-9_]*: .*' "$LAV/corsa-$n-gus.log") $(grep -m1 -o 'FNX_GUSCIO_FERMO_[A-Za-z0-9_]*' "$LAV/costruisci-$n-gus.log")"
  done
  echo "separati senza -I: genera.py uscita $rc_sep_senza, $(grep -m1 -o 'Cannot find include file[^\n]*' "$LAV/genera-separati-senza-I.log")"
  echo "include_mancante: genera.py uscita $rc_im, $(grep -m1 -o 'non trovato[^;]*' "$LAV/genera-include_mancante.log")"
  echo "macro_incollata: genera.py uscita $rc_mi, $(grep -m1 -o 'un .ifdef con un nome incollato[^:]*' "$LAV/genera-macro_incollata.log")"
  echo "macro_parametro: genera.py uscita $rc_ma, $(grep -m1 -o 'un .ifdef sul parametro [^:]*' "$LAV/genera-macro_parametro.log")"
  echo "serie_header con +define+PASSO=8'h05: chip uscita $rc_serie_header_def_rtl, $(grep -m1 -o 'tb_vs: .*' "$LAV/corsa-serie_header_def-rtl.log"); guscio costruito uscita $rc_serie_header_def_gus, $(grep -m1 -o 'FNX_GUSCIO_FERMO_[A-Za-z_]*' "$LAV/costruisci-serie_header_def-gus.log")"
  echo "caso_pieno: $(grep -o 'full_case`/`parallel_case[^)]*' "$LAV/gen-caso_pieno/guscio_cp.txt")"
  echo "scala: rtl uscita $rc_sc_rtl, $(grep -m1 -o 'tb_scala: .*' "$LAV/corsa-scala-rtl.log"); gus uscita $rc_sc_gus, $(grep -m1 -o 'tb_scala: .*' "$LAV/corsa-scala-gus.log")"
  echo "generato: genera.py uscita $rc_gn, $(grep -o 'SOLO SULLE USCITE[^,]*' "$LAV/gen-generato/guscio_gn.txt")"
  echo "bit_dentro: $(grep -o 'niente che vada diverso' "$LAV/gen-bit_dentro/guscio_bd.txt"); bit_dentro-rtl: $(wc -l < "$LAV/traccia-bit_dentro-rtl.txt") righe; gus: traccia $(diversa bit_dentro gus)"
  for v in bl_corpo bl_sempre bl_ombra bl_funzione bl_xref; do
    echo "$v: $(grep 'cambiano con =' "$LAV/gen-$v/guscio_bl.txt"); riga 4 del chip: $(sed -n 4p "$LAV/traccia-$v-rtl.txt"); gus: traccia $(diversa $v gus)"
  done
  echo "scrivi-rtl: uscita $rc_scrivi_rtl, $(grep -c 'tb_scrivi:' "$LAV/corsa-scrivi-rtl.log") righe, ultima: $(grep 'tb_scrivi:' "$LAV/corsa-scrivi-rtl.log" | tail -1)"
  echo "scrivi-gus: uscita $rc_scrivi_gus, $(grep -m1 -o 'guscio vecchio: .*' "$LAV/corsa-scrivi-gus.log" | cut -c1-90)"
} | tee "$LAV/prova_vecchio.txt"
[ "$(wc -l < "$LAV/traccia-vecchio-rtl.txt")" -gt "$CICLI" ] || esito=1
[ "$(wc -l < "$LAV/traccia-tipi-rtl.txt")" -eq "$CICLI" ] || esito=1
head -1 "$LAV/traccia-vecchio-rtl.txt" | grep -qx 't0 5a 81' || esito=1
sed -n 2p "$LAV/traccia-vecchio-rtl.txt" | grep -q '^t1 5a 81 3c fd ' || esito=1
cmp -s "$LAV/traccia-vecchio-rtl.txt" "$LAV/traccia-vecchio-gus.txt" || esito=1
cmp -s "$LAV/traccia-vecchio-rtl.txt" "$LAV/traccia-vecchio-intervalli.txt" && esito=1
[ "$rc_senza_inizio" -ne 0 ] && grep -q "al tempo 0 l'uscita" "$LAV/corsa-vecchio-senza-inizio.log" || esito=1
[ "$rc_s0_rtl" -eq 0 ] && grep -q 'tb_scrivi: ciclo 1 q 41' "$LAV/corsa-scrivi0-rtl.log" || esito=1
[ "$rc_s0_gus" -ne 0 ] && grep -q "e' stata scritta da fuori\|al tempo 0 l'uscita q" "$LAV/corsa-scrivi0-gus.log" || esito=1
grep -q "cambiano con = nel chip (e nel guscio): \['q'\]" "$LAV/gen-bl/guscio_bl.txt" || esito=1
cmp -s "$LAV/traccia-bl-rtl.txt" "$LAV/traccia-bl-gus.txt" || esito=1
cmp -s "$LAV/traccia-bl-rtl.txt" "$LAV/traccia-bl-intervalli.txt" && esito=1
cmp -s "$LAV/traccia-tipi-rtl.txt" "$LAV/traccia-tipi-gus.txt" || esito=1
[ "$rc_q1" -eq 99 ] && grep -q 'dut.q1' "$LAV/costruisci-tipi-intervalli-q1.log" || esito=1
cmp -s "$LAV/traccia-tipi-rtl-senza-q1.txt" "$LAV/traccia-tipi-intervalli.txt" && esito=1
cmp -s "$LAV/traccia-pos-rtl.txt" "$LAV/traccia-pos-gus.txt" || esito=1
cmp -s "$LAV/traccia-pos-rtl.txt" "$LAV/traccia-pos-intervalli.txt" && esito=1
[ "$(wc -l < "$LAV/traccia-pos-rtl.txt")" -eq "$CICLI" ] || esito=1
[ "$rc_k_rtl" -eq 0 ] && grep -q '^3 .. 01 ' "$LAV/traccia-scrivik-rtl.txt" || esito=1
[ "$rc_k_gus" -ne 0 ] && grep -q "l'uscita costante k e' stata scritta da fuori" "$LAV/corsa-scrivik-gus.log" || esito=1
[ "$rc_ar" -ne 0 ] && grep -q "più di un fronte" "$LAV/genera-ar.log" || esito=1
[ "$rc_arx" -ne 0 ] && grep -q "più di un fronte" "$LAV/genera-ar_xref.log" || esito=1
[ "$rc_mf" -ne 0 ] && grep -q "il convertitore ha accettato" "$LAV/genera-mem_fuori.log" && grep -q "(H6)" "$LAV/genera-mem_fuori.log" || esito=1
[ "$rc_mfs" -ne 0 ] && grep -q "confronto con Verilator a ingressi a caso: .*memoria mem" "$LAV/genera-mem_fuori-solo-accetta.log" || esito=1
[ "$rc_mfa" -eq 0 ] && grep -q "NON FATTO, --senza-confronto" "$LAV/gen-mem_fuori-accetta/guscio_mw.txt" && grep -q "ATTENZIONE, accettato con --accetta-rapporto: avviso del convertitore" "$LAV/gen-mem_fuori-accetta/guscio_mw.sv" \
  && grep -q "ACCETTATO con --accetta-rapporto" "$LAV/gen-mem_fuori-accetta/guscio_mw.txt" || esito=1
[ "$rc_sva" -ne 0 ] && grep -q "il convertitore ha accettato" "$LAV/genera-sva.log" && grep -q "verif.clocked_assert" "$LAV/genera-sva.log" || esito=1
[ "$rc_bf" -ne 0 ] && [ "$(grep -c 'indice che può uscire' "$LAV/genera-bit_fuori.log")" -eq 2 ] || esito=1
[ "$rc_un" -ne 0 ] && grep -q "case unique" "$LAV/genera-unico.log" || esito=1
grep -q "niente che vada diverso" "$LAV/gen-bit_dentro/guscio_bd.txt" || esito=1
[ "$rc_tg" -ne 0 ] && grep -q "confronto con Verilator a ingressi a caso: il chip in Verilator e il suo FNX-IR danno valori diversi" "$LAV/genera-tagliato.log" || esito=1
[ "$rc_cp" -eq 0 ] && grep -q "che il simulatore ignora: 2 tolti" "$LAV/gen-caso_pieno/guscio_cp.txt" || esito=1
[ "$rc_prima_registro_fisso" -eq 0 ] && grep -q 'tb_rb: dopo la scrittura di 04 q 00' "$LAV/corsa-registro_fisso-rtl.log" || esito=1
[ "$rc_prima_unita" -eq 0 ] && grep -q 'guscio tu: 12 Vcycle' "$LAV/corsa-unita-gus.log" || esito=1
[ "$rc_prima_spinta" -eq 0 ] && grep -q 'tb_ud: d 41 q 41' "$LAV/corsa-spinta-rtl.log" || esito=1
[ "$rc_prima_stella_spazio" -eq 0 ] && grep -q 'tb_rc: q 5a p 3c' "$LAV/corsa-stella_spazio-rtl.log" \
  && grep -q 'che il simulatore ignora: 2 tolti' "$LAV/gen-stella_spazio/guscio_rc.txt" || esito=1
[ "$rc_prima_unita_dentro" -eq 0 ] && grep -q 'guscio tu: 12 Vcycle' "$LAV/corsa-unita_dentro-gus.log" || esito=1
[ "$rc_prima_attributo_tre" -eq 0 ] && grep -q 'tb_rb: dopo la scrittura di 04 q 00' "$LAV/corsa-attributo_tre-gus.log" \
  && grep -q 'che il simulatore ignora: 2 tolti' "$LAV/gen-attributo_tre/guscio_rb.txt" || esito=1
[ "$rc_ut" -eq 0 ] || esito=1
[ "$rc_prima_macro_banco" -eq 0 ] && grep -q 'tb_mb: 5 cicli, q 51' "$LAV/corsa-macro_banco-gus.log" || esito=1
[ "$rc_prima_macro_verilator" -eq 0 ] && grep -q 'tb_mv: q 41' "$LAV/corsa-macro_verilator-gus.log" \
  && grep -q 'il banco le cambia: VERILATOR' "$LAV/gen-macro_verilator/guscio_mv.txt" || esito=1
[ "$rc_mh_rtl" -eq 0 ] && [ "$rc_mh_gus" -eq 0 ] && grep -q 'tb_mh: 5 cicli, q 51' "$LAV/corsa-macro_header-rtl.log" \
  && grep -q 'tb_mh: 5 cicli, q 51' "$LAV/corsa-macro_header-gus.log" || esito=1
[ "$rc_prima_macro_serie" -eq 0 ] && grep -q 'tb_ms: q 41' "$LAV/corsa-macro_serie-gus.log" || esito=1
[ "$rc_prima_macro_dentro" -eq 0 ] && grep -q 'tb_md: q 41' "$LAV/corsa-macro_dentro-gus.log" || esito=1
[ "$rc_cd_macro_serie_rtl" -eq 0 ] && grep -q 'tb_ms: q 45' "$LAV/corsa-macro_serie-rtl-def.log" && [ "$rc_cd_macro_serie_gus" -ne 0 ] \
  && grep -q 'FNX_GUSCIO_FERMO_macro_PASSO_not_the_one_of_the_chip' "$LAV/costruisci-macro_serie-gus-def.log" || esito=1
[ "$rc_cd_macro_dentro_rtl" -eq 0 ] && grep -q 'tb_md: q 42' "$LAV/corsa-macro_dentro-rtl-def.log" && [ "$rc_cd_macro_dentro_gus" -ne 0 ] \
  && grep -q 'FNX_GUSCIO_FERMO_la_macro_FPGA_e_definita' "$LAV/costruisci-macro_dentro-gus-def.log" || esito=1
[ "$rc_prima_macro_corpo" -eq 0 ] && grep -q 'tb_mc: q 41' "$LAV/corsa-macro_corpo-gus.log" || esito=1
[ "$rc_cd_macro_corpo_rtl" -eq 0 ] && grep -q 'tb_mc: q 42' "$LAV/corsa-macro_corpo-rtl-def.log" && [ "$rc_cd_macro_corpo_gus" -ne 0 ] \
  && grep -q 'FNX_GUSCIO_FERMO_la_macro_GRANDE_e_definita' "$LAV/costruisci-macro_corpo-gus-def.log" || esito=1
[ "$rc_mht_rtl" -eq 0 ] && grep -q 'tb_mh: 5 cicli, q 52' "$LAV/corsa-macro_header-rtl-tolta.log" && [ "$rc_mht_gus" -ne 0 ] \
  && grep -q 'FNX_GUSCIO_FERMO_la_macro_MH_VELOCE_non_e_definita' "$LAV/costruisci-macro_header-gus-tolta.log" || esito=1
[ "$rc_mtl_rtl" -eq 0 ] && [ "$rc_mtl_gus" -eq 0 ] && grep -q 'tb_mt: q 41, MT_PIU non definita' "$LAV/corsa-macro_tolta-rtl.log" \
  && grep -q 'tb_mt: q 41, MT_PIU non definita' "$LAV/corsa-macro_tolta-gus.log" || esito=1
[ "$rc_mb_rtl" -eq 0 ] && grep -q 'tb_mb: 20 cicli, q 41' "$LAV/corsa-macro_banco-rtl-lungo.log" || esito=1
[ "$rc_mb_gus" -eq 0 ] && grep -q 'tb_mb: 20 cicli, q 41' "$LAV/corsa-macro_banco-gus-lungo.log" || esito=1
[ "$rc_ai" -eq 0 ] && grep -q 'che il simulatore ignora: 2 tolti' "$LAV/gen-attributo_include/guscio_rb.txt" \
  && grep -q 'a caso: 8000 cicli uguali' "$LAV/gen-attributo_include/guscio_rb.txt" || esito=1
[ "$rc_ordine_rtl" -eq 0 ] && [ "$rc_ordine_gus" -eq 0 ] && grep -q 'tb_oc: q 42' "$LAV/corsa-ordine-rtl.log" \
  && grep -q 'tb_oc: q 42' "$LAV/corsa-ordine-gus.log" || esito=1
[ "$rc_precisione_rtl" -eq 0 ] && [ "$rc_precisione_gus" -eq 0 ] && grep -q 'tb_prec: a 100ns 21 fronti, q 3d' "$LAV/corsa-precisione-rtl.log" \
  && grep -q 'tb_prec: a 100ns 21 fronti, q 3d' "$LAV/corsa-precisione-gus.log" || esito=1
[ "$rc_precisione_due_rtl" -eq 0 ] && [ "$rc_precisione_due_gus" -eq 0 ] && grep -q 'tb_prec: a 100ns 40 fronti, q 76' "$LAV/corsa-precisione_due-rtl.log" \
  && grep -q 'tb_prec: a 100ns 40 fronti, q 76' "$LAV/corsa-precisione_due-gus.log" || esito=1
[ "$rc_separati_rtl" -eq 0 ] && [ "$rc_separati_gus" -eq 0 ] && grep -q 'tb_ic: q 43' "$LAV/corsa-separati-rtl.log" \
  && grep -q 'tb_ic: q 43' "$LAV/corsa-separati-gus.log" || esito=1
[ "$rc_sep_senza" -ne 0 ] && grep -q 'Cannot find include file' "$LAV/genera-separati-senza-I.log" || esito=1
uguali() {  # uguali NOME RIGA: chip e guscio costruiti e corsi, tutti e due con la riga
  [ "$(eval echo \$rc_${1}_rtl)" -eq 0 ] && [ "$(eval echo \$rc_${1}_gus)" -eq 0 ] && grep -q "$2" "$LAV/corsa-$1-rtl.log" \
    && grep -q "$2" "$LAV/corsa-$1-gus.log" || { echo "$1: atteso \"$2\" con il chip e con il guscio"; esito=1; }
}
uguali precisione_dentro 'tb_prec: a 100ns 21 fronti, q 3d'
uguali tempo_coda 'tb_prec: a 100ns 25 fronti, q 49'
uguali tempo_defs 'tb_prec: a 100ns 25 fronti, q 49'
uguali tempo_resetall 'tb_prec: a 100ns 21 fronti, q 3d'
uguali parole 'tb_bk: q 42'
uguali serie_header 'tb_vs: q 41'
uguali cartella_lavoro 'tb_ord2: q 45'
uguali undefineall 'tb_ua: 5 cicli, q 41'
uguali undefineall_coda 'tb_ub: 5 cicli, q 44'
uguali resetall_spinta 'tb_nd: 5 cicli, q 40'
uguali verilator_timing 'tb_vt: 5 cicli, q 42'
uguali eredita 'tb_er: fronti 4065 q e2'
uguali eredita_prima 'tb_er: fronti 4049 q d2'
[ "$rc_undefineall_def_rtl" -eq 0 ] && grep -q 'tb_ua: 5 cicli, q 42' "$LAV/corsa-undefineall_def-rtl.log" && [ "$rc_undefineall_def_gus" -ne 0 ] \
  && grep -q 'FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita' "$LAV/costruisci-undefineall_def-gus.log" || esito=1
uguali undefineall_ramo 'tb_pa: 20 cicli, q 53'
uguali undefineall_macro 'tb_pa: 5 cicli, q 44'
uguali guardia_provata 'tb_gu: q 41'
[ "$rc_guardia_provata_prima_rtl" -eq 0 ] && grep -q 'tb_gu: q 42' "$LAV/corsa-guardia_provata_prima-rtl.log" \
  && [ "$rc_guardia_provata_prima_gus" -ne 0 ] && grep -q 'FNX_GUSCIO_FERMO_macro_GU_PASSO_not_the_one_of_the_chip' "$LAV/costruisci-guardia_provata_prima-gus.log" || esito=1
stopped() {  # stopped NAME LINE MESSAGE: the chip runs with LINE, the wrapper does not build and names MESSAGE
  [ "$(eval echo \$rc_${1}_rtl)" -eq 0 ] && grep -q "$2" "$LAV/corsa-$1-rtl.log" && [ "$(eval echo \$rc_${1}_gus)" -ne 0 ] \
    && grep -q "$3" "$LAV/costruisci-$1-gus.log" || { echo "$1: expected chip \"$2\" and the wrapper stopped with $3"; esito=1; }
}
uguali macro_name_next_line 'tb_ca: q 41'
stopped macro_name_next_line_def 'tb_ca: q 42' FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita
uguali macro_name_from_macro 'tb_ca: q 41'
stopped macro_name_from_macro_def 'tb_ca: q 42' FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita
uguali guard_untaken 'tb_gu2: q 41'
stopped guard_untaken_before 'tb_gu2: q 42' FNX_GUSCIO_FERMO_macro_GU_PASSO_not_the_one_of_the_chip
uguali guard_around_include 'tb_xg: q 41'
uguali guard_around_include_before 'tb_xg: q 41'
stopped guard_around_include_def 'tb_xg: q 45' FNX_GUSCIO_FERMO_macro_X_PASSO_not_the_one_of_the_chip
uguali undef_in_macro 'tb_pa: 5 cicli, q 44'
uguali comment_backslash_param 'tb_ma: q 41'
stopped comment_backslash_param_def 'tb_ma: q 42' FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita
uguali directive_in_string 'tb_ma: q 41'
stopped directive_in_string_def 'tb_ma: q 42' FNX_GUSCIO_FERMO_la_macro_MS_PASSO_e_definita
uguali endmodule_same_line 'tb_riga: q 40'
uguali comment_backslash_macro 'tb_cm2: q 41'
uguali header_untaken_branch 'tb_hh: q 41'
stopped header_untaken_branch_def 'tb_hh: q 42' FNX_GUSCIO_FERMO_macro_HH_STEP_not_the_one_of_the_chip
uguali guard_other_header 'tb_ca: q 41'
stopped guard_other_header_before 'tb_ca: q 42' FNX_GUSCIO_FERMO_macro_STEP_not_the_one_of_the_chip
uguali guard_tested_next_line 'tb_ca: q 41'
stopped guard_tested_next_line_before 'tb_ca: q 42' FNX_GUSCIO_FERMO_la_macro_CFG_VH_e_definita
uguali three_names 'tb_ca: q 41'
stopped three_names_def 'tb_ca: q 42' FNX_GUSCIO_FERMO_macro_STEP_not_the_one_of_the_chip
uguali pasted_name 'tb_ca: q 41'
stopped pasted_name_def 'tb_ca: q 42' FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita
uguali line_macro 'tb_ca: q 41'
uguali protect_comment 'tb_pa: 5 cicli, q 44'
uguali undef_last_file 'tb_pa: 20 cicli, q 57'
uguali redefined_at_end 'tb_rd: q 41'
stopped redefined_at_end_def 'tb_rd: q 42' FNX_GUSCIO_FERMO_macro_PASSO_not_the_one_of_the_chip
uguali state_after_chip 'tb_pa: 5 cicli, q 44'
uguali state_after_chip_before 'tb_pa: 20 cicli, q 53'
uguali two_files_redefine 'tb_wt: q 43'
uguali verilator_macro 'tb_cv: q 41'
stopped verilator_macro_def 'tb_cv: q 42' FNX_GUSCIO_FERMO_macro_SV_COV_OK_not_the_one_of_the_chip
uguali define_value_at_end 'tb_pa: 5 cicli, q 44'
uguali define_value_at_end_def 'tb_pa: 20 cicli, q 53'
for n in unit_import unit_localparam; do
  [ "$(eval echo \$rc_gen_$n)" -ne 0 ] && grep -q 'declarations outside the modules' "$LAV/genera-$n.log" \
    || { echo "$n: expected genera.py to stop (declarations outside the modules)"; esito=1; }
done
[ "$rc_gen_macro_call_ifdef" -ne 0 ] && grep -q 'an `ifdef on a macro call' "$LAV/genera-macro_call_ifdef.log" \
  || { echo "macro_call_ifdef: expected genera.py to stop"; esito=1; }
echo "round 28 stops: unit_import $rc_gen_unit_import, unit_localparam $rc_gen_unit_localparam, macro_call_ifdef $rc_gen_macro_call_ifdef" | tee -a "$LAV/prova_vecchio.txt"
uguali define_in_body 'tb_ld3: 5 cycles, q 05'
uguali verilator_timing_name 'tb_vt: q 41'
stopped verilator_timing_name_def 'tb_vt: q 42' FNX_GUSCIO_FERMO_la_macro_VERILATOR_TIMING_non_e_definita
uguali verilator_name 'tb_vb: q 41'
stopped verilator_name_def 'tb_vb: q 42' FNX_GUSCIO_FERMO_la_macro_VERILATOR_non_e_definita
uguali directive_after_endmodule 'tb_ud: y 01 q 03'
uguali verilator_macro_value 'tb_cv: q 41'
stopped verilator_macro_value_def 'tb_cv: q 45' FNX_GUSCIO_FERMO_macro_SV_COV_OK_not_the_one_of_the_chip
uguali define_after_chip 'tb_pa: 20 cicli, q 53'
uguali define_after_chip_before 'tb_pa: 5 cicli, q 44'
uguali unused_macro_left 'tb_ca: q 41'
uguali unused_macro_left_before 'tb_ca: q 41'
uguali macro_body_define 'tb_pa: 5 cicli, q 44'
uguali module_name_clash 'tb_md2: q 41'
stopped module_name_clash_before 'tb_md2: q 50' FNX_GUSCIO_FERMO_module_inc8_also_defined_by_the_bench
[ "$rc_gen_unit_import_sameline" -ne 0 ] && grep -q 'declarations outside the modules' "$LAV/genera-unit_import_sameline.log" \
  || { echo "unit_import_sameline: expected genera.py to stop (declarations outside the modules)"; esito=1; }
[ "$rc_gen_indirect_call_ifdef" -ne 0 ] && grep -q 'an `ifdef on a macro call' "$LAV/genera-indirect_call_ifdef.log" \
  || { echo "indirect_call_ifdef: expected genera.py to stop"; esito=1; }
echo "round 29 stops: unit_import_sameline $rc_gen_unit_import_sameline, indirect_call_ifdef $rc_gen_indirect_call_ifdef" | tee -a "$LAV/prova_vecchio.txt"
uguali comment_body_define 'tb_cb: AAA defined, q 41'
uguali comment_body_define 'tb_cb: BUS_W not defined'
uguali undef_body_line 'tb_ub: TB_N not defined, q 41'
uguali undef_body_line_before 'tb_ub: TB_N not defined, q 41'
uguali end_label 'tb_md2: q 41'
uguali escaped_sub 'tb_md2: q 41'
uguali body_empty_last_line 'tb_bs2: width 8 d 40 q 43'
uguali package_import 'tb_pk: q 41 K 01'
uguali package_import_full 'tb_pk2: q 41 expected 41'
uguali chip_package 'tb_tipi_pk: qa 05'
uguali guard_bench_value 'tb_gb: GB_VH=\[ \] q 41'
uguali guard_bench_value_before 'tb_gb: GB_VH=\[A\] q 41'
# round 30
uguali package_timescale 'tb_wt: q 41 at 3030000'
uguali end_label_directive 'tb_ud5: q 41 y 1'
uguali comment_directive 'tb_ud5: q 41 y 1'
uguali bind_sub_nc 'mon3 tb.dut.u_inc.u_mon'
uguali bind_sub_nc 'tb_bs: q 5'
for x in 'mon tb.dut.u_m.g\[1\].u_g.u_mon' 'mon tb.dut.u_m.u_mon2' 'mon tb.dut.genblk2.u_un.u_mon' \
         'mon tb.dut.u_arr\[0\].u_mon' 'tb_h: q'; do uguali hierarchy "$x"; done
# the same lines in the same order (the bound instances' initial blocks)
cmp -s <(grep -v '^-\|^guscio' "$LAV/corsa-hierarchy-rtl.log") <(grep -v '^-\|^guscio' "$LAV/corsa-hierarchy-gus.log") \
  || { echo "hierarchy: the chip and the wrapper print different lines"; esito=1; }
uguali top_parameter_same 'tb_pm0: q 12 STEP 1'
uguali generate_else_if 'mon tb.dut.genblk1.u_b.u_mon'
uguali generate_else_if 'mon tb.dut.nb.u_n.u_mon'
uguali enum_port 'tb_enum_port: RUN B1 STOP STOP STOP STOP B0 B0 n 1 enum enum_port_pkg::st_t enum enum_port_pkg::b_t'
stopped bind_inner 'tb_bd: q 4' "Found definition of 'cnt' as a GENBLOCK"
stopped bind_sub 'tb_bs: q 5' "Found definition of 'seen' as a GENBLOCK"
stopped hierarchy_read 'tb_h3: q 5 t 5' "Found definition of 'dut.u_m.t' as a GENBLOCK"
stopped top_parameter 'tb_pm: q 24' FNX_GUSCIO_FERMO_parameter_STEP_changed_by_the_bench
# round 31
identical() {  # identical NAME LINES: chip and wrapper print the same lines, in the same order, at least LINES of them
  local a b
  a=$(grep -v '^-\|^guscio' "$LAV/corsa-$1-rtl.log"); b=$(grep -v '^-\|^guscio' "$LAV/corsa-$1-gus.log")
  [ "$a" = "$b" ] && [ "$(wc -l <<< "$a")" -ge "$2" ] || { echo "$1: the chip and the wrapper print different lines"; esito=1; }
}
uguali bind_package_names 'mon2 tb.dut.u_leaf.u_mon2 lim 77 run 2'
uguali bind_package_names 'mon tb.dut.u_mon idle 0 ok 1 lim 3'
identical bind_package_names 10
uguali tree_order 'tb_tro: q 5 n 37'
identical tree_order 38
uguali enum_parameter 'tb_enp: q C s -6 INIT B OFF -3 neg 1'
uguali sub_versions 'tb_sv: q 15'
identical sub_versions 18
for x in type_parameter type_parameter_same; do uguali $x 'mon bits 4 6'; identical $x 2; done
stopped type_parameter_other 'mon bits 8 6' FNX_GUSCIO_FERMO_parameter_T_changed_by_the_bench
for x in $OWN; do stopped "bind_own_${x%%:*}" 'tb_bon: q 8' "Found definition of '[^']*' as a GENBLOCK"; done
for x in "reserved_name:name fnx_t_q in the chip" "string_parameter:parameter NAME of the top module" \
         "real_parameter:confronto con Verilator a ingressi a caso: the process of the comparison died" \
         "type_parameter_struct:type parameter T without a default, or with an enum, a struct" \
         "parameter_enum_type:parameter P of the top module: the wrapper cannot write its type" \
         "type_parameter_body:a type parameter declared outside the" \
         "macro_of_itself:chip macros: the chip leaves MOI_A defined with itself" \
         "comb_constant:output ready is 0 in Verilator at the end of time 0, 1 in the engine" \
         "initial_only:output id is 5 in Verilator before the chip's .initial. blocks too, but it changes at time 0" \
         "netlist_versions:the instance tree of the chip has a form that the wrapper cannot copy: instances ar" \
         "netlist_generate:the instance tree of the chip has a form that the wrapper cannot copy: g with and without an index"; do
  n=${x%%:*}; [ "$(eval echo \$rc_gen_$n)" -eq 1 ] && grep -q "^genera.py: ${x#*:}" "$LAV/genera-$n.log" \
    || { echo "$n: expected genera.py to stop with \"${x#*:}\""; esito=1; }
done
# round 32
uguali packed_parameter 'mon 00000020 00000001 0 3 0 4'; identical packed_parameter 2
stopped packed_parameter_real 'mon 00000020 00000001 0 3 1 4' FNX_GUSCIO_FERMO_parameter_K_changed_by_the_bench
uguali escaped_import 'mon x 9'; identical escaped_import 2
uguali keyword_name 'tb_kwn: q 8'; identical keyword_name 2
stopped keyword_name_read 'tb_kwn: q 8' "Found definition of 'import' as a GENBLOCK"
for x in $SHARED; do stopped "shared_${x%%:*}" 'tb_shn: q 27' "Found definition of '[^']*' as a GENBLOCK"; done
# round 33
same_lines() {  # same_lines NAME LINES: chip and wrapper print the same lines, at least LINES of them, in any order
  # (the order of the bound instances' initial blocks is the simulator's choice: IEEE 1800-2017 4.7, RISULTATI.md giro 33)
  local a b
  a=$(grep -v '^-\|^guscio' "$LAV/corsa-$1-rtl.log" | sort); b=$(grep -v '^-\|^guscio' "$LAV/corsa-$1-gus.log" | sort)
  [ "$a" = "$b" ] && [ "$(wc -l <<< "$a")" -ge "$2" ] || { echo "$1: the chip and the wrapper print different lines"; esito=1; }
}
for x in parameter_width parameter_width_same; do
  uguali $x 'tb_pwd: OFFSET -3 32 bits MASK f0 8 bits TWICE -6'; identical $x 2
done
for x in negative_8:OFFSET sign:MASK wider:MASK expression_8:TWICE real:OFFSET value:OFFSET; do
  stopped "parameter_width_${x%%:*}" 'tb_pwd: q' "FNX_GUSCIO_FERMO_parameter_${x#*:}_changed_by_the_bench"
done
# the same number in another width changes the chip's q: the stop is needed
[ "$(grep -h 'tb_pwd: q' "$LAV"/corsa-parameter_width{,_negative_8,_expression_8}-rtl.log | sort -u | wc -l)" -eq 3 ] \
  || { echo "parameter_width: the chip gives the same q with another width"; esito=1; }
uguali initial_outputs 'tb_iou: at 1 rises 1 1'
identical initial_outputs 8
uguali initial_outputs_write0 'tb_iou: at 1 rises 1 1'; identical initial_outputs_write0 8
uguali same_block_names 'mon1 tb.dut.st\[0\].sel.u.m'
uguali same_block_names 'mon2 tb.dut.st\[1\].genblk2.v.m'
uguali same_block_names 'mon1 tb.dut.st\[1\].sel.u.tail.h\[2\].m'
same_lines same_block_names 11
uguali netlist_names 'mon tb.dut.u\[2\].m 7'; same_lines netlist_names 3
uguali guard_state 'tb_gst: LONG'; identical guard_state 2
uguali guard_state_header 'tb_gst: LONG'; identical guard_state_header 2
uguali guard_state_a 'tb_gst: A'; identical guard_state_a 2
uguali guard_state_b 'tb_gst: q 41'; identical guard_state_b 1
for x in tree_order:tro bind_package_names:bpn enum_parameter:enp initial_outputs:iou sub_versions:sv \
         same_block_names:sbn netlist_names:nln parameter_width:pwd \
         time_zero:tmz netlist_cells:nlc parameter_text:pmt; do
  verilator --lint-only --timing -Wall --top-module tb "$LAV/gen-${x%%:*}/guscio_${x##*:}.sv" "$QUI/banco/tb_${x%%:*}.sv" \
    > "$LAV/costruisci-wall-${x%%:*}.log" 2>&1
  ! grep -A1 '^%' "$LAV/costruisci-wall-${x%%:*}.log" | grep "gen-${x%%:*}/guscio_" \
    || { echo "${x%%:*}: the wrapper has warnings with -Wall"; esito=1; }
done
# round 34
uguali time_zero 'tb_tmz: at 1 changes 0 0 0 0 0, 1 1 1 1 1 1'
uguali time_zero 'at 22 values 7 1 2 5 6, 7 8 9 10 11 14'; identical time_zero 14
uguali netlist_cells 'mon tb.dut.r_reg\[0\].m'; same_lines netlist_cells 16
grep -q '8000 cicli uguali, 10 registri' "$LAV/gen-netlist_cells/guscio_nlc.txt" \
  || { echo "netlist_cells: the registers are not compared with Verilator"; esito=1; }
uguali header_macros 'tb_hmc: cnt 9 expired 1'; uguali header_macros_same 'tb_hmc: cnt 9 expired 1'
# the chip does not use this macro: the bench's value changes nothing in it
uguali header_macros_string 'tb_hmc: cnt 9 expired 1'
for x in value:4:TIMEOUT default:9:ADD nested:9:LAST guards:9:W; do
  IFS=: read -r n q m <<< "$x"
  stopped "header_macros_$n" "tb_hmc: cnt $q expired 1" "FNX_GUSCIO_FERMO_macro_HMC_${m}_not_the_one_of_the_chip"
done
for x in TERM:143 HUP:129 zero_TERM:143 zero_HUP:129; do
  n="rc_signal_${x%:*}"
  [ "${!n}" = "seen yes, exit ${x#*:}, 0 files, 0 processes" ] || { echo "signal ${x%:*}: ${!n}"; esito=1; }
done
for x in parameter_text parameter_text_kept parameter_text_same; do uguali $x 'tb_pmt: q 204'; identical $x 2; done
for x in signed:OFFSET narrow:MINUS; do
  stopped "parameter_text_${x%%:*}" 'tb_pmt: q' "FNX_GUSCIO_FERMO_parameter_${x#*:}_changed_by_the_bench"
done
# the wrapper builds and stops while running, with its message
[ "$rc_clock_glitch_rtl" -eq 0 ] && grep -q 'tb_ac2: end q 02' "$LAV/corsa-clock_glitch-rtl.log" && [ "$rc_clock_glitch_gus" -ne 0 ] \
  && grep -q 'two rising edges of clk in the same time step' "$LAV/corsa-clock_glitch-gus.log" \
  || { echo "clock_glitch: expected chip 'tb_ac2: end q 02' and the wrapper stopped while running"; esito=1; }
[ "$rc_im" -ne 0 ] && grep -q '`include "xilinx_defs.vh" non trovato' "$LAV/genera-include_mancante.log" || esito=1
[ "$rc_mi" -ne 0 ] && grep -q 'un .ifdef con un nome incollato' "$LAV/genera-macro_incollata.log" || esito=1
[ "$rc_ma" -ne 0 ] && grep -q 'un .ifdef sul parametro nome della macro OPZ' "$LAV/genera-macro_parametro.log" || esito=1
[ "$rc_serie_header_def_rtl" -eq 0 ] && grep -q 'tb_vs: q 45' "$LAV/corsa-serie_header_def-rtl.log" && [ "$rc_serie_header_def_gus" -ne 0 ] \
  && grep -q 'FNX_GUSCIO_FERMO_macro_PASSO_not_the_one_of_the_chip' "$LAV/costruisci-serie_header_def-gus.log" || esito=1
[ "$rc_bcc" -ne 0 ] && grep -q "Verilator del confronto non si costruisce" "$LAV/genera-bl_corpo-confronto.log" || esito=1
grep -q "NON FATTO, --senza-confronto" "$LAV/gen-bl_corpo/guscio_bl.txt" || esito=1
[ "$rc_rn" -ne 0 ] && grep -q 'corsa "reset attivi bassi"' "$LAV/genera-reset_ni.log" || esito=1
[ "$rc_ra" -ne 0 ] && grep -q 'corsa "reset attivi aresetn basso, sw_rst alto"' "$LAV/genera-reset_axi.log" || esito=1
[ "$rc_rl" -ne 0 ] && grep -q 'corsa "reset attivi bassi, reset rari solo nel primo quarto"' "$LAV/genera-reset_lungo.log" || esito=1
[ "$rc_r4" -ne 0 ] && grep -q 'corsa "reset attivi rst_ni basso, rst_aon_ni basso, trst_ni basso, sw_rst_i alto' "$LAV/genera-reset_quattro.log" || esito=1
[ "$rc_tm" -ne 0 ] && grep -q 'corsa "reset attivi' "$LAV/genera-timer.log" || esito=1
[ "$rc_tr" -ne 0 ] && grep -q 'corsa "reset attivi bassi' "$LAV/genera-trappola.log" || esito=1
[ "$rc_sc_rtl" -eq 0 ] && [ "$rc_sc_gus" -eq 0 ] && grep -q 'tb_scala: a 120ns d 61 q 62' "$LAV/corsa-scala-rtl.log" \
  && grep -q 'tb_scala: a 120ns d 61 q 62' "$LAV/corsa-scala-gus.log" && grep -q 'guscio sc: 12 Vcycle' "$LAV/corsa-scala-gus.log" \
  || esito=1
[ "$rc_gn" -eq 0 ] && grep -q "SOLO SULLE USCITE" "$LAV/gen-generato/guscio_gn.txt" || esito=1
for c in vecchio tipi pos bl; do grep -q "confronto con Verilator a ingressi a caso: .*a caso: 8000 cicli uguali, " "$LAV/gen-$c/guscio_$c.txt" || esito=1; done
cmp -s "$LAV/traccia-bit_dentro-rtl.txt" "$LAV/traccia-bit_dentro-gus.txt" || esito=1
[ "$(wc -l < "$LAV/traccia-bit_dentro-rtl.txt")" -eq "$CICLI" ] || esito=1
for v in bl_corpo bl_sempre bl_funzione bl_xref; do grep -q "cambiano con = nel chip (e nel guscio): \['q'\]" "$LAV/gen-$v/guscio_bl.txt" || esito=1; done
grep -q "cambiano con = nel chip (e nel guscio): \[\]" "$LAV/gen-bl_ombra/guscio_bl.txt" || esito=1
for v in bl_corpo bl_sempre bl_ombra bl_funzione bl_xref; do
  cmp -s "$LAV/traccia-$v-rtl.txt" "$LAV/traccia-$v-gus.txt" || esito=1
  [ "$(wc -l < "$LAV/traccia-$v-rtl.txt")" -eq "$CICLI" ] || esito=1
done
cmp -s "$LAV/traccia-bl_ombra-rtl.txt" "$LAV/traccia-bl-rtl.txt" && esito=1
[ "$rc_scrivi_rtl" -eq 0 ] && grep -q 'tb_scrivi: ciclo 2 q 41' "$LAV/corsa-scrivi-rtl.log" || esito=1
[ "$rc_scrivi_gus" -ne 0 ] && grep -q "l'uscita q e' stata scritta da fuori" "$LAV/corsa-scrivi-gus.log" || esito=1
echo "esito: $esito" | tee -a "$LAV/prova_vecchio.txt"
exit $esito

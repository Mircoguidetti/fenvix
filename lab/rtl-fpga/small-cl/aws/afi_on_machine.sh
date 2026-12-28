# Sourced by sulla_macchina.sh, only when FNX_AFI is set: the file for the FPGA image (AFI) goes to S3 before the machine is deleted.
#   FNX_AFI=chiaro    the sources stay readable; the last step also makes an encrypted copy of the finished circuit
#   FNX_AFI=cifrato   the kit encrypts the sources, with the right that lets the reports show the names
# Uses dice, fine, minuti and the variables of sulla_macchina.sh. Nothing here stops the measures of the synthesis, except what comes before the build.
# FNX_COPY_MIN, FNX_AFI_SAVE_S, FNX_AFI_LAST_MIN: only for the tests
AFI_COPY_MIN=${FNX_COPY_MIN:-45}                                               # the encrypted copy starts only if this many minutes are left before the cap
AFI_VIVADO_MIN=30
AFI_SAVE_S=${FNX_AFI_SAVE_S:-900}                                               # for one save, all its attempts
AFI_LAST_MIN=${FNX_AFI_LAST_MIN:-40}                                           # no new save after the reports with less than this before the cap
AFI_ENC=no
AFI_SAVED=no; AFI_PROVED=no

afi_put() { FNX_LOG=$LOG FNX_CON=$CON FNX_SAVE_MAX_S=${1} timeout -k 10 $(($1 + 60)) bash $D/file/save_dcp.sh "${@:2}"; }
afi_kit() { # a command in the environment of the kit, from the folder of the build scripts
  timeout -k 1m "$1" bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh -s >/dev/null 2>&1; export CL_DIR='$CL'; cd '$CL/build/scripts' && $2"; }

afi_start() { # before anything that costs time: without a place for the file the synthesis would be thrown away
  local f
  case "$FNX_AFI" in chiaro) ;; cifrato) AFI_BUILD=""; AFI_ENC=yes;; *) dice "ERRORE|afi|FNX_AFI non riconosciuto: $FNX_AFI"; fine afi;; esac
  [[ "${FNX_BUCKET:-}" =~ ^fnx-afi-[a-z0-9]{12}$ ]] || { dice "ERRORE|afi|deposito non arrivato: ${FNX_BUCKET:-}"; fine afi; }
  for f in save_dcp.sh afi_encrypt.tcl; do [ -s $D/file/$f ] || { dice "ERRORE|afi|manca $f"; fine afi; }; done
  afi_put 120 check "$FNX_BUCKET" || { dice "ERRORE|afi|il deposito non si può scrivere: niente sintesi"; fine afi; }
  dice "afi|$FNX_AFI|deposito $FNX_BUCKET|$(minuti)min"; }

afi_key() { # the sources are encrypted with the key file of the kit: here is where the names stay readable (UG1118, AMD tool rights)
  [ "$FNX_AFI" = cifrato ] || return 0
  local k=$A/hdk/common/shell_stable/build/scripts/vivado_keyfile.txt right='`pragma protect control xilinx_schematic_visibility = "true"'
  if ! grep -q xilinx_schematic_visibility $k; then
    awk -v r="$right" '/^`pragma protect end_toolblock/ {print r} {print}' $k > $D/keyfile && cat $D/keyfile > $k
  fi
  [ "$(grep -cxF "$right" $k)" = 1 ] && [ "$(grep -c xilinx_schematic_visibility $k)" = 1 ] || { dice "ERRORE|afi|diritto di leggere i nomi non scritto nella chiave: niente build"; fine afi; }
  dice "afi_chiave|xilinx_schematic_visibility=true"; }

afi_package() { # <tag> <recipes a b c hbm>: the kit makes the package of the checkpoint with that tag, without Vivado
  afi_kit 5m "./aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell -t $1 --package-only --clock_recipe_a $2 --clock_recipe_b $3 --clock_recipe_c $4 --clock_recipe_hbm $5" > $D/afi_package.out 2>&1; }

afi_saved() { # $1: exit code of the build. The package goes to S3 at once, as not proved: whatever comes after, the file is not lost
  if [ ! -s $K/fnx.Developer_CL.tar ] && ls $K/fnx_cl_f2.fnx.post_route*.dcp >/dev/null 2>&1; then
    afi_package fnx A1 B2 C0 H2                                                # the defaults of the kit, that the build has used
    dice "afi_pacchetto|la build si è fermata (codice $1) dopo aver scritto il circuito finito: il pacchetto si fa lo stesso"
  fi
  [ -s $K/fnx.Developer_CL.tar ] || { dice "ERRORE|afi|la build non ha fatto il pacchetto: niente file da salvare"; return; }
  if afi_put $AFI_SAVE_S save "$FNX_BUCKET" "$CL" fnx unproved $AFI_ENC; then AFI_SAVED=yes; fi; }

afi_keep() { # save, and if S3 does not answer go on trying until it is time to turn off: after the reports the machine has nothing else to do
  local r
  while :; do
    afi_put $AFI_SAVE_S save "$@"; r=$?
    [ $r = 3 ] || return $r
    [ $((TETTO_MIN + AFI_MIN - $(minuti))) -gt "$AFI_LAST_MIN" ] || return $r
    dice "afi_aspetta|il deposito non risponde, riprovo|$(minuti)min"
  done; }

afi_prove() { # after the reports. Every reason is written; one is enough to leave the file among those that make_afi.sh does not take
  local why="" s last bad n q
  [ -s $K/fnx.Developer_CL.tar ] || return 0
  [ $AFI_SAVED = yes ] || { afi_keep "$FNX_BUCKET" "$CL" fnx unproved $AFI_ENC && AFI_SAVED=yes; }
  for s in "after the synthesis" "before the placement"; do
    grep -qF "FNX|passaggio|FNXK CROSSING OK ($s): cores at $FNX_MHZ MHz," $LOG || why+="manca il controllo dei due clock ($s, $FNX_MHZ MHz); "
  done
  grep -q '^FNX|passaggio|FNXK CROSSING WRONG' $LOG && why+="un controllo dei due clock è fallito; "
  grep -q '^FNX|rapporti|codice=0|' $LOG || why+="i rapporti non sono arrivati in fondo; "
  last=$(grep '^FNX|regola|finale|' $LOG | tail -1)
  [[ "$last" == *"|clock=$(LC_ALL=C printf %.1f "$FNX_MHZ")|"* ]] || why+="rapporti di un'altra frequenza o assenti; "
  [[ "$last" == *"|passaggio=ok|"* ]] || why+="limiti fra i due clock non rispettati o non letti sul circuito finito; "
  [[ "$last" == *"|post_route: collegato tutto"* ]] || why+="il circuito finito non è tutto collegato, o ha i tempi violati; "
  # the size is counted in the finished circuit. The other errors of the reports are about measures: they do not make a circuit wrong
  grep -q '^FNX|taglia_costruita|' $LOG || why+="la taglia del circuito finito non è stata contata; "
  # the queue of the sends is counted too, core by core: a shorter one loses messages. A core where it cannot be read (another name given by Vivado) is only written:
  # the size was written and read again in fnx4_sizes.vh before the build. Where Vivado has put the mailbox changes no value
  # The line names four forms at most: cores left out of it have not been read by anybody, and that does refuse the file
  q=$(sed -n 's/^FNX|forma_costruita|.*|contati: //p' $D/rapporti.out 2>/dev/null | tail -1 | tr ';' '\n' | sed -nE 's/^ *([0-9]+) core con coda ([0-9?]+) in .*/\2 \1/p')
  [ -n "$q" ] || why+="la coda degli invii del circuito finito non è stata contata; "
  n=$(awk -v w=$FNX_CODA '$1 != w && $1 != "?" { n += $2 } END { print n + 0 }' <<<"$q")
  [ "$n" = 0 ] || why+="la coda degli invii non è di $FNX_CODA posti in $n core del circuito finito; "
  n=$(awk '{ n += $2 } END { print n + 0 }' <<<"$q")
  [ -z "$q" ] || [ "$n" = $((FNX_CORE_X * FNX_CORE_Y)) ] || why+="la coda degli invii è scritta solo per $n core su $((FNX_CORE_X * FNX_CORE_Y)); "
  n=$(awk -v w=$FNX_CODA '$1 == w { n += $2 } END { print n + 0 }' <<<"$q")
  [ "$n" = $((FNX_CORE_X * FNX_CORE_Y)) ] || dice "afi_coda|contata di $FNX_CODA posti in $n core su $((FNX_CORE_X * FNX_CORE_Y)): sugli altri vedi forma_costruita"
  # the stages of the cores, counted in the same line: with another number the cycles are not those of the program, whatever the queue is. A `?` is only written, as above
  n=$(sed -n 's/^FNX|forma_costruita|.*|contati: //p' $D/rapporti.out 2>/dev/null | tail -1 | tr ';' '\n' | sed -nE 's/^ *([0-9]+) core con .* ([0-9?]+) stadi$/\2 \1/p' | awk -v w=$FNX_STADI '$1 != w && $1 != "?" { n += $2 } END { print n + 0, NR + 0 }')
  [ "${n#* }" != 0 ] || why+="gli stadi dei core del circuito finito non sono stati contati; "
  [ "${n% *}" = 0 ] || why+="gli stadi non sono $FNX_STADI in ${n% *} core del circuito finito; "
  # the lane, counted by itself: 8 URAMs if it was asked for, nothing if not. A circuit with the other one does not run the same programs
  n=$(sed -nE 's/^FNX\|corsia_costruita\|chiesta: ([01])\|contati: ([0-9]+) URAM, ([0-9]+) registri.*/\1 \2 \3/p' $D/rapporti.out 2>/dev/null | tail -1)
  [ -n "$n" ] || why+="la corsia del circuito finito non è stata contata; "
  [ -z "$n" ] || { [ $FNX_CORSIA = 1 ] && [[ "$n" == "1 8 "* ]]; } || { [ $FNX_CORSIA = 0 ] && [ "$n" = "0 0 0" ]; } || why+="la corsia non è quella chiesta ($FNX_CORSIA): contate ${n#* } URAM e registri; "
  bad=$(grep -E '^FNX\|rapporti_errore\|(taglia|corsia|passaggio|instradamento|fnx_core_clk|clk_main_a0)\|' $LOG | cut -d'|' -f3- | cut -c1-120 | tr '\n' ' ')
  [ -z "$bad" ] || why+="errore nei rapporti: $bad; "
  [ -z "$why" ] || { dice "ERRORE|afi|FILE NON PROVATO, non se ne fa un'immagine: $why"; return; }
  if afi_keep "$FNX_BUCKET" "$CL" fnx proved $AFI_ENC; then AFI_PROVED=yes; dice "afi_pronto|file provato e salvato|$(minuti)min"; fi; }

afi_copy() { # the last step, and only an extra: if it fails, the file in clear is already on S3
  [ "$FNX_AFI" = chiaro ] && [ $AFI_PROVED = yes ] || return 0
  local left=$((TETTO_MIN + AFI_MIN - $(minuti))) from=$K/fnx_cl_f2.fnx.post_route.dcp to=$K/fnx_cl_f2.fnxenc.post_route.dcp m; local -a r=()
  [ $left -ge "$AFI_COPY_MIN" ] || { dice "afi_copia|saltata: restano $left min"; return 0; }
  afi_kit ${AFI_VIVADO_MIN}m "vivado -mode batch -nojournal -log '$D/afi_encrypt.log' -source '$D/file/afi_encrypt.tcl' -tclargs '$from' '$to'" > $D/afi_encrypt.out 2>&1; m=$?
  grep -a '^FNX|' $D/afi_encrypt.out | cut -c1-300 | tee -a $LOG >> $CON
  [ $m = 0 ] && [ -s $to ] || { dice "afi_copia|NON riuscita (codice $m): resta il file in chiaro, già salvo|$(grep -a -m1 '^ERROR' $D/afi_encrypt.out $D/afi_encrypt.log 2>/dev/null | cut -c1-150)"; return 0; }
  for m in a b c hbm; do   # the clocks written in the first package: the kit does not find them by itself
    r+=("$(tar -xOf $K/fnx.Developer_CL.tar ./to_aws/fnx.manifest.txt | sed -n "s/^clock_recipe_$m=//p")"); done
  afi_package fnxenc "${r[@]}" \
    && afi_put 600 save "$FNX_BUCKET" "$CL" fnxenc proved checkpoint && dice "afi_copia|salvata|$(minuti)min" \
    || dice "afi_copia|NON salvata: resta il file in chiaro, già salvo|$(tail -1 $D/afi_package.out 2>/dev/null | cut -c1-150)"; }

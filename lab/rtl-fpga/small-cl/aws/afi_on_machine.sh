# Sourced by sulla_macchina.sh, only when FNX_AFI is set: the file for the FPGA image (AFI) goes to S3 before the machine is deleted.
#   FNX_AFI=chiaro    the sources stay readable; the last step also makes an encrypted copy of the finished circuit
#   FNX_AFI=cifrato   the kit encrypts the sources, with the right that lets the reports show the names
# Uses dice, fine, minuti and the variables of sulla_macchina.sh. Nothing here stops the measures of the synthesis, except what comes before the build.
# FNX_COPY_MIN, FNX_AFI_VIVADO_MIN: only for the tests
AFI_COPY_MIN=${FNX_COPY_MIN:-45}                                               # the encrypted copy starts only if this many minutes are left before the cap
AFI_VIVADO_MIN=${FNX_AFI_VIVADO_MIN:-30}
AFI_SAVED=no; AFI_PROVED=no

afi_put() { FNX_LOG=$LOG FNX_CON=$CON FNX_SAVE_MAX_S=${1} timeout -k 10 $(($1 + 60)) bash $D/file/save_dcp.sh "${@:2}"; }
afi_kit() { # a command in the environment of the kit, from the folder of the build scripts
  timeout -k 1m "$1" bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh -s >/dev/null 2>&1; export CL_DIR='$CL'; cd '$CL/build/scripts' && $2"; }

afi_start() { # before anything that costs time: without a place for the file the synthesis would be thrown away
  local f
  case "$FNX_AFI" in chiaro) ;; cifrato) AFI_BUILD="";; *) dice "ERRORE|afi|FNX_AFI non riconosciuto: $FNX_AFI"; fine afi;; esac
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

afi_saved() { # $1: exit code of the build. The package goes to S3 at once, as not proved: whatever comes after, the file is not lost
  [ "$1" = 0 ] && [ -s $K/fnx.Developer_CL.tar ] || { dice "ERRORE|afi|la build non ha fatto il pacchetto: niente file da salvare"; return; }
  if afi_put 900 save "$FNX_BUCKET" "$CL" fnx unproved $([ "$FNX_AFI" = cifrato ] && echo yes || echo no); then AFI_SAVED=yes; fi; }

afi_prove() { # after the reports. Every reason is written; one is enough to leave the file among those that make_afi.sh does not take
  local why="" s last
  for s in "after the synthesis" "before the placement"; do
    grep -qF "FNX|passaggio|FNXK CROSSING OK ($s): cores at $FNX_MHZ MHz," $LOG || why+="manca il controllo dei due clock ($s, $FNX_MHZ MHz); "
  done
  grep -q '^FNX|passaggio|FNXK CROSSING WRONG' $LOG && why+="un controllo dei due clock è fallito; "
  grep -q '^FNX|rapporti|codice=0|' $LOG || why+="i rapporti non sono arrivati in fondo; "
  last=$(grep '^FNX|regola|finale|' $LOG | tail -1)
  [[ "$last" == *"|clock=$(LC_ALL=C printf %.1f "$FNX_MHZ")|"* ]] || why+="rapporti di un'altra frequenza o assenti; "
  [[ "$last" == *"|passaggio=ok|"* ]] || why+="limiti fra i due clock non rispettati o non letti sul circuito finito; "
  [[ "$last" == *"|post_route: collegato tutto"* ]] || why+="il circuito finito non è tutto collegato, o ha i tempi violati; "
  [ $AFI_SAVED = yes ] || why+="il primo salvataggio non è riuscito; "
  [ -z "$why" ] || { dice "ERRORE|afi|FILE NON PROVATO, non se ne fa un'immagine: $why"; return; }
  if afi_put 900 save "$FNX_BUCKET" "$CL" fnx proved $([ "$FNX_AFI" = cifrato ] && echo yes || echo no); then AFI_PROVED=yes; dice "afi_pronto|file provato e salvato|$(minuti)min"; fi; }

afi_copy() { # the last step, and only an extra: if it fails, the file in clear is already on S3
  [ "$FNX_AFI" = chiaro ] && [ $AFI_PROVED = yes ] || return 0
  local left=$((TETTO_MIN + AFI_MIN - $(minuti))) from=$K/fnx_cl_f2.fnx.post_route.dcp to=$K/fnx_cl_f2.fnxenc.post_route.dcp m r=""
  [ $left -ge "$AFI_COPY_MIN" ] || { dice "afi_copia|saltata: restano $left min"; return 0; }
  afi_kit ${AFI_VIVADO_MIN}m "vivado -mode batch -nojournal -log '$D/afi_encrypt.log' -source '$D/file/afi_encrypt.tcl' -tclargs '$from' '$to'" > $D/afi_encrypt.out 2>&1; m=$?
  grep -a '^FNX|' $D/afi_encrypt.out | cut -c1-300 | tee -a $LOG >> $CON
  [ $m = 0 ] && [ -s $to ] || { dice "afi_copia|NON riuscita (codice $m): resta il file in chiaro, già salvo|$(grep -a -m1 '^ERROR' $D/afi_encrypt.out $D/afi_encrypt.log 2>/dev/null | cut -c1-150)"; return 0; }
  for m in a b c hbm; do   # the clocks written in the first package: the kit does not find them by itself
    r+=" --clock_recipe_$m $(tar -xOf $K/fnx.Developer_CL.tar ./to_aws/fnx.manifest.txt | sed -n "s/^clock_recipe_$m=//p")"; done
  # the kit takes the checkpoint with that tag; without Vivado
  afi_kit 5m "./aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell -t fnxenc --package-only$r" > $D/afi_package.out 2>&1 \
    && afi_put 600 save "$FNX_BUCKET" "$CL" fnxenc proved checkpoint && dice "afi_copia|salvata|$(minuti)min" \
    || dice "afi_copia|NON salvata: resta il file in chiaro, già salvo|$(tail -1 $D/afi_package.out 2>/dev/null | cut -c1-150)"; }

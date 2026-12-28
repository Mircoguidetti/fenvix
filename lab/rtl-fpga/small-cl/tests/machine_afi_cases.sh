# The cases of the option FNX_AFI on the synthesis machine. test_commands.py puts them after the framework of core-v4-shell/aws/test_macchina.sh (its fake
# Vivado, its real kit) and runs one case at a time: everything of sulla_macchina.sh is real, and so is the package made by the kit.
# AFI_CASE: the case. FAKE_AWS: the account of fake_aws.py, with the bucket $FNX_BUCKET.
infos() { python3 - "$FAKE_AWS" <<'EOP'
import hashlib, json, os, sys
s = json.load(open(sys.argv[1] + "/state.json"))
for b, x in s["buckets"].items():
    for k in sorted(x["objects"]):
        print("KEY", k)
        if k.endswith(".info"):
            print(open(os.path.join(sys.argv[1], "objects", hashlib.sha256(f"{b}/{k}".encode()).hexdigest())).read())
EOP
}
c=$AFI_CASE; want=proved; copy=no; enc=no; reason=""
case $c in
  chiaro) copy=yes;;
  cifrato) enc=yes;;
  muto) want=nothing; reason="il deposito non si può scrivere: niente sintesi";;
  non_cifrato) want=unproved; reason="cifratura diversa da quella scelta: chiesta yes, trovata no";;
  cifrato_da_solo) want=unproved; enc=yes; reason="cifratura diversa da quella scelta: chiesta no, trovata yes";;
  violata) want=unproved; reason="tempi violati"; export MODO_BUILD=violata;;
  lento) want=unproved; reason="limiti fra i due clock non rispettati";;
  interrotti) want=unproved; reason="i rapporti non sono arrivati in fondo"; export RAPPORTI=lento;;
  frequenza) want=unproved; reason="manca il controllo dei due clock (after the synthesis, $MHZ MHz)";;
  nascosti) want=nothing; enc=yes; reason="the encryption of the sources hides the names";;
  salvataggio) want=nothing; reason="pacchetto NON salvato su S3"; export FNX_AFI_SAVE_S=8 FNX_AFI_LAST_MIN=5000;;
  secondo) want=unproved; reason="pacchetto NON salvato su S3"; export FNX_AFI_SAVE_S=20 FNX_AFI_LAST_MIN=5000;;
  torna) copy=yes; reason="ERRORE|dcp|pacchetto NON salvato su S3"; export FNX_AFI_SAVE_S=20;;          # S3 answers again when the reports begin
  torna_tardi) copy=yes; reason="afi_aspetta|il deposito non risponde, riprovo"; export FNX_AFI_SAVE_S=20;;     # and here after the first save that follows them
  taglia) want=unproved; reason="errore nei rapporti: taglia|il circuito non ha la taglia chiesta: core 11 assente";;
  coda) want=unproved; reason="la coda degli invii non è di 512 posti in 1 core del circuito finito";;
  stadi) want=unproved; reason="gli stadi non sono 14 in 1 core del circuito finito";;
  coda_ignota) copy=yes; reason="afi_coda|contata di 512 posti in 11 core su 12";;          # the pointer of a core has another name
  coda_nascosta) want=unproved; reason="la coda degli invii è scritta solo per 11 core su 12";;      # a queue of 64 behind four other forms
  corsia) want=unproved; reason="la corsia non è quella chiesta (0): contate 8 9 URAM e registri; errore nei rapporti: corsia|il circuito non ha la corsia chiesta: non deve esserci";;      # a lane that nobody asked for
  corsia_ignota) want=unproved; reason="la corsia del circuito finito non è stata contata";;
  forma) copy=yes; reason="rapporti_errore|forma|il circuito non ha la forma chiesta, 12 core"; export FORMA=sbagliata;;      # the mailbox elsewhere: the values are the same
  dopo) copy=yes; reason="afi_pacchetto|la build si è fermata (codice 1) dopo aver scritto il circuito finito";;
  copia) reason="afi_copia|NON riuscita (codice 1): resta il file in chiaro, già salvo";;
  tardi) reason="afi_copia|saltata: restano"; export FNX_COPY_MIN=5000;;
  *) echo "unknown case $c"; exit 1;;
esac
echo $c > $T/afi_case
corri $c
ha $c "$reason"; righe_giuste $c
grep -q '^shutdown -h +1160' $T/freni.log || { echo "WRONG ($c): brakes $(cat $T/freni.log)"; ok=0; }
[ "$(wc -c < $(ls $C/fnx-v4-*/user-data.sh))" -lt 16000 ] || { echo "WRONG ($c): user data too long"; ok=0; }
I=$(infos)
n() { grep -cE "$1" <<<"$I"; }
u=$(n '^KEY dcp/unproved/fnx-[0-9a-f]{12}/fnx.Developer_CL.tar$'); p=$(n '^KEY dcp/fnx-[0-9a-f]{12}/fnx.Developer_CL.tar.info$'); e=$(n '^KEY dcp/fnxenc-[0-9a-f]{12}/fnxenc.Developer_CL.tar.info$'); i=$(n '\.info$')
case $want in proved) w="1 1";; unproved) w="1 0";; nothing) w="0 0";; esac
[ "$u $p" = "$w" ] || { echo "WRONG ($c): $u not proved and $p proved, expected $w"; ok=0; }
[ $e = $([ $copy = yes ] && echo 1 || echo 0) ] && [ $i = $((p + e)) ] || { echo "WRONG ($c): $e encrypted copies, $i .info"; ok=0; }
[ $want = proved ] && { ha $c "FNX|afi_pronto|"; grep -q "^encrypted=$enc$" <<<"$I" && grep -q '^constraints=proved$' <<<"$I" && grep -q '^timing=met$' <<<"$I" || { echo "WRONG ($c): .info"; ok=0; }; }
[ $want = proved ] || { non_ha $c "FNX|afi_pronto|"; ha $c "FNX|ERRORE|"; }
[ $copy = no ] || { grep -q '^encrypted=checkpoint$' <<<"$I" || { echo "WRONG ($c): .info of the copy"; ok=0; }
  tar -xOf $T/af/hdk/cl/examples/fnx_cl_f2/build/checkpoints/fnxenc.Developer_CL.tar ./to_aws/fnxenc.SH_CL_routed.dcp | grep -q '^ENCRYPTED DCP' || { echo "WRONG ($c): the package is not of the encrypted copy"; ok=0; }; }
[ $c = muto ] && non_ha $c "FNX|build_inizio"
[ $c = muto ] || ha $c "FNX|build|codice_"
if [ $c != muto ]; then grep -q "source build_all.tcl.*encrypt=$([ $enc = yes ] && [ $c != cifrato_da_solo ] || [ $c = non_cifrato ] && echo 1 || echo 0) " $T/vivado.log || { echo "WRONG ($c): encryption asked of the kit"; ok=0; }; fi
[ $ok = 1 ] || { cat $C/console; echo "$I"; exit 1; }
echo "AFI CASE OK: $c"

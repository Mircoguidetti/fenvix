"""Writes the AWS commands of the small circuit: the ones of core-v4-shell/aws and f2-exchange-prep/aws, as they are in this working copy, with changes
written here as (old text, new text, how many times). A change that no longer fits is an error, never a guess. Three groups:
  OPTION   the synthesis can leave a file for an FPGA image: FNX_AFI=chiaro|cifrato, FNX_BUCKET. This is what goes, later, into fai_aws.py
  SAVE     save_dcp.sh, make_afi.sh, storage.sh know files that are not proved, and refuse them
  HERE     only for this folder: the changed files are downloaded from here
Without FNX_AFI the commands do what the originals do (tests/test_commands.py compares them call by call).
  python3 make_commands.py                 writes the files of this folder
  python3 make_commands.py --check         exit code 1 if the ones here are not these
  python3 make_commands.py --graft TREE    TREE: a copy of the repository. Applies OPTION at the place of the originals, as the graft will"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LAB = os.path.normpath(os.path.join(HERE, "..", ".."))
CORE, F2X, OURS = "core-v4-shell/aws", "f2-exchange-prep/aws", "small-cl/aws"
ON = '[ -z "${FNX_AFI:-}" ] || '                                                # in front of everything that is only for the option

OPTION = {
    "tetto.sh": [
        ("RAPPORTI_MAX_MIN=60", "RAPPORTI_MAX_MIN=60\nAFI_MIN=60", 1)],
    "lancia.sh": [
        ("#       export FNX_MMCM_CASCADE=1 ",
         "#       export FNX_AFI=chiaro FNX_BUCKET=<deposito di storage.sh>      solo se il file della sintesi deve diventare un'immagine FPGA (o FNX_AFI=cifrato)\n"
         "#       export FNX_MMCM_CASCADE=1 ", 1),
        ("# Non crea chiavi, utenti, porte aperte, bucket o immagini FPGA.\n",
         "# Non crea chiavi, utenti, porte aperte, bucket o immagini FPGA. Con FNX_AFI la macchina ha il permesso di scrivere nel deposito, e basta,\n"
         "# e il tetto si allunga di AFI_MIN minuti.\n", 1),
        ('echo "== 1. file della corsa al commit',
         'FNX_AFI=${FNX_AFI:-} FNX_BUCKET=${FNX_BUCKET:-}\n'
         'case "$FNX_AFI" in ""|chiaro|cifrato) ;; *) echo "ERRORE: FNX_AFI=$FNX_AFI: ci vuole chiaro o cifrato. Se è il nome di un\'immagine rimasto da un altro comando: unset FNX_AFI, e rilancia"; exit 1;; esac\n'
         '[ -z "$FNX_AFI" ] || [[ "$FNX_BUCKET" =~ ^fnx-afi-[a-z0-9]{12}$ ]] || { echo "ERRORE: con FNX_AFI ci vuole il deposito: export FNX_BUCKET=<quello che stampa storage.sh>"; exit 1; }\n'
         'echo "== 1. file della corsa al commit', 1),
        ('for f in $FILE $P/aws/sulla_macchina.sh; do\n',
         '[ -z "$FNX_AFI" ] || FILE+="\n  $P/aws/afi_on_machine.sh\n  $P/aws/afi_encrypt.tcl\n  lab/rtl-fpga/f2-exchange-prep/aws/save_dcp.sh"\n'
         'for f in $FILE $P/aws/sulla_macchina.sh; do\n', 1),
        ("for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN; do", "for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN AFI_MIN; do", 1),
        (". carico/tetto.sh\n", '. carico/tetto.sh\n[ -z "$FNX_AFI" ] || { TETTO_MIN=$((TETTO_MIN + AFI_MIN)); LIMITE_MIN=$((LIMITE_MIN + AFI_MIN)); }\n', 1),
        ("FNX_MMCM_CASCADE=${FNX_MMCM_CASCADE:-0}\n", "FNX_MMCM_CASCADE=${FNX_MMCM_CASCADE:-0}${FNX_AFI:+ FNX_AFI=$FNX_AFI FNX_BUCKET=$FNX_BUCKET}\n", 1),
        ('ATTIVE=$(aws ec2 describe-instances --filters',
         '# il deposito dev\'essere nostro e il permesso pronto prima di accendere: se no la sintesi si paga e il file si perde\n'
         'if [ -n "$FNX_AFI" ]; then\n'
         '  OUT=$(aws s3api get-bucket-tagging --bucket "$FNX_BUCKET" --query "TagSet[?Key==\'$ETI\'].Value | [0]" --output text 2>&1) && [ "$OUT" = f2-exchange ] \\\n'
         '    || { echo "ERRORE: il deposito $FNX_BUCKET non c\'è o non è di storage.sh ($OUT): non accendo niente"; exit 1; }\n'
         '  OUT=$(aws iam get-instance-profile --instance-profile-name fnx-afi-writer --query \'length(InstanceProfile.Roles)\' --output text 2>&1) && [ "$OUT" = 1 ] \\\n'
         '    || { echo "ERRORE: manca il permesso di scrivere nel deposito (profilo fnx-afi-writer: $OUT). Prima storage.sh create: non accendo niente"; exit 1; }\n'
         '  echo "file per l\'immagine FPGA: $FNX_AFI, nel deposito $FNX_BUCKET"\n'
         'fi\n'
         'ATTIVE=$(aws ec2 describe-instances --filters', 1),
        ("args() { # $1 = sottorete\n", 'ETI_AFI=""; [ -z "$FNX_AFI" ] || ETI_AFI=",{Key=fnx-afi,Value=$FNX_AFI}"      # raccogli.sh ne ricava il tetto\nargs() { # $1 = sottorete\n', 1),
        ("{Key=Name,Value=fnx-core-v4-sintesi}]\"\n", "{Key=Name,Value=fnx-core-v4-sintesi}$ETI_AFI]\"\n", 1),
        ('"ResourceType=volume,Tags=[{Key=$ETI,Value=$VAL}]"); }\n',
         '"ResourceType=volume,Tags=[{Key=$ETI,Value=$VAL}]")\n  [ -z "$FNX_AFI" ] || ARGS+=(--iam-instance-profile Name=fnx-afi-writer); }\n', 1)],
    "raccogli.sh": [
        ("for v in TETTO_MIN AVVIO_MIN LIMITE_MIN; do", "for v in TETTO_MIN AVVIO_MIN LIMITE_MIN AFI_MIN; do", 1),
        ("OLTRE=$((AVVIO_MIN+TETTO_MIN))\n", "OLTRE=$((AVVIO_MIN+TETTO_MIN)); TETTO0=$TETTO_MIN LIMITE0=$LIMITE_MIN\n", 1),
        ('  FORZA=""\n',
         "  # una sintesi per un'immagine FPGA (etichetta fnx-afi di lancia.sh) ha AFI_MIN minuti in più. Se AWS non risponde vale il tetto più lungo: non si\n"
         "  # spegne una macchina che sta ancora salvando il suo file\n"
         "  PIU=0; AFI=$(aws ec2 describe-instances --instance-ids $ID --query \"Reservations[0].Instances[0].Tags[?Key=='fnx-afi'].Value | [0]\" --output text 2>/dev/null) || AFI='?'\n"
         "  case \"$AFI\" in chiaro|cifrato|'?') PIU=$AFI_MIN;; esac\n"
         "  TETTO_MIN=$((TETTO0+PIU)) LIMITE_MIN=$((LIMITE0+PIU)) OLTRE=$((AVVIO_MIN+TETTO0+PIU))\n"
         '  FORZA=""\n', 1)],
    "sulla_macchina.sh": [
        ("for v in TETTO_MIN KIT_MAX_MIN; do", "for v in TETTO_MIN KIT_MAX_MIN AFI_MIN; do", 1),
        ("\n# 2. Vivado, Python, kit AWS",
         "\n# solo con FNX_AFI: il file della sintesi va nel deposito. Che si possa scrivere si prova adesso, prima di pagare la build\n"
         "AFI_BUILD=--no-encrypt\n"
         'if [ -n "${FNX_AFI:-}" ]; then . $D/file/afi_on_machine.sh && afi_start || { dice "ERRORE|afi|manca afi_on_machine.sh"; fine afi; }; fi\n'
         "\n# 2. Vivado, Python, kit AWS", 1),
        ("\n# avanzamento di un passo lungo", ON + "afi_key\n\n# avanzamento di un passo lungo", 1),
        ("Senza cifratura: gli errori di sintesi restano leggibili.", "Senza cifratura (tranne FNX_AFI=cifrato): gli errori di sintesi restano leggibili.", 1),
        ("-m xdma_shell --no-encrypt -t fnx", "-m xdma_shell $AFI_BUILD -t fnx", 1),
        ("  [ $rc = 0 ] || copia <(tail -n 15 $D/build.log) build_uscita 15\n", "  [ $rc = 0 ] || copia <(tail -n 15 $D/build.log) build_uscita 15\n  " + ON + "afi_saved $rc\n", 1),
        ('fine "build=$B"', ON + '{ afi_prove; afi_copy; }\nfine "build=$B"', 1)],
    "check_crossings.tcl": [
        ('  if {[llength $shell_reg] != 1 || [llength $core_reg] != 1} { return',
         '  if {![llength $shell_reg] && ![llength $core_reg] && ![llength [get_cells -quiet -hierarchical -filter {NAME =~ *u_crossing*}]]} {\n'
         '    return [list "no name of the crossing can be read: it is not in the circuit, or the encryption of the sources hides the names (xilinx_schematic_visibility)"]\n'
         '  }\n'
         '  if {[llength $shell_reg] != 1 || [llength $core_reg] != 1} { return', 1)],
}

SAVE = {
    "save_dcp.sh": [
        ("#   save_dcp.sh save  <bucket> <CL_DIR> <build tag>     after the build\n",
         "#   save_dcp.sh save  <bucket> <CL_DIR> <build tag> unproved|proved no|yes|checkpoint     after the build\n"
         "#        unproved: goes to dcp/unproved/ and has no .info. proved: the constraints have been checked on the finished circuit, and timing is met\n"
         "#        no|yes|checkpoint: the encryption that was asked for; checkpoint: sources in clear, the finished circuit encrypted afterwards\n", 1),
        ("in check/2|save/4|put/4)", "in check/2|save/6|put/4)", 1),
        ("save <bucket> <CL_DIR> <tag> |", "save <bucket> <CL_DIR> <tag> unproved|proved no|yes|checkpoint |", 1),
        ("# Exit code 0 only if everything is on S3 with the right sha256 (S3 itself compares it).", "# Exit code 0 only if everything is on S3 with the right sha256 (S3 itself compares it); 3: S3 has not taken it, trying again later can help.", 1),
        ("up to 4 times, as long as there is time\n  local i out\n  for i in 1 2 3 4; do", "again and again, as long as there is time: the file has been paid for\n  local i out\n  for ((i = 1; ; i++)); do", 1),
        ('    say "dcp_riprova|$i|', '    [ $i -gt 3 ] && [ $((i % 20)) != 0 ] || say "dcp_riprova|$i|', 1),
        ("  CL=$3; TAG=$4; ", '  [[ "$5 $6" =~ ^(unproved|proved)\\ (no|yes|checkpoint)$ ]] || fail "save: $5 $6"\n  CL=$3; TAG=$4; ', 1),
        ("H=$(sha \"$TAR\"); KEY=dcp/$TAG-${H:0:12}/$TAG.Developer_CL.tar\n",
         "H=$(sha \"$TAR\"); KEY=dcp/$TAG-${H:0:12}/$TAG.Developer_CL.tar; [ \"$5\" = proved ] || KEY=dcp/unproved/${KEY#dcp/}\n"
         "  # a file that is not what was asked for has been paid for anyway: it is saved among those that are not proved, and cannot leave them\n"
         "  if [ $ENCRYPTED = \"${6/checkpoint/no}\" ]; then ENCRYPTED=$6\n"
         "  else w=\"cifratura diversa da quella scelta: chiesta $6, trovata $ENCRYPTED ($PLAIN sorgenti in chiaro su $N)\"; [ \"$5\" = unproved ] || fail \"$w\"; say \"ERRORE|dcp|$w\"; fi\n"
         "  [ \"$5\" = unproved ] || [ $TIMING = met ] || fail \"tempi violati: il file non si può dare per provato\"\n", 1),
        ("|encrypted=$ENCRYPTED ($PLAIN", "|$5|encrypted=$ENCRYPTED ($PLAIN", 1),
        ("  [ $TIMING = met ] || say \"ERRORE|dcp|tempi violati: make_afi.sh lo rifiuta se non lo si forza\"\n", "  [ $TIMING = met ] || say \"ERRORE|dcp|tempi violati: non se ne fa un'immagine\"\n", 1),
        ("  [ $ENCRYPTED = yes ] || say \"ERRORE|dcp|sorgenti non cifrati: AWS non ne fa un'immagine FPGA\"\n", "", 1),
        ("encrypted=%s\\ncl=%s", "encrypted=%s\\nconstraints=proved\\ncl=%s", 1),
        ('  put "$TAR" "$KEY" "$H" && put "$W/info"', '  if [ "$5" = unproved ]; then put "$TAR" "$KEY" "$H" || { say "ERRORE|dcp|pacchetto NON salvato su S3"; exit 3; }; say "dcp_salvato|s3://$B/$KEY|$(( $(date +%s) - T0 )) s"; exit 0; fi\n'
         '  put "$TAR" "$KEY" "$H" && put "$W/info"', 1),
        ('"$(sha "$W/info")" || fail "pacchetto NON salvato su S3"', '"$(sha "$W/info")" || { say "ERRORE|dcp|pacchetto NON salvato su S3"; exit 3; }', 1)],
    "make_afi.sh": [
        ("# FNX_FORZA=si: also a file with violated timing or in clear. The image",
         "# FNX_CHIARO=si: also a file in clear. Violated timing or constraints not proved: never, there is no way to force it. The image", 1),
        ("|| true)\n  if [ -n \"${FNX_DCP:-}\" ]", "| grep -v '^dcp/unproved/' || true)\n  if [ -n \"${FNX_DCP:-}\" ]", 1),
        ('|| die "nel deposito $BUCKET non c\'è nessuna sintesi"', '|| die "nel deposito $BUCKET non c\'è nessuna sintesi con i vincoli provati"', 1),
        ('Scegli con export FNX_DCP=<una di queste>:\n$DCP"', 'Scegli con export FNX_DCP=<una di queste>. Quella con fnxenc è la copia cifrata: serve solo se AWS rifiuta l\'altra.\n$DCP"', 1),
        ("encrypted=$(info encrypted)\n", "encrypted=$(info encrypted)\n  local constraints; constraints=$(info constraints)\n", 1),
        (re.compile(r'  if \[ "\$timing" != met \] .*?\n  fi\n', re.S),
         '  [ "$timing" = met ] && [ "$constraints" = proved ] || die "questa sintesi non va bene per un\'immagine: tempi=$timing, vincoli=${constraints:-non provati}.\n'
         'La FPGA potrebbe sbagliare i conti senza dirlo: non si può forzare."\n'
         '  case "$encrypted" in yes|checkpoint) ;;\n'
         '    no) [ "${FNX_CHIARO:-}" = si ] || die "questo file è in chiaro, e non è sicuro che AWS lo prenda. Provare non costa: export FNX_CHIARO=si, e rilancia";;\n'
         '    *) die "file $DCP.info illeggibile: cifrata=$encrypted";; esac\n'
         '  echo "tempi rispettati, vincoli provati, cifrata=$encrypted"\n', 1),
        ('again make_afi.sh "${FNX_DCP:+FNX_DCP=$FNX_DCP}"', 'again make_afi.sh "${FNX_DCP:+FNX_DCP=$FNX_DCP }${FNX_CHIARO:+FNX_CHIARO=$FNX_CHIARO}"', 1)],
    "storage.sh": [
        ("sed -nE 's|^dcp/[^/]*-", "sed -nE 's|^dcp/(unproved/)?[^/]*-", 1),
        ("([0-9a-f]{12})/.*|\\1|p' <<<\"$k\"", "([0-9a-f]{12})/.*|\\2|p' <<<\"$k\"", 1),
        ('|| builds+="   $k"$\'\\n\'', '|| builds+="   $k$(grep -q ^dcp/unproved/ <<<"$k" && echo "   (vincoli o tempi non provati: non se ne può fare un\'immagine)")"$\'\\n\'', 1)],
}
RAW = "https://raw.githubusercontent.com/Mircoguidetti/fenvix"

HERE_CHANGES = {
    "tetto.sh": [], "check_crossings.tcl": [],
    "lancia.sh": [(f"lab/rtl-fpga/{CORE}/", f"lab/rtl-fpga/{OURS}/", 0), *[(f"$P/aws/{x}", f"lab/rtl-fpga/{OURS}/{x}", 0) for x in
                  ("tetto.sh", "check_crossings.tcl", "sulla_macchina.sh", "afi_on_machine.sh", "afi_encrypt.tcl")],
                  (f"lab/rtl-fpga/{F2X}/save_dcp.sh", f"lab/rtl-fpga/{OURS}/save_dcp.sh", 1)],
    "raccogli.sh": [(f"lab/rtl-fpga/{CORE}/", f"lab/rtl-fpga/{OURS}/", 0)],
    "sulla_macchina.sh": [],
    "save_dcp.sh": [],
    # common.sh stays the one of f2-exchange-prep; the command to run again is the one of this folder
    "make_afi.sh": [("main() {\n  load; ", f"main() {{\n  load; RAW={RAW}/$FNX_SHA/lab/rtl-fpga/{OURS}; ", 1)],
    "storage.sh": [("again make_afi.sh", f"RAW={RAW}/$FNX_SHA/lab/rtl-fpga/{OURS} again make_afi.sh", 1)],
}


def change(text, changes, name):
    for old, new, n in changes:
        if isinstance(old, re.Pattern):
            found, after = len(old.findall(text)), old.sub(lambda _: new, text)
        else:
            found, after = text.count(old), text.replace(old, new)
        if found != n and (n or not found):
            raise SystemExit(f"{name}: «{old if isinstance(old, str) else old.pattern}» is there {found} times, not {n or 'at least once'}")
        text = after
    return text


def original(name):
    folder = CORE if name in OPTION else F2X
    with open(os.path.join(LAB, folder, name)) as f:
        return folder, f.read()


def make(name):
    folder, text = original(name)
    text = change(text, (OPTION if name in OPTION else SAVE)[name], name)
    text = change(text, HERE_CHANGES[name], name)
    note = f"# Made by small-cl/aws/make_commands.py from {folder}/{name}: not to be changed by hand.\n"
    return re.sub(r"\A(#!.*\n)?", lambda m: m[0] + note, text, count=1)


def write(path, text):
    with open(path, "w") as f:
        f.write(text)


def graft(tree):
    lab = os.path.join(tree, "lab", "rtl-fpga")
    if os.path.realpath(lab) == os.path.realpath(LAB):
        raise SystemExit("--graft: not on this working copy")
    for group, folder in ((OPTION, CORE), (SAVE, F2X)):
        for name, changes in group.items():
            path = os.path.join(lab, folder, name)
            with open(path) as f:
                text = f.read()
            write(path, change(text, changes, name))
    for name in ("afi_on_machine.sh", "afi_encrypt.tcl"):
        with open(os.path.join(HERE, name)) as f:
            write(os.path.join(lab, CORE, name), f.read())


if __name__ == "__main__":
    if sys.argv[1:2] == ["--graft"]:
        graft(sys.argv[2])
        sys.exit()
    bad = 0
    for name in HERE_CHANGES:
        path, text = os.path.join(HERE, name), make(name)
        if "--check" not in sys.argv:
            write(path, text)
        elif not os.path.exists(path) or open(path).read() != text:
            print("DIFFERENT:", name)
            bad = 1
    print(len(HERE_CHANGES), "files", "checked" if "--check" in sys.argv else "written")
    sys.exit(bad)

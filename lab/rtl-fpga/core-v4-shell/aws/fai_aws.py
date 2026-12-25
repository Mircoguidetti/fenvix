"""I comandi AWS della sintesi di prova del core v4, come copie di quelli di P10 (`fase3/aws`, che non si toccano).

Ogni cambio è scritto qui sotto: (testo di P10, testo nuovo, quante volte c'è). Se il testo di P10 cambia, il programma si ferma
e lo dice. I file fatti stanno nel repository, perché la macchina li scarica da lì.

Uso: python3 fai_aws.py              riscrive i file
     python3 fai_aws.py --controlla  rc 1 se quelli nel repository non sono questi
"""
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.normpath(os.path.join(QUI, '..', '..', '..', '..'))
P10 = os.path.join(QUI, '..', '..', 'fase3', 'aws')
MIO = 'lab/rtl-fpga/core-v4-shell'
SV = [x.strip() for x in open(os.path.join(QUI, '..', 'sorgenti.txt')) if x.strip() and x[0] != '#']
F2 = [f'{MIO}/rtl/fnx_cl_f2.sv', 'lab/rtl-fpga/fase3/f2/fnx_cl_f2_defines.vh']
FILE = [f'{MIO}/aws/tetto.sh', f'{MIO}/aws/rapporti.tcl', *F2, *SV]      # quello che la macchina scarica e controlla
DESIGN = sorted(os.path.basename(x) for x in F2 + SV)                    # quello che finisce in design/ della CL
assert len(set(DESIGN)) == len(DESIGN), 'due file con lo stesso nome'
assert [x for x in DESIGN if 'exchange' in x] and not [x for x in DESIGN if 'anello' in x], 'nei file della CL deve esserci lo scambio vero e non l\'anello'
N = len(FILE)
PIANO10, PIANO = 'docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md', 'docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md'
CARTELLE = f'{MIO}/aws {MIO}/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v'
CARTELLE10 = 'lab/rtl-fpga/fase3/aws lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v'

COLLECT = 'export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/' + f'{MIO}/aws/raccogli.sh | bash'


# prima di qualunque chiamata ad AWS: il circuito che sta per partire ha dentro lo scambio vero? Si guarda il codice, senza i commenti
CIRCUITO = r"""python3 - carico <<'EOP' || { echo "ERRORE: il circuito da spedire non è quello con lo scambio: non accendo niente"; exit 1; }
import glob, re, sys
code = {f.rpartition('/')[2]: re.sub(r'//[^\n]*|/\*.*?\*/', ' ', open(f).read(), flags=re.S) for f in glob.glob(sys.argv[1] + '/*.*v*')}
bad = [] if re.search(r'\bexchange_shell\s+u_exchange\s*\(', code.get('fnx_cl_f2.sv', '')) else ['fnx_cl_f2.sv non contiene lo scambio (exchange_shell u_exchange)']
bad += [f'{m}.sv non è fra i file' for m in ('exchange_shell', 'fnxs_exchange', 'fnxs_send', 'fnxs_receive') if not re.search(rf'\bmodule\s+{m}\b', code.get(m + '.sv', ''))]
bad += [f'{f} è vuoto o non ha un modulo' for f, x in code.items() if f.endswith(('.sv', '.v')) and not re.search(r'\bmodule\s+\w', x)]
bad += [f'{f} vuoto' for f, x in code.items() if not x.strip()]
bad += ['fnx4_core.sv non mette programma e dati nelle URAM'] * (len(re.findall(r'ram_style\s*=\s*"ultra"', code.get('fnx4_core.sv', ''))) != 2)
bad += ['fnx4_cl.sv non ha il reset dei soli core (OCL_RST_CORE)'] * (not re.search(r'\bOCL_RST_CORE\b', code.get('fnx4_cl.sv', '')))
bad += [f'{f} usa ancora l\'anello' for f, x in code.items() if re.search(r'\bfnx4_anello\b', x)]
print('\n'.join('ERRORE: ' + x for x in bad) or 'circuito: lo scambio vero c\'è, l\'anello no')
sys.exit(bool(bad))
EOP
"""


class Tra:
    """tutto il testo da `da` (compreso) ad `a` (escluso)."""

    def __init__(self, da, a):
        self.da, self.a = da, a


# None come numero: tutte le volte, almeno una
CAMBI = {
    'lancia.sh': [
        ('# Fase 3, P10: simulazione della CL con il kit AWS e prima sintesi, su una m7i.4xlarge. Da',
         '# Sintesi di prova del core v4 su una m7i.4xlarge (fatto da fai_aws.py da fase3/aws/lancia.sh: non si cambia a mano). Da', 1),
        (PIANO10, PIANO, 1),
        ('# Copia adattata di lab/rtl-fpga/fase3a/aws/lancia.sh (provato il 20/12; quello non si tocca).\n', '', 1),
        ('$FNX_SHA/lab/rtl-fpga/fase3/aws/', f'$FNX_SHA/{MIO}/aws/', 1),
        ('P=lab/rtl-fpga/fase3\n', f'P={MIO}\n', 1),
        ('fnx-p10-', 'fnx-v4-', None),
        ('fase3-p10', 'core-v4-sintesi', None),
        ('Fase 3, P10: user-data', 'Sintesi del core v4: user-data', 1),
        (Tra('FILE="$P/aws/tetto.sh', 'for f in $FILE $P/aws/sulla_macchina.sh'), 'FILE="' + '\n  '.join(FILE).replace(MIO, '$P') + '"\n', 1),
        (' FNX_SOLO_SIM=${FNX_SOLO_SIM:-0}', '', 1),
        ('for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN; do', CIRCUITO + 'for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN; do', 1),
        ('(XSIM o la sintesi che non compilano)', '(la sintesi che non legge il codice)', 1),
        ("contate dall'accensione come l'allarme (UTC e ora italiana)", "contate dall'accensione come l'allarme", 1),
        (Tra('ora() { echo', 'echo "== 5. attendo'), 'ora() { TZ=Europe/Rome date -d @$((T_L + $1*60)) \'+%d/%m alle %H:%M\'; }   # sempre ora italiana\n', 1),
        ('la corsa finisce dalle $(ora', 'la corsa finisce dal $(ora', 1),
        (Tra('    echo "Ora limite: $(ora', '    exit 0; fi\n  echo'), '    echo "Se raccogli.sh dice \'non ancora finita\', dice anche a che ora rilanciarlo. Ora limite: $(ora $LIMITE_MIN)."\n'
         '    echo "Il $(ora $TETTO_MIN) la macchina si cancella da sola e le righe si perdono. Tutte le ore sono italiane."\n', 1),
        # the command to paste hours later, when CloudShell has forgotten FNX_SHA: also right after the machine is on, because the page can close before the end
        ('prima raccogli.sh"; exit 1', f'prima raccogli.sh, con questo comando:"; echo "{COLLECT}"; exit 1', 1),
        ('(cartella $W)"\n', f'(cartella $W)"\necho "se questa pagina si chiude, la corsa va avanti da sola: si controlla e si raccoglie con questo comando"; echo "{COLLECT}"\n', 1),
        # the run that could not start has a fingerprint too, so that regola.py reads it
        (Tra('{ echo "FNX|INIZIO|', 'EOF\nB=$('), r'''R=\$(echo "FNX|INIZIO|\$(date -u +%FT%TZ)|user-data"; echo "FNX|ERRORE|sulla_macchina.sh mancante o diverso dal commit")
{ echo "\$R"; echo "FNX|FINE|0min|file|righe=3|errori=1|impronta=\$(echo "\$R" | tr -d '\n' | md5sum | cut -c1-12)"; } >> \$CON
''', 1),
        ('    exit 0; fi\n  echo "  ... $((i*30/60)) min"', f'    echo "Il comando per raccogliere, sempre questo:"; echo "{COLLECT}"\n    exit 0; fi\n  echo "  ... $((i*30/60)) min"', 1),
        ('echo "Lancia raccogli.sh adesso (termina la macchina)."', f'echo "Lancia raccogli.sh adesso (termina la macchina):"; echo "{COLLECT}"', 1),
    ],
    'raccogli.sh': [
        ('# Fase 3, P10, corsa su m7i.4xlarge. In', '# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/raccogli.sh: non si cambia a mano). In', 1),
        ('# Copia adattata di lab/rtl-fpga/fase3a/aws/raccogli.sh (provato il 20/12; quello non si tocca). Aspetta', '# Aspetta', 1),
        ('lab/rtl-fpga/fase3/aws/', f'{MIO}/aws/', 3),
        ('fnx-p10-', 'fnx-v4-', None),
        ('fase3-p10', 'core-v4-sintesi', 1),
        ('kit|sim|sim_avanzamento|build_inizio', 'kit|build_inizio', 1),
        # one hour to come back at, never past the limit
        (Tra('    if [ $MIN -ge $LIMITE_MIN ]; then echo "== Siamo', '    continue\n'), r'''    NEXT=$((MIN + 90)); [ $NEXT -lt $PRESTO_MIN ] && NEXT=$PRESTO_MIN; [ $NEXT -gt $LIMITE_MIN ] && NEXT=$LIMITE_MIN
    ora() { TZ=Europe/Rome date -d @$((T_L + $1*60)) '+%d/%m alle %H:%M'; }
    if [ $LETTA = no ] && [ $MIN -lt $LIMITE_MIN ]; then echo "== AWS non dà la console, quindi non si sa se è finita: rilancia questo comando fra 10 minuti."
    elif [ $MIN = 0 ]; then echo "== Ora di accensione non letta: rilancia questo comando fra 10 minuti."
    elif [ $MIN -ge $LIMITE_MIN ]; then echo "== Siamo oltre l'ora limite: rilancia subito questo comando, finché non finisce."
    else echo "== Rilancia questo comando il $(ora $NEXT). Ora limite: $(ora $LIMITE_MIN)."; fi
    [ $MIN = 0 ] || [ $MIN -ge $TETTO_MIN ] || echo "Il $(ora $TETTO_MIN) la macchina si cancella da sola e le righe si perdono. Tutte le ore sono italiane."
''', 1),
        # whenever something is still on, or AWS did not answer, the last words are the command to paste
        ('echo "macchine della corsa non terminate: $(aws ec2', 'N=$(aws ec2', 1),
        ("shutting-down --query 'length(Reservations[].Instances[])' --output text)\"", "shutting-down --query 'length(Reservations[].Instances[])' --output text)\n"
         'echo "macchine della corsa non terminate: ${N:-non letto}"', 1),
        ('echo "file completi in $W (scaricabili da Actions > Download file)"', '[ -z "$IDS" ] || echo "file completi in $W (scaricabili da Actions > Download file; per regola.py: righe-<macchina>.txt)"\n'
         f'[ "$N" = 0 ] || {{ echo "== Una macchina è ancora accesa, o AWS non ha risposto. Il comando da rilanciare, sempre questo:"; echo "{COLLECT}"; }}', 1),
        # the last machine that AWS knows wins over the folders, which may be of an older run or of another region; its name is saved, for when AWS forgets it.
        # If AWS does not answer, nothing is chosen
        (Tra('F=$(ls -t $HOME/fnx-v4-*/istanza.txt', 'echo "cartella: $W'), r'''for i in 1 2 3; do
  L=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL --query 'Reservations[].Instances[].[LaunchTime,InstanceId,State.Name]' --output text) && break
  L=errore; sleep ${FNX_ATTESA_S:-30}; done
[ "$L" = errore ] && { echo "== ELENCO DELLE MACCHINE NON LETTO (errore di AWS): non tocco niente. Rilancia questo comando fra 10 minuti:"
  echo "''' + COLLECT + r'''"; exit 1; }
IDS=$(sort <<<"$L" | awk '$2 ~ /^i-/{x = $2; if ($3 !~ /^(terminated|shutting-down)$/) on = $2} END {print on ? on : x}')   # one that is still on comes first
if [ -n "$IDS" ]; then F=$(grep -lxF "$IDS" $HOME/fnx-v4-*/istanza.txt 2>/dev/null | head -1)
  [ -n "$F" ] || { F=$HOME/fnx-v4-raccolta-$IDS/istanza.txt; mkdir -p ${F%/*}; echo "$IDS" > $F; }
else F=$(ls -t $HOME/fnx-v4-*/istanza.txt 2>/dev/null | head -1); fi
if [ -n "$F" ]; then W=$(dirname $F); IDS=$(cat $F); else W=$HOME; fi
[ -n "$IDS" ] || echo "== AWS non elenca nessuna macchina di questa corsa e qui non c'è la sua cartella. Se il lancio è stato fatto da un'altra regione di CloudShell, si rilancia questo comando da lì. Se il lancio non ha mai scritto \"macchina: i-…\", non è partito niente e si può rifare; se no, non si rilancia la sintesi."
''', 1),
        ('  echo "== RIASSUNTO $ID (da incollare in chat)"\n', r'''  echo "== RIASSUNTO $ID (da incollare in chat)"
  RC=$(righe $ID | sed -n 's/^FNX|INIZIO|.*|commit=\([0-9a-f]*\).*/\1/p' | head -1); C12=${FNX_SHA:-}; C12=${C12:0:12}
  [ -n "$RC" ] && [ -n "$C12" ] && [[ "$RC" != "$C12"* && "$C12" != "$RC"* ]] && echo "ATTENZIONE: ALTRA CORSA: queste righe sono della corsa con commit $RC, non di quella con commit $C12" | tee $W/altra-$ID.txt || : > $W/altra-$ID.txt
  { cat $W/altra-$ID.txt; righe $ID; } > $W/righe-$ID.txt; rm -f $W/altra-$ID.txt   # the file to download says it too
''', 1),
        ('{ echo "ERRORE: tetto.sh illeggibile ($v)"; exit 1; }', f'{{ echo "ERRORE: tetto.sh non scaricato o illeggibile ($v). Rilancia questo comando fra 10 minuti:"; echo "{COLLECT}"; exit 1; }}', 1),
        ('le righe della corsa sono perse"; fi\n', 'le righe della corsa sono perse. Se sono già state raccolte da un\'altra regione di CloudShell, il file righe-$ID.txt è lì. Non si rilancia la sintesi"; fi\n', 1),
        # from the first FNX| of the line, not from the last one
        ("righe() { grep -a 'FNX|' $W/console-$1.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' |", "righe() { LC_ALL=C grep -ao 'FNX|.*' $W/console-$1.txt 2>/dev/null |", 1),
    ],
    'sulla_macchina.sh': [
        ('# Fase 3, P10: gira', '# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/sulla_macchina.sh: non si cambia a mano): gira', 1),
        (PIANO10, PIANO, 1),
        ('§4. Prima la simulazione della CL con il kit AWS (XSIM), poi la build', '§5. La build', 1),
        ('# FNX_SOLO_SIM (1 = niente build, piano B della §7). Solo', '# Solo', 1),
        ('[ $N -ge 11 ] || { dice "ERRORE|solo $N file nelle impronte (attesi 11)"', f'[ $N -ge {N} ] || {{ dice "ERRORE|solo $N file nelle impronte (attesi {N})"', 1),
        ('CL_MAX_MIN SIM_MAX_MIN BUILD_MAX_MIN', 'CL_MAX_MIN BUILD_MAX_MIN', 1),
        ('SIM_OK=si; PYV=', 'PYV=', 1),
        (': simulazione saltata, la build va avanti"; SIM_OK=no; rm', ': la build va avanti"; rm', 1),
        ('su $LFS_TOT): simulazione saltata, la build va avanti (non legge i file delle IP)"; SIM_OK=no; fi',
         'su $LFS_TOT): la build va avanti (non legge i file delle IP)"; fi', 1),
        ('niente simulazione né build', 'niente build', 1),
        ('che build_all.tcl vuole: né simulazione né build. Con i soli puntatori LFS la build va avanti\n# (non legge i file delle IP), la simulazione no.',
         'che build_all.tcl vuole: niente build. Con i soli puntatori LFS la build va avanti\n# (non legge i file delle IP).', 1),
        ('[ -f $CL/verif/scripts/Makefile.tests ] && ', '', 1),
        ('for f in fnx_cl_f2.sv fnx_cl_f2_defines.vh fnx_cl.sv fnx_macchina.sv fnx_nodo.sv fnx_core.sv rf_diviso_rete256_lutram.v; do',
         f'for f in {" ".join(DESIGN)}; do', 1),
        (Tra('cp $D/file/fnx_cl_f2_base_test.sv', 'dice "cl|$CL|design:'), '', 1),
        ("|traccia $(head -1 $D/traccia.txt)|$(minuti)min", '|$(minuti)min', 1),
        # una riga FNX è lunga al più 300: l'elenco dei file ne prende più d'una
        (r'''|design: $(cd $CL/design && ls | tr '\n' ' ')|$(minuti)min"''', r'''|$(minuti)min"
(cd $CL/design && ls | tr '\n' ' ' | fold -sw 240; echo) | while read -r r; do dice "design|$r"; done''', 1),
        (Tra('# 4. simulazione: make del kit', '# 5. build di AWS'), '', 1),
        ('# 5. build di AWS', '# 4. build di AWS', 1),
        # prima gli errori e gli avvisi di posto e instradamento: sono quelli che cambiano il risultato
        ("copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $CL/build/scripts/fnx.vivado.log 2>/dev/null) build_errore 15",
         "copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $CL/build/scripts/fnx.vivado.log 2>/dev/null | awk '/^ERROR/{print; next} /\\[(Route|Place) /{a[m++] = $0; next} {r[n++] = $0} END {for (i = 0; i < m; i++) print a[i]; for (i = 0; i < n; i++) print r[i]}') build_errore 15", 1),
        (Tra('if [ "${FNX_SOLO_SIM:-0}" = 1 ]', '  dice "build_inizio|'), 'if true; then\n', 1),
        ('# 6. rapporti sui DCP', '# 5. rapporti sui DCP', 1),
        ("# la riga Slack dei 10 percorsi",
         "# le risorse pezzo per pezzo, dalla gerarchia: nome | modulo | LUT | logica | LUTRAM | SRL | FF | RAMB36 | RAMB18 | ...; dei 64 core uno solo\n"
         "copia <(awk -F'|' '{ n = $2; gsub(/ /, \"\", n) } n ~ /^(Instance|u_exchange|u_fnx|u_m|u_m4|u_passo|u_raccolta|u_consegna|g_core\\[0\\]\\.u_core|u_rf|u_alu|g_core\\[0\\]\\.u_nodo)$/ && !v[n]++' "
         "$D/rapporti/util_pezzi.rpt 2>/dev/null | tr -s ' ') util_pezzi 20\n# la riga Slack dei 10 percorsi", 1),
        ('fine "sim=$SIM|build=$B"', 'fine "build=$B"', 1),
        # so that regola.py can tell a run from one with a damaged line
        ('|errori=$e"\n', '|errori=$e|impronta=$(grep -a \'^FNX|\' $LOG | LC_ALL=C tr -s \'\\t \' \' \' | LC_ALL=C sed \'s/[^ -~]//g; s/ *$//\' | tr -d \'\\n\' | md5sum | cut -c1-12)"\n', 1),
    ],
    'costo.py': [('# Fase 3, P10: costo', '# Sintesi di prova del core v4 (copia di fase3/aws/costo.py, fatta da fai_aws.py): costo', 1)],
    'costo.awk': [],
    'test_aws_finto.sh': [
        ('# Fase 3, P10: prova', '# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/test_aws_finto.sh: non si cambia a mano): prova', 1),
        ('chiamata vera). Copia adattata di lab/rtl-fpga/fase3a/aws/test_aws_finto.sh (quello non si tocca) con i casi in più',
         'chiamata vera), con i casi in più', 1),
        (f'({PIANO10} §6.1)', 'di P10', 1),
        ('fnx-p10-', 'fnx-v4-', None),
        ('fase3-p10', 'core-v4-sintesi', None),
        ('lab/rtl-fpga/fase3/aws/', f'{MIO}/aws/', None),
        ('252', '220', None),
        ('1260', '1100', None),
        ('1274', '1114', None), ('1276', '1116', None), ('1280', '1120', None), ('1230', '1070', None),
        (' FNX_SOLO_SIM=0', '', 1),
        ('controlla "$O" "lancia raccogli.sh anche fra circa 2 ore', f'FNX_SHA=locale; controlla "$O" "{COLLECT}" comando-raccolta\n'
         '[ "$(grep -c "^export FNX_SHA=locale; curl .*raccogli.sh | bash$" <<<"$O")" = 2 ] || { echo "MANCA: comando di raccolta subito dopo il lancio"; ok=0; }\n'
         # the address in the printed command is a file of this repository
         'F=$(grep -m1 "^export FNX_SHA=" <<<"$O"); F=${F#*fenvix/locale/}; [ -f "$RADICE/${F% | bash}" ] || { echo "ERRATO: non è nel repo: ${F% | bash}"; ok=0; }\n'
         'O2=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O2" "prima raccogli.sh, con questo comando" secondo-lancio; controlla "$O2" "$F" secondo-lancio\n'
         'mkdir -p $T/home/fnx-v4-1; for I in $T/home/fnx-v4-*/istanza.txt; do echo i-0vecchia > $I; done; O2=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O2" "fnx-v4-raccolta-i-0finto  macchine: i-0finto" cartella-vecchia\n'
         # after it is terminated it is still the last run; lines of another commit are said to be so
         'echo terminated > $T/stato; printf "FNX|INIZIO|x|commit=0123456789ab|y\\nFNX|FINE|9min|righe=2|errori=0\\n" > $T/console; O2=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O2" "macchine: i-0finto" ultima-corsa\n'
         'controlla "$O2" "ALTRA CORSA: queste righe sono della corsa con commit 0123456789ab, non di quella con commit locale" altra-corsa\n'
         'head -1 $T/home/fnx-v4-raccolta-i-0finto/righe-i-0finto.txt | grep -q "ALTRA CORSA" || { echo "MANCA: altra corsa nel file da scaricare"; ok=0; }\n'
         'O2=$(corri env FNX_LOCALE=$T bash $QUI/raccogli.sh 2>/dev/null); [ "$(tail -1 <<<"$O2" | cut -c1-23)" = "export FNX_SHA=locale; " ] || { echo "MANCA: comando se tetto.sh non arriva"; ok=0; }\n'
         'O2=$(corri env FNX_SHA=0123456789abcdef bash $QUI/raccogli.sh 2>&1); grep -q "ALTRA CORSA" <<<"$O2" && { echo "ERRATO: stessa corsa detta altra"; ok=0; }\n'
         'controlla "$O" "lancia raccogli.sh anche fra circa 2 ore', 1),
        ('prima-limite\n', f'prima-limite; controlla "$O" "{COLLECT}" comando-raccolta-2\n', 1),
        ("# caso 3: raccogli mentre",
         "grep -qF 'ResourceType=volume,Tags=[{Key=fnx-prova,Value=core-v4-sintesi}]' $T/chiamate.log || { echo \"MANCA: etichetta del disco\"; ok=0; }\n"
         "grep -q 'Name=instance-state-name,Values=pending,running,stopping,stopped' $T/chiamate.log || { echo \"MANCA: stati della macchina già accesa\"; ok=0; }\n"
         "# caso 3: raccogli mentre", 1),
        ('[ $n = 11 ] || { echo "ERRATO: $n impronte invece di 11"', f'[ $n = {N} ] || {{ echo "ERRATO: $n impronte invece di {N}"', 1),
        ('presto 360 min, limite 1215, tetto 1275', 'presto 330 min, limite 1055, tetto 1115', 1),
        ('"dalle 23/12 14:00 UTC (15:00 in Italia)"', '"dal 23/12 alle 14:30 in poi"', 1),
        ('24/12 04:15 UTC (05:15 in Italia)', '24/12 alle 02:35', 1),
        ('"fino a 24/12 05:15 UTC (06:15 in Italia)"', '"Il 24/12 alle 03:20 la macchina si cancella da sola"', 1),
        ('(23/12 10:00 UTC (11:00 in Italia))', '(23/12 alle 11:00)', 1),
        ("Rilancia raccogli.sh fra un'ora o due (ora limite: 1215 min dall'accensione, cioè fra 615 min)", 'Rilancia questo comando il ', 1),
        ("oltre l'ora limite: rilancia raccogli.sh subito", "oltre l'ora limite: rilancia subito questo comando", 1),
        ('*describe-instances*) cat $T/stato >/dev/null 2>&1 && echo i-0finto;;', '*describe-instances*) cat $T/stato >/dev/null 2>&1 && echo 2026-12-23T08:00:00+00:00 i-0finto \\$(cat $T/stato); exit 0;;', 1),
        (CARTELLE10, CARTELLE, 1),
        # the circuit to be sent is not the one with the exchange: it stops before any call to AWS
        ('# caso 17: raccogli.sh con la macchina già', r'''# caso 16b: circuito senza lo scambio vero -> si ferma prima di chiamare AWS: il top vecchio, lo scambio in un commento (di riga e di
# blocco), l'involucro vecchio con l'anello, il ponte e il core vecchi, file vuoti. Con i file giusti la stessa copia parte
X=$RADICE/lab/rtl-fpga; S=lab/rtl-fpga/core-v4-shell; TOP=$S/rtl/fnx_cl_f2.sv
for c in giusto top-vecchio riga blocco anello ponte core vuoto skid crc; do
  rm -rf $R2/lab; (cd $RADICE && tar cf - ''' + CARTELLE + r''') | tar xf - -C $R2
  case $c in top-vecchio) cp $X/fase3/f2/fnx_cl_f2.sv $R2/$TOP;; riga) sed -i 's,^  exchange_shell u_exchange,  // &,' $R2/$TOP;; blocco) sed -i 's,^  exchange_shell u_exchange.*,  /* & */,' $R2/$TOP;;
    anello) cp $X/cl-v4-exchange/frozen/before/fnx4_per_cl.sv $R2/$S/rtl/;; ponte) cp $X/cl-v4-exchange/frozen/before/fnx4_cl.sv $R2/$S/rtl/;;
    core) cp $X/cl-v4-exchange/frozen/before/fnx4_core.sv $R2/lab/rtl-fpga/core-v4/rtl/;; vuoto) : > $R2/lab/rtl-fpga/scambio-pcim/rtl/fnxs_send.sv;;
    skid) : > $R2/lab/rtl-fpga/exchange-shell/rtl/exchange_skid.sv;; crc) : > $R2/lab/rtl-fpga/scambio-pcim/rtl/fnxs_crc.svh;; esac
  pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(AWS_REGION=eu-south-1 HOME=$T/home PATH=$T/bin:$PATH FNX_SHA=locale FNX_LOCALE=$R2 bash $QUI/lancia.sh 2>&1); rc=$?
  if [ $c = giusto ]; then controlla "$O" "lo scambio vero c'è, l'anello no" circuito-$c; controlla "$O" "CORSA PARTITA" circuito-$c
  else controlla "$O" "non accendo niente" circuito-$c; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] || { echo "ERRATO (circuito-$c): codice $rc, o chiamato aws"; ok=0; }; fi
done
# caso 17: raccogli.sh con la macchina già''', 1),
    ],
    'test_macchina.sh': [
        ('# Fase 3, P10: prova', '# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/test_macchina.sh: non si cambia a mano): prova', 1),
        (f'({PIANO10} §6.2)', '', 1),
        ('/tmp/p10-macchina.XXXX', '/tmp/v4-macchina.XXXX', 1),
        (CARTELLE10, CARTELLE, None),
        ('lab/rtl-fpga/fase3/aws/', f'{MIO}/aws/', None),
        ('proc report_utilization {args} {', 'proc report_utilization {args} {\n'
         '  if {[lsearch $args -hierarchical] >= 0} { set fd [open [lindex $args end] w]; set r {fnx_cl_f2 WRAPPER/CL u_exchange u_fnx u_m u_m4}\n'
         '    for {set k 0} {$k < 64} {incr k} { lappend r "g_core\\[$k\\].u_core" u_alu u_rf cp0 "g_core\\[$k\\].u_nodo" }; lappend r u_consegna u_passo u_raccolta\n'
         '    foreach n $r { puts $fd "|         $n |  mod |  1271 |" }; close $fd; return }', 1),
        ('echo "CRITICAL WARNING: [Constraints 18-1056] finto" > $LOGF',
         '{ for k in $(seq 20); do echo "CRITICAL WARNING: [Constraints 18-1056] finto"; done; echo "CRITICAL WARNING: [Route 35-7] finto"; } > $LOGF', 1),
        (Tra('proc get_timing_paths {args}', 'proc get_clocks {args}'), '''proc report_route_status {args} {
  if {[set i [lsearch $args -file]] >= 0} { set fd [open [lindex $args $i+1] w]; puts $fd "  # of routable nets... : 9 :"; close $fd; return }
  return [expr {[lindex $args end] eq "ROUTED_FULLY"}] }
proc get_cells {args} { set r {}
  foreach n {u_passo/t_reg u_raccolta/riga_reg g_core\\[0\\].u_core/cas_q_reg g_core\\[0\\].u_core/st_val_reg\\[2\\]
    g_core\\[0\\].u_core/im_reg_uram_0 g_core\\[0\\].u_core/mem_reg_uram_0} { lappend r WRAPPER/CL/u_fnx/u_m/u_m4/$n }
  return [linsert $r 0 WRAPPER/CL/u_exchange/u_x/u_send/st_reg WRAPPER/IO_SHIM/x_reg] }
proc get_pins {args} { return pin }
proc get_timing_paths {args} { return s1 }
''', 1),
        ("  if {$o eq \"h1\"} { return 0.021 }\n", "  if {$p eq \"NAME\"} { return $o }\n  if {$p eq \"REF_NAME\"} { return [expr {[string match *_uram_* $o] ? \"URAM288\" : \"FDRE\"}] }\n  if {$p eq \"LOGIC_VALUE\"} { return zero }\n", 1),
        ('return u_m/nodo_3/r_q_reg/C', 'return WRAPPER/CL/u_fnx/u_m/u_m4/u_passo/t_reg/C', 1),
        ('return u_m/nodo_4/d_reg/D', 'return WRAPPER/CL/u_fnx/u_m/u_m4/u_raccolta/riga_reg/D', 1),
        ('FNX_SOLO_USERDATA=1 FNX_CARTELLA=$C FNX_SOLO_SIM=${SOLO_SIM:-0} \\', 'FNX_SOLO_USERDATA=1 FNX_CARTELLA=$C \\', 1),
        ('tutto passa fallisce tempi rapporti_tempo violata fino_phys_opt rotta solo_sim py_collegamento', 'tutto passa tempi rapporti_tempo violata fino_phys_opt rotta py_collegamento', 1),
        ('FNX|file|11 file', f'FNX|file|{N} file', 1),
        # the last check of every case: its lines, as raccogli.sh prints them, give the right verdict in regola.py
        ('fatto() { [', '''verdict() { local want got A=$RADICE/''' + MIO + '''
  case $1 in tempi|fino_phys_opt) want='NON RIESCE';; ip_assenti|wget_no|sha|file_tempo|file) want='SENZA NUMERI';; rapporti_tempo|rotta) want='NON SI DECIDE NIENTE';; *) want=V4;; esac
  cp $C/console $C/console-x.txt
  got=$(W=$C; eval "$(grep '^righe()' $A/aws/raccogli.sh)"; righe x > $C/run.txt; python3 $A/regola.py --corsa $C/run.txt 2>&1)
  grep -q "^$want: " <<<"$got" || { echo "WRONG ($1): expected $want, regola.py says: $got"; ok=0; okc=0; }; }
fatto() { verdict $1; [''', 1),
        ('ha passa "design: cl_id_defines.vh fnx_cl.sv fnx_cl_f2.sv fnx_cl_f2_defines.vh fnx_core.sv fnx_macchina.sv fnx_nodo.sv rf_diviso_rete256_lutram.v"\n'
         '  ha passa "traccia FNXTRACCIA 1 8077"\n'
         '  ha passa "FNX|sim_avanzamento|"; ha passa "FNX|sim|esito=PASS|codice=0|"; ha passa "FINE|errori=0|ops=8077/8077|protocollo=0"\n',
         '''[ "$(grep '^FNX|design|' <<<"$CONS")" = "$(printf '%s\\n' ''' + ' '.join(sorted(['cl_id_defines.vh', *DESIGN])) + ''' | tr '\\n' ' ' | fold -sw 240 | sed 's/ *$//; s/^/FNX|design|/')" ] '''
         '''|| { echo "ERRATO (passa): file del circuito"; ok=0; okc=0; }\n'''
         '  non_ha passa "FNX|sim"\n', 1),
        ('FNX|tempi|post_route|wns_ns=-0.250|whs_ns=0.021', 'FNX|tempi|post_route', 1),
        ('  ha passa "FNX|percorso|peggiore|gruppo=clk_main_a0|slack_ns=-0.250|richiesto_ns=4.000|fmax_mhz=235.3|livelli=12|dati_ns=4.100"\n'
         '  ha passa "FNX|percorso_da|clk_main_a0|u_m/nodo_3/r_q_reg/C"; ha',
         '  ha passa "FNX|percorso|solo_v4 -> raccolta|slack_ns=-0.250|richiesto_ns=4.000|mhz=235.3|livelli=12|dati_ns=4.100"\n'
         '  ha passa "FNX|da_a|solo_v4 -> raccolta|u_m/u_m4/u_passo/t_reg/C -> u_m/u_m4/u_raccolta/riga_reg/D"\n'
         '  ha passa "FNX|pezzi|alu=1 cassetta=1 exchange=1 memoria=1 passo=1 programma=1 raccolta=1"; ha passa "FNX|memorie|core contati=1|URAM per core: 1 core con 2 (programma 1, dati 1)"; ha passa "FNX|generale|solo_v4|1 arrivi|"; ha passa "FNX|regola|finale|S=235.3|oggi=235.3|scambio=235.3|memoria=235.3|host=?|conto_pezzi=100.00%|conto_severo=100.00%|errori=0|post_route: collegato tutto"\n'
         '  ha passa "FNX|build_errore|CRITICAL WARNING: [Route 35-7] finto"\n'
         '  ha passa "FNX|util_pezzi|| g_core[0].u_core | mod | 1271 |"; non_ha passa "g_core[1].u_core"\n'
         '  [ "$(grep -c "^FNX|util_pezzi|" <<<"$CONS")" = 11 ] && for p in u_rf u_alu u_passo u_raccolta u_consegna u_exchange; do ha passa "FNX|util_pezzi|| $p |"; done || { echo "ERRATO (passa): righe util_pezzi"; ok=0; okc=0; }\n  ha', 1),
        ('"|sim=PASS|build=codice_0|"; righe_giuste passa', '"min|build=codice_0|"; righe_giuste passa', 1),
        (Tra('  # il kit al posto giusto: test e file', '  grep -q "^vivado -mode batch -source build_all.tcl'), '', 1),
        (Tra('  [ "$(cat $T/waves_usato.tcl)" =', '  # freni: solo quelli'), '', 1),
        ('shutdown -h +1260', 'shutdown -h +1100', 1),
        (Tra('if vuole fallisce; then', 'if vuole tempi; then'), '', 1),
        ('simulazione e build fermate', 'build fermata', 1),
        ('s/^SIM_MAX_MIN=.*/SIM_MAX_MIN=0.1/; ', '', 1),
        ('MODO_SIM=lenta ', '', 1),
        ('  ha tempi "FNX|sim|esito=TEMPO_SCADUTO|codice=124|"; ha tempi "FNX|sim_ultima|AVANZAMENTO|ops=403/8077"\n', '', 1),
        ('FNX|tempi|post_place|"', 'FNX|tempi|post_place"', 1),
        ('"|sim=PASS|build=codice_0|"; righe_giuste rapporti_tempo', '"min|build=codice_0|"; righe_giuste rapporti_tempo', 1),
        ('FNX|tempi|post_route.VIOLATED|wns_ns=-0.250', 'FNX|tempi|post_route.VIOLATED', 1),
        ('FNX|tempi|post_phys_opt|"', 'FNX|tempi|post_phys_opt"', 2),
        (Tra('if vuole solo_sim; then', 'if vuole py_collegamento; then'), '', 1),
        ('ha py_collegamento "FNX|sim|esito=PASS"', 'ha py_collegamento "FNX|build|codice_0|"', 1),
        ('ha py_dnf "FNX|sim|esito=PASS"', 'ha py_dnf "FNX|build|codice_0|"', 1),
        ('(python3 = 3.6): simulazione saltata, la build va avanti', '(python3 = 3.6): la build va avanti', 1),
        ('  ha py_nessuno "FNX|salto|simulazione"; ha py_nessuno "FNX|build|"; ha py_nessuno "FNX|tempi|post_route|"\n'
         '  ha py_nessuno "|sim=saltata|"; righe', '  ha py_nessuno "FNX|build|"; ha py_nessuno "FNX|tempi|post_route"; righe', 1),
        ('ha lfs "FNX|salto|simulazione"; ', '', 1),
        ('ha wget "FNX|sim|esito=PASS"', 'ha wget "FNX|build|codice_0|"', 1),
        ('lab/rtl-fpga/fase3/rtl/fnx_core.sv', 'lab/rtl-fpga/core-v4/rtl/fnx4_core.sv', 2),
    ],
}


def fai(nome):
    t = open(os.path.join(P10, nome)).read()
    for vecchio, nuovo, n in CAMBI[nome]:
        if isinstance(vecchio, Tra):
            assert t.count(vecchio.da) == 1, f'{nome}: «{vecchio.da}» c\'è {t.count(vecchio.da)} volte'
            i = t.index(vecchio.da)
            j = t.index(vecchio.a, i)
            t = t[:i] + nuovo + t[j:]
            continue
        c = t.count(vecchio)
        assert c == n if n else c, f'{nome}: «{vecchio}» c\'è {c} volte, attese {n or "almeno 1"}'
        t = t.replace(vecchio, nuovo)
    if nome in ('lancia.sh', 'raccogli.sh', 'sulla_macchina.sh'):            # niente avanzi di P10 nei comandi veri
        resto = [x for x in t.splitlines() if re.search(r'p10|P10|\bsim\b|SIM|XSIM|simulazione|fase3/(aws|rtl/fnx_(macchina|core))|traccia', x)
                 and 'fatto da fai_aws.py' not in x]
        assert not resto, f'{nome}: resta {resto}'
    return t


if __name__ == '__main__':
    male = 0
    for nome in CAMBI:
        t, f = fai(nome), os.path.join(QUI, nome)
        if '--controlla' in sys.argv:
            if not os.path.exists(f) or open(f).read() != t:
                print(f'DIVERSO: {nome}')
                male = 1
        else:
            with open(f, 'w') as g:
                g.write(t)
    for f in FILE:
        assert os.path.exists(os.path.join(RADICE, f)), f
    print(f'{len(CAMBI)} file {"controllati" if "--controlla" in sys.argv else "fatti"}, {N} file della corsa')
    sys.exit(male)

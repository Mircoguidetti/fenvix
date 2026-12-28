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
F2 = [f'{MIO}/rtl/fnx_cl_f2.sv', f'{MIO}/rtl/fnx4_sizes.vh', f'{MIO}/rtl/fnxk_clock_cfg.vh', 'lab/rtl-fpga/fase3/f2/fnx_cl_f2_defines.vh']
CLOCK = [f'{MIO}/aws/{x}' for x in ('make_clock.py', 'kit_clock.py', 'check_crossings.tcl')]     # la macchina ci scrive la frequenza chiesta e i vincoli di Vivado
FILE = [f'{MIO}/aws/tetto.sh', f'{MIO}/aws/rapporti.tcl', *CLOCK, *F2, *SV]      # quello che la macchina scarica e controlla
DESIGN = sorted(os.path.basename(x) for x in F2 + SV)                    # quello che finisce in design/ della CL
assert len(set(DESIGN)) == len(DESIGN), 'due file con lo stesso nome'
assert [x for x in DESIGN if 'exchange' in x] and not [x for x in DESIGN if 'anello' in x], 'nei file della CL deve esserci lo scambio vero e non l\'anello'
N = len(FILE)
PIANO10, PIANO = 'docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md', 'docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md'
CARTELLE = f'{MIO}/aws {MIO}/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v'
CARTELLE10 = 'lab/rtl-fpga/fase3/aws lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v'

COLLECT = 'export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/' + f'{MIO}/aws/raccogli.sh | bash'


# spazio che serve, da Yosys: per ogni core e una volta sola. Block RAM: cassetta nelle Block RAM o nelle LUT. LUT: secondo la coda e la cassetta.
# cl-v4-merge/space_large.py controlla che siano quelli che misura lui, entro il 2 %: una forma vicina al 100 % può non starci anche se qui passa
BRAM_CORE, BRAM_FISSE = {'bram': 4.5, 'lut': 4}, 102
LUT_CORE, LUT_FISSE = {('256', 'bram'): 2220, ('512', 'bram'): 2340, ('256', 'lut'): 2450, ('512', 'lut'): 2580}, 33000
# la corsia e i suoi due passaggi con i core (lane-circuit/results/space.txt: 25.782 LUT, e 54.930 per 306 core)
CORSIA_URAM, CORSIA_LUT, CORSIA_LUT_CORE = 8, 26000, 180
LUT_LIBERE = 1034432                                            # che la shell di AWS ci lascia, contate da Vivado il 24/12

# la taglia della macchina da costruire: qui non ci sono valori di serie, perché una sintesi pagata con quelli sbagliati è da rifare
TAGLIA = r"""python3 - <<'EOP' || { echo "ERRORE: la taglia della macchina, la forma dei core o la loro frequenza manca o non va bene: non accendo niente"; exit 1; }
import os, re, sys
cosa = dict(FNX_CORE_X='core in orizzontale', FNX_CORE_Y='core in verticale', FNX_PAROLE='parole di memoria per core', FNX_MASCHERA='core con la memoria, come li stampa memory_mask.py', FNX_MHZ='frequenza dei core in MHz',
            FNX_CODA='posti nella coda degli invii di un core: 256 o 512', FNX_CASSETTA='dove sta la cassetta di un core: lut o bram',
            FNX_STADI='stadi di un core, da 3 a 14: gli stessi con cui si è compilato il programma',
            FNX_CORSIA='1 se la macchina ha la corsia, 0 se non ce l\'ha: come nel programma')
v = {k: os.environ.get(k, '') for k in cosa}
bad = [f'manca {k} ({x}), con export' for k, x in cosa.items() if not v[k]]
bad += [f'{k}={x}: ci vuole un numero' for k, x in v.items() if x and k in ('FNX_CORE_X', 'FNX_CORE_Y', 'FNX_PAROLE') and not re.fullmatch(r'[1-9][0-9]{0,5}', x)]
m = re.fullmatch(r"2048'h([0-9a-f]{1,512})", v['FNX_MASCHERA'])
bad += [f"FNX_MASCHERA={v['FNX_MASCHERA'][:40]}: ci vuole 2048'h e poi cifre esadecimali minuscole"] * (not m and bool(v['FNX_MASCHERA']))
bad += [f"FNX_MHZ={v['FNX_MHZ']}: ci vuole un numero con al più un decimale, come 200 o 187.5"] * (not re.fullmatch(r'[1-9][0-9]{2}([.][1-9])?', v['FNX_MHZ']) and bool(v['FNX_MHZ']))
for k, vale in dict(FNX_CODA=('256', '512'), FNX_CASSETTA=('lut', 'bram'), FNX_CORSIA=('0', '1')).items():
    bad += [f'{k}={v[k]}: ci vuole {" o ".join(vale)}'] * (v[k] not in ('', *vale))
bad += [f"FNX_STADI={v['FNX_STADI']}: ci vuole un numero da 3 a 14"] * (v['FNX_STADI'] not in ('', *map(str, range(3, 15))))
c = os.environ.get('FNX_MMCM_CASCADE', '')
bad += [f'FNX_MMCM_CASCADE={c}: ci vuole 1, oppure niente'] * (c not in ('', '0', '1'))
if not bad:
    x, y, w, mask = int(v['FNX_CORE_X']), int(v['FNX_CORE_Y']), int(v['FNX_PAROLE']), int(m[1], 16)
    corsia = v['FNX_CORSIA'] == '1'
    con, uram = bin(mask).count('1'), x * y + bin(mask).count('1') * max(1, w // 16384) + @CORSIA_URAM@ * corsia
    bad += [f'{x} x {y} core: al massimo 255 per lato e 2048 in tutto'] * (x > 255 or y > 255 or x * y > 2048)
    bad += [f'{x} x {y} core: con la corsia al massimo 2047'] * (corsia and x * y == 2048)
    bad += [f'{v["FNX_STADI"]} stadi: con la corsia ce ne vogliono almeno 5'] * (corsia and int(v['FNX_STADI']) < 5)
    bad += [f'{w} parole per core: ci vuole una potenza di 2 fra 1024 e 32768'] * (w not in [1024 << k for k in range(6)])
    bad += [f'la maschera nomina il core {mask.bit_length() - 1}, ma i core sono {x * y}'] * (mask >> (x * y) != 0)
    bad += ['la maschera non dà la memoria a nessun core'] * (not mask)
    coda, cassetta = v['FNX_CODA'], v['FNX_CASSETTA']
    per_core = @BRAM_CORE@[cassetta]          # Yosys: cl-v4-merge/space_large.py controlla questi numeri
    bram, lut = per_core * x * y + @BRAM_FISSE@, @LUT_CORE@[coda, cassetta] * x * y + @LUT_FISSE@ + (@CORSIA_LUT@ + @CORSIA_LUT_CORE@ * x * y) * corsia
    bad += [f'servono {uram} URAM, e per noi il chip ne ha 800'] * (uram > 800)
    bad += [f'servono circa {bram:g} Block RAM, e per noi il chip ne ha 1644: con la cassetta in {cassetta} al massimo {int((1644 - @BRAM_FISSE@) / per_core)} core'] * (bram > 1644)
    bad += [f'servono circa {lut} LUT, e per noi il chip ne ha @LUT_LIBERE@'] * (lut > @LUT_LIBERE@)
print('\n'.join('ERRORE: ' + b for b in bad) or f'taglia: {x} x {y} core, {con} con la memoria di {w} parole; {uram} URAM, circa {bram:g} Block RAM ({100 * bram / 1644:.0f} %) e {lut} LUT ({100 * lut / @LUT_LIBERE@:.0f} %)'
      + f'; coda degli invii {coda}, cassetta in {cassetta}; {v["FNX_STADI"]} stadi; {"con la" if corsia else "senza"} corsia' + f'; FNX_MMCM_CASCADE {"acceso" if c == "1" else "spento"}')
sys.exit(bool(bad))
EOP
"""
for _nome in ('BRAM_CORE', 'BRAM_FISSE', 'LUT_CORE', 'LUT_FISSE', 'LUT_LIBERE', 'CORSIA_URAM', 'CORSIA_LUT', 'CORSIA_LUT_CORE'):
    TAGLIA = TAGLIA.replace(f'@{_nome}@', repr(globals()[_nome]))
assert '@' not in TAGLIA

# prima di qualunque chiamata ad AWS: il circuito che sta per partire ha dentro lo scambio vero? Si guarda il codice, senza i commenti
CIRCUITO = r"""python3 - carico <<'EOP' || { echo "ERRORE: il circuito da spedire non è quello con lo scambio: non accendo niente"; exit 1; }
import glob, re, sys
code = {f.rpartition('/')[2]: re.sub(r'//[^\n]*|/\*.*?\*/', ' ', open(f).read(), flags=re.S) for f in glob.glob(sys.argv[1] + '/*.*v*')}
bad = [] if re.search(r'\bexchange_shell\s+u_exchange\s*\(', code.get('fnx_cl_f2.sv', '')) else ['fnx_cl_f2.sv non contiene lo scambio (exchange_shell u_exchange)']
bad += [f'{m}.sv non è fra i file' for m in ('exchange_shell', 'fnxs_exchange', 'fnxs_send', 'fnxs_receive') if not re.search(rf'\bmodule\s+{m}\b', code.get(m + '.sv', ''))]
bad += [f'{f} è vuoto o non ha un modulo' for f, x in code.items() if f.endswith(('.sv', '.v')) and not re.search(r'\bmodule\s+\w', x)]
bad += [f'{f} vuoto' for f, x in code.items() if not x.strip()]
bad += ['fnx4_core.sv non mette programma e dati nelle URAM'] * (len(re.findall(r'ram_style\s*=\s*"ultra"', code.get('fnx4_core.sv', ''))) != 2)
bad += ['fnx4_core.sv non mette la cassetta dove dice CAS_STYLE, o la coda nelle LUT'] * (not re.search(r'ram_style\s*=\s*CAS_STYLE\s*\*\)\s*logic \[15:0\] cas\b', code.get('fnx4_core.sv', ''))
       or not re.search(r'ram_style\s*=\s*"distributed"\s*\*\)\s*logic \[15:0\] xf\b', code.get('fnx4_core.sv', '')))
bad += ['fnx4_cl.sv non ha il reset dei soli core (OCL_RST_CORE)'] * (not re.search(r'\bOCL_RST_CORE\b', code.get('fnx4_cl.sv', '')))
bad += [f'{f} usa ancora l\'anello' for f, x in code.items() if re.search(r'\bfnx4_anello\b', x)]
bad += [f'fnx_cl_f2.sv non prende {n} da fnx4_sizes.vh' for n in ('NX', 'NY', 'W', 'MEM_MASK', 'XF', 'CAS_STYLE', 'L', 'LANE')
        if not re.search(rf'\b{n} = `FNX4_{n}\b', code.get('fnx_cl_f2.sv', '')) or len(re.findall(rf'^`define FNX4_{n} \S', code.get('fnx4_sizes.vh', ''), re.M)) != 1]
bad += [f'fnx_cl_f2.sv non contiene {m} {u}' for m, u in (('fnxk_clock', 'u_clock'), ('fnxk_crossing', 'u_crossing')) if not re.search(rf'\b{m}\s+#\(.*\)\s*{u}\s*\(', code.get('fnx_cl_f2.sv', ''))]
bad += [f'{m}.sv non è fra i file' for m in ('fnxk_clock', 'fnxk_cross', 'fnxk_crossing', 'fnxk_control', 'fnxk_flush') if not re.search(r'\bmodule\s+fnxk_', code.get(m + '.sv', ''))]
bad += [f'{f} contiene un modello di prova del generatore del clock' for f, x in code.items() if re.search(r'\bmodule\s+(MMCME4_ADV|BUFG)\b', x)]
bad += [f'fnx_cl_f2.sv non prende {n} da fnxk_clock_cfg.vh' for n in ('CROSSING', 'MULT', 'DIV', 'MHZ10')
        if '`FNXK_' + n not in code.get('fnx_cl_f2.sv', '') or len(re.findall(rf'^`define FNXK_{n} \S', code.get('fnxk_clock_cfg.vh', ''), re.M)) != 1]
print('\n'.join('ERRORE: ' + x for x in bad) or 'circuito: lo scambio vero c\'è, l\'anello no, e i core hanno il loro clock')
sys.exit(bool(bad))
EOP
mkdir -p clock; python3 carico/make_clock.py --mhz $FNX_MHZ --out clock && python3 carico/make_clock.py --check --out clock && grep -q '^create_generated_clock -name fnx_core_clk ' clock/cl_timing_user.xdc \
  || { echo "ERRORE: il generatore del clock non sa fare $FNX_MHZ MHz, o mancano i vincoli per Vivado: non accendo niente"; exit 1; }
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
        # what stops before the placement does it in about 40 minutes with the largest machine (28/12/2026)
        ("anche fra circa 2 ore ($(ora 120)); se la corsa", "anche fra circa un'ora ($(ora 60)); se la corsa", 1),
        ('Fase 3, P10: user-data', 'Sintesi del core v4: user-data', 1),
        (Tra('FILE="$P/aws/tetto.sh', 'for f in $FILE $P/aws/sulla_macchina.sh'), 'FILE="' + '\n  '.join(FILE).replace(MIO, '$P') + '"\n', 1),
        (' FNX_SOLO_SIM=${FNX_SOLO_SIM:-0}', '', 1),
        ('for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN; do', CIRCUITO + 'for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN; do', 1),
        ('echo "== 1. file della corsa al commit $FNX_SHA"\n', TAGLIA + 'echo "== 1. file della corsa al commit $FNX_SHA"\n', 1),
        ('export FNX_IMPRONTE="$IMPRONTE"\n', 'export FNX_IMPRONTE="$IMPRONTE"\nexport FNX_CORE_X=$FNX_CORE_X FNX_CORE_Y=$FNX_CORE_Y FNX_PAROLE=$FNX_PAROLE FNX_MASCHERA="$FNX_MASCHERA" FNX_MHZ=$FNX_MHZ FNX_CODA=$FNX_CODA FNX_CASSETTA=$FNX_CASSETTA FNX_STADI=$FNX_STADI FNX_CORSIA=$FNX_CORSIA FNX_MMCM_CASCADE=${FNX_MMCM_CASCADE:-0}\n', 1),
        ('# Uso:  export FNX_SHA=<commit> FNX_EMAIL=<email per il budget, facoltativa>\n', '# Uso:  export FNX_SHA=<commit> FNX_EMAIL=<email per il budget, facoltativa>\n'
         '#       export FNX_CORE_X=<core> FNX_CORE_Y=<core> FNX_PAROLE=<parole di memoria per core> FNX_MASCHERA="<quello che stampa memory_mask.py>"\n'
         '#       export FNX_MHZ=<frequenza dei core in MHz, da 170 a 250: le porte di AWS restano a 250>\n'
         '#       export FNX_CODA=<posti nella coda degli invii di un core: 256 o 512> FNX_CASSETTA=<dove sta la cassetta di un core: lut o bram>\n'
         '#       export FNX_STADI=<stadi di un core, da 3 a 14: gli stessi con cui si è compilato il programma> FNX_CORSIA=<1 se la macchina ha la corsia, 0 se no>\n'
         '#       export FNX_MMCM_CASCADE=1        solo se una corsa prima si è fermata perché Vivado non riesce a piazzare il generatore del clock\n', 1),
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
        # la taglia chiesta va nel file che il top include, e da lì nel circuito: il kit a Vivado passa solo il nome del top
        ('dice "file|$N file al commit, impronte giuste|$(minuti)min"\n', r'''dice "file|$N file al commit, impronte giuste|$(minuti)min"
M=${FNX_MASCHERA:-}; M=${M#*h}; TAGLIA="${FNX_CORE_X:-} ${FNX_CORE_Y:-} ${FNX_PAROLE:-} $M"
[[ "$TAGLIA" =~ ^[1-9][0-9]*\ [1-9][0-9]*\ [1-9][0-9]*\ [0-9a-f]+$ ]] || { dice "ERRORE|taglia non arrivata: $TAGLIA"; fine file; }
for c in "NX $FNX_CORE_X" "NY $FNX_CORE_Y" "W $FNX_PAROLE" "MEM_MASK 2048'h$M"; do
  sed -i "s/^\`define FNX4_${c% *} .*/\`define FNX4_$c/" $D/file/fnx4_sizes.vh
  [ "$(grep -cxF "\`define FNX4_$c" $D/file/fnx4_sizes.vh)" = 1 ] || { dice "ERRORE|taglia non scritta: $c"; fine file; }
done
dice "taglia|$FNX_CORE_X x $FNX_CORE_Y core|$FNX_PAROLE parole|maschera $M"
case "${FNX_CASSETTA:-}" in lut) STILE='"distributed"';; bram) STILE='"block"';; *) STILE="";; esac
[[ "${FNX_CODA:-}" =~ ^(256|512)$ && -n "$STILE" ]] && [[ "${FNX_STADI:-}" =~ ^([3-9]|1[0-4])$ && "${FNX_CORSIA:-}" =~ ^[01]$ ]] || { dice "ERRORE|forma dei core non arrivata: coda ${FNX_CODA:-}, cassetta ${FNX_CASSETTA:-}, stadi ${FNX_STADI:-}, corsia ${FNX_CORSIA:-}"; fine file; }
for c in "XF $FNX_CODA" "CAS_STYLE $STILE" "L $FNX_STADI" "LANE $FNX_CORSIA"; do
  sed -i "s/^\`define FNX4_${c% *} .*/\`define FNX4_$c/" $D/file/fnx4_sizes.vh
  [ "$(grep -cxF "\`define FNX4_$c" $D/file/fnx4_sizes.vh)" = 1 ] || { dice "ERRORE|forma non scritta: $c"; fine file; }
done
dice "forma|coda $FNX_CODA|cassetta $FNX_CASSETTA|stadi $FNX_STADI|corsia $FNX_CORSIA"
# la frequenza: un programma solo scrive il file che legge il circuito e i vincoli che legge Vivado
[[ "${FNX_MHZ:-}" =~ ^[1-9][0-9.]*$ ]] || { dice "ERRORE|frequenza dei core non arrivata: ${FNX_MHZ:-}"; fine file; }
{ python3 $D/file/make_clock.py --mhz $FNX_MHZ --out $D/file && python3 $D/file/make_clock.py --check --out $D/file; } > $D/clock.log 2>&1 || { dice "ERRORE|frequenza dei core non scritta: $(tail -1 $D/clock.log)"; fine file; }
dice "clock|chiesti $FNX_MHZ MHz per i core|$(grep -o 'FNXK_[A-Z0-9]* [0-9.]*' $D/file/fnxk_clock_cfg.vh | tr '\n' ' ')"
''', 1),
        ("'$K' fnx_cl_f2 fnx '$D/rapporti'", "'$K' fnx_cl_f2 fnx '$D/rapporti' $TAGLIA $FNX_MHZ $FNX_CODA $FNX_CASSETTA $FNX_STADI $FNX_CORSIA", 1),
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
        ('# avanzamento di un passo lungo', r'''# la memoria: quanta ne resta libera al minimo, il picco che Vivado scrive nel suo log, e i programmi che il sistema ha fermato perché era finita
uccisi() { dmesg 2>/dev/null | grep -aiE 'out of memory: killed process'; }
UCCISI=$(uccisi | wc -l)
libera() { local a m=""; while :; do
  a=$(awk '/^MemAvailable:/{print int($2/1024)}' /proc/meminfo); [ -z "$m" ] || [ "$a" -lt "$m" ] && { m=$a; echo $m > $D/libera.txt; }
  sleep 5; done; }
memoria() { # $1 passo, $2 log di Vivado; esce con 0 se in questo passo il sistema ha fermato un programma per la memoria
  local p n; p=$(grep -aho 'Memory (MB): peak = [0-9]*' "$2" 2>/dev/null | awk '$5 + 0 > m {m = $5 + 0} END {print m ? m : "non letto"}')
  dice "memoria_vivado|$1|picco scritto da Vivado, MB: $p|libera al minimo durante la build, MB: $(cat $D/libera.txt 2>/dev/null || echo non letta)|totale, MB: $(awk '/^MemTotal:/{print int($2/1024)}' /proc/meminfo)"
  n=$(uccisi | wc -l); [ $n -gt $UCCISI ] || return 1
  copia <(uccisi | tail -n +$((UCCISI+1))) "memoria_finita|$1" 3; UCCISI=$n; }

# i vincoli del clock dei core dove il kit li legge, e il controllo dentro i suoi script: se manca qualcosa Vivado si ferma, prima di piazzare
python3 $D/file/kit_clock.py $A $CL $D/file $FNX_MHZ $([ "${FNX_MMCM_CASCADE:-0}" = 1 ] && echo cascade) > $D/kit_clock.log 2>&1 || { dice "ERRORE|clock_kit|kit_clock.py: $(tail -1 $D/kit_clock.log)"; fine cl; }
dice "clock_kit|$(tail -1 $D/kit_clock.log)"

# avanzamento di un passo lungo''', 1),
        (r'''|design: $(cd $CL/design && ls | tr '\n' ' ')|$(minuti)min"''', r'''|$(minuti)min"
(cd $CL/design && ls | tr '\n' ' ' | fold -sw 240; echo) | while read -r r; do dice "design|$r"; done''', 1),
        (Tra('# 4. simulazione: make del kit', '# 5. build di AWS'), '', 1),
        ('# 5. build di AWS', '# 4. build di AWS', 1),
        # prima gli errori e gli avvisi di posto e instradamento: sono quelli che cambiano il risultato
        ("copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $CL/build/scripts/fnx.vivado.log 2>/dev/null) build_errore 15",
         "copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $CL/build/scripts/fnx.vivado.log 2>/dev/null | awk '/^ERROR/{print; next} /\\[(Route|Place) /{a[m++] = $0; next} {r[n++] = $0} END {for (i = 0; i < m; i++) print a[i]; for (i = 0; i < n; i++) print r[i]}') build_errore 15", 1),
        ('  dice "build_inizio|$(minuti)min|massimo ${BUILD_MAX_MIN}min"\n', '  dice "build_inizio|$(minuti)min|massimo ${BUILD_MAX_MIN}min"\n  libera & LV=$!\n', 1),
        # il programma del kit esce con 1 qualunque cosa succeda a Vivado: che la memoria è finita lo dice solo il registro del sistema
        ('  B=codice_$rc; [ $rc = 124 ] || [ $rc = 137 ] && B=tempo_scaduto\n', '  kill $LV 2>/dev/null; B=codice_$rc; [ $rc = 124 ] || [ $rc = 137 ] && B=tempo_scaduto\n'
         '  memoria build $CL/build/scripts/fnx.vivado.log && [ $rc != 0 ] && [ $B != tempo_scaduto ] && B=memoria_finita\n', 1),
        ('  copia <(grep -h -E \'^(ERROR|CRITICAL WARNING)\' $D/rapporti.vivado.log 2>/dev/null) rapporti_errore 15\n', '  memoria rapporti $D/rapporti.vivado.log\n'
         '  copia <(grep -h -E \'^(ERROR|CRITICAL WARNING)\' $D/rapporti.vivado.log 2>/dev/null) rapporti_errore 15\n', 1),
        ('  [ $rc = 0 ] || copia <(tail -n 15 $D/build.log) build_uscita 15\n', "  copia <(grep -ah '^FNXK CROSSING' $CL/build/scripts/fnx.vivado.log 2>/dev/null) passaggio 12\n"
         '  [ $rc = 0 ] || copia <(tail -n 15 $D/build.log) build_uscita 15\n', 1),
        (Tra('if [ "${FNX_SOLO_SIM:-0}" = 1 ]', '  dice "build_inizio|'), 'if true; then\n', 1),
        ('# 6. rapporti sui DCP', '# 5. rapporti sui DCP', 1),
        ("# la riga Slack dei 10 percorsi",
         "# le risorse pezzo per pezzo, dalla gerarchia: nome | modulo | LUT | logica | LUTRAM | SRL | FF | RAMB36 | RAMB18 | ...; dei 64 core uno solo\n"
         "copia <(awk -F'|' '{ n = $2; gsub(/ /, \"\", n) } n ~ /^(Instance|u_exchange|u_fnx|u_m|u_m4|u_passo|u_raccolta|u_consegna|g_lane\\.u_lane|u_crossing|g_core\\[0\\]\\.u_core|u_rf|u_alu|g_core\\[0\\]\\.u_nodo)$/ && !v[n]++' "
         "$D/rapporti/util_pezzi.rpt 2>/dev/null | tr -s ' ') util_pezzi 20\n# la riga Slack dei 10 percorsi", 1),
        ('fine "sim=$SIM|build=$B"', 'fine "build=$B"', 1),
        # so that regola.py can tell a run from one with a damaged line
        ('|errori=$e"\n', '|errori=$e|impronta=$(grep -a \'^FNX|\' $LOG | LC_ALL=C tr -s \'\\t \' \' \' | LC_ALL=C sed \'s/[^ -~]//g; s/ *$//\' | tr -d \'\\n\' | md5sum | cut -c1-12)"\n', 1),
    ],
    'costo.py': [('# Fase 3, P10: costo', '# Sintesi di prova del core v4 (copia di fase3/aws/costo.py, fatta da fai_aws.py): costo', 1)],
    'costo.awk': [],
    'test_aws_finto.sh': [
        ('# Fase 3, P10: prova', '# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/test_aws_finto.sh: non si cambia a mano): prova', 1),
        ('corri() {', 'export FNX_CORE_X=4 FNX_CORE_Y=2 FNX_PAROLE=32768 FNX_MASCHERA="2048\'h41" FNX_MHZ=187.5 FNX_CODA=256 FNX_CASSETTA=lut FNX_STADI=5 FNX_CORSIA=1\ncorri() {', 1),
        # one line for `grep -q` to read: with more, `pipefail` sometimes took the first grep, stopped halfway, for an error
        ("grep -n '' $UD | grep -m1 -E 'shutdown -h|curl' | grep -q", "grep -m1 -E 'shutdown -h|curl' $UD | grep -q", 1),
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
        ('controlla "$O" "lancia raccogli.sh anche fra circa 2 ore (23/12 10:00 UTC (11:00 in Italia))" ore', f'FNX_SHA=locale; controlla "$O" "{COLLECT}" comando-raccolta\n'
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
         'controlla "$O" "lancia raccogli.sh anche fra circa un\'ora (23/12 alle 10:00)" ore', 1),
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
        ("Rilancia raccogli.sh fra un'ora o due (ora limite: 1215 min dall'accensione, cioè fra 615 min)", 'Rilancia questo comando il ', 1),
        ("oltre l'ora limite: rilancia raccogli.sh subito", "oltre l'ora limite: rilancia subito questo comando", 1),
        ('*describe-instances*) cat $T/stato >/dev/null 2>&1 && echo i-0finto;;', '*describe-instances*) cat $T/stato >/dev/null 2>&1 && echo 2026-12-23T08:00:00+00:00 i-0finto \\$(cat $T/stato); exit 0;;', 1),
        (CARTELLE10, CARTELLE, 1),
        # the circuit to be sent is not the one with the exchange: it stops before any call to AWS
        ('# caso 17: raccogli.sh con la macchina già', r'''# caso 16b: circuito senza lo scambio vero -> si ferma prima di chiamare AWS: il top vecchio, lo scambio in un commento (di riga e di
# blocco), l'involucro vecchio con l'anello, il ponte e il core vecchi, file vuoti. Con i file giusti la stessa copia parte
X=$RADICE/lab/rtl-fpga; S=lab/rtl-fpga/core-v4-shell; TOP=$S/rtl/fnx_cl_f2.sv
for c in giusto top-vecchio riga blocco anello ponte core vuoto skid crc top-fisso forma-fissa stadi-fissi cassetta-fissa taglia stadi-vuoti corsia-fissa corsia-vuota senza-passaggio passaggio-commento senza-generatore modello top-250 clock-vuoto make_clock; do
  rm -rf $R2/lab; (cd $RADICE && tar cf - ''' + CARTELLE + r''') | tar xf - -C $R2
  case $c in top-vecchio) cp $X/fase3/f2/fnx_cl_f2.sv $R2/$TOP;; riga) sed -i 's,^  exchange_shell u_exchange,  // &,' $R2/$TOP;; blocco) sed -i 's,^  exchange_shell u_exchange.*,  /* & */,' $R2/$TOP;;
    anello) cp $X/cl-v4-exchange/frozen/before/fnx4_per_cl.sv $R2/$S/rtl/;; ponte) cp $X/cl-v4-exchange/frozen/before/fnx4_cl.sv $R2/$S/rtl/;;
    core) cp $X/cl-v4-exchange/frozen/before/fnx4_core.sv $R2/lab/rtl-fpga/core-v4/rtl/;; vuoto) : > $R2/lab/rtl-fpga/scambio-pcim/rtl/fnxs_send.sv;;
    skid) : > $R2/lab/rtl-fpga/exchange-shell/rtl/exchange_skid.sv;; crc) : > $R2/lab/rtl-fpga/scambio-pcim/rtl/fnxs_crc.svh;;
    top-fisso) sed -i 's/int NY = `FNX4_NY/int NY = 8/' $R2/$TOP;; forma-fissa) sed -i 's/ XF = `FNX4_XF/ XF = 512/' $R2/$TOP;;
    stadi-fissi) sed -i 's/int L = `FNX4_L/int L = 14/' $R2/$TOP;; stadi-vuoti) sed -i 's/^`define FNX4_L .*//' $R2/$S/rtl/fnx4_sizes.vh;;
    corsia-fissa) sed -i 's/int LANE = `FNX4_LANE/int LANE = 0/' $R2/$TOP;; corsia-vuota) sed -i 's/^`define FNX4_LANE .*//' $R2/$S/rtl/fnx4_sizes.vh;;
    cassetta-fissa) sed -i 's/ram_style = CAS_STYLE/ram_style = "block"/' $R2/lab/rtl-fpga/core-v4/rtl/fnx4_core.sv;; taglia) sed -i 's/^`define FNX4_W .*//' $R2/$S/rtl/fnx4_sizes.vh;;
    senza-passaggio) : > $R2/$S/rtl/fnxk_crossing.sv;; passaggio-commento) sed -i 's,^  fnxk_crossing #,  // &,' $R2/$TOP;; senza-generatore) sed -i 's,^  fnxk_clock #,  // &,' $R2/$TOP;;
    modello) cat $X/cl-v4-clock/bench/netlist_stubs.sv >> $R2/$S/rtl/fnxk_clock.sv;; top-250) sed -i 's/.MULT(`FNXK_MULT)/.MULT(10.0)/' $R2/$TOP;;
    clock-vuoto) sed -i 's/^`define FNXK_DIV .*//' $R2/$S/rtl/fnxk_clock_cfg.vh;; make_clock) sed -i 's/^create_generated_clock/# &/' $R2/$S/aws/make_clock.py;; esac
  pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(AWS_REGION=eu-south-1 HOME=$T/home PATH=$T/bin:$PATH FNX_SHA=locale FNX_LOCALE=$R2 bash $QUI/lancia.sh 2>&1); rc=$?
  if [ $c = giusto ]; then controlla "$O" "lo scambio vero c'è, l'anello no, e i core hanno il loro clock" circuito-$c; controlla "$O" "clock of the cores: 187.5 MHz, crossing 1" circuito-$c; controlla "$O" "CORSA PARTITA" circuito-$c
  else controlla "$O" "non accendo niente" circuito-$c; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] || { echo "ERRATO (circuito-$c): codice $rc, o chiamato aws"; ok=0; }; fi
done
# caso 16c: la taglia. Manca una misura, o è scritta male, o non può esistere: si ferma prima di scaricare e di chiamare AWS. Quelle al limite partono
taglia() { # $1 = quello che deve dire, $2... = le misure cambiate
  local detto=$1; shift; pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(corri env "$@" bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "$detto" "taglia $*"
  case "$detto" in taglia:*) controlla "$O" "CORSA PARTITA" "taglia $*";;
    *) controlla "$O" "non accendo niente" "taglia $*"; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] && ! grep -q "== 1" <<<"$O" || { echo "ERRATO (taglia $*): codice $rc, o andato avanti"; ok=0; };; esac; }
for v in FNX_CORE_X FNX_CORE_Y FNX_PAROLE FNX_MASCHERA FNX_MHZ FNX_CODA FNX_CASSETTA FNX_STADI FNX_CORSIA; do taglia "manca $v (" -u $v; taglia "manca $v (" $v=; done
for v in 0 -4 08 4.0 4x '4 2' "'4'" '$(id)'; do for k in FNX_CORE_X FNX_CORE_Y FNX_PAROLE; do taglia "$k=$v: ci vuole un numero" "$k=$v"; done; done
for v in 41 0x41 "2048'h" "2048'h4G" "2048'hAB" "2048'b01" "2048'h41;" "2048'h$(printf 'f%.0s' $(seq 513))"; do taglia "ci vuole 2048'h e poi" "FNX_MASCHERA=$v"; done
for v in 0 128 255 1024 0256 '256 ' '256;' lut '$(id)'; do taglia "FNX_CODA=$v: ci vuole 256 o 512" "FNX_CODA=$v"; done
for v in LUT distributed block '"block"' 'lut ' 256 '$(id)'; do taglia "FNX_CASSETTA=$v: ci vuole lut o bram" "FNX_CASSETTA=$v"; done
for v in 0 2 15 05 5.0 -5 50 '5 ' '5;' cinque '$(id)'; do taglia "FNX_STADI=$v: ci vuole un numero da 3 a 14" "FNX_STADI=$v"; done
for v in 3 9 10 14; do taglia "taglia: 4 x 2 core" FNX_STADI=$v FNX_CORSIA=0; controlla "$O" "cassetta in lut; $v stadi; senza corsia;" "stadi $v"; done
for v in 2 01 si '1 ' '1;' true '$(id)'; do taglia "FNX_CORSIA=$v: ci vuole 0 o 1" "FNX_CORSIA=$v"; done
for v in 3 4; do taglia "$v stadi: con la corsia ce ne vogliono almeno 5" FNX_STADI=$v; done; taglia "64 x 32 core: con la corsia al massimo 2047" FNX_CORE_X=64 FNX_CORE_Y=32
taglia "taglia: 4 x 2 core, 2 con la memoria di 32768 parole; 20 URAM, circa 134 Block RAM (8 %) e 80040 LUT (8 %)"; controlla "$O" "5 stadi; con la corsia;" corsia
taglia "taglia: 4 x 2 core, 2 con la memoria di 32768 parole; 12 URAM, circa 134 Block RAM (8 %) e 52600 LUT (5 %)" FNX_CORSIA=0
taglia "servono 808 URAM" FNX_CORSIA=1 FNX_CORE_X=14 FNX_CORE_Y=23 "FNX_MASCHERA=2048'h7$(printf 'f%.0s' $(seq 59))"
for v in si true 2 01 ' 1' '$(id)'; do taglia "FNX_MMCM_CASCADE=$v: ci vuole 1" "FNX_MMCM_CASCADE=$v"; done
for v in 0 20 0200 200.0 187.55 200MHz 2e2 -200 '$(id)' 'off'; do taglia "FNX_MHZ=$v: ci vuole un numero" "FNX_MHZ=$v"; done
taglia "la maschera nomina il core 8, ma i core sono 8" "FNX_MASCHERA=2048'h141"; taglia "a nessun core" "FNX_MASCHERA=2048'h0"
taglia "256 x 2 core: al massimo 255 per lato" FNX_CORE_X=256; taglia "2 x 256 core" FNX_CORE_X=2 FNX_CORE_Y=256; taglia "46 x 45 core" FNX_CORE_X=46 FNX_CORE_Y=45
for v in 512 3000 65536; do taglia "$v parole per core: ci vuole una potenza di 2" FNX_PAROLE=$v; done
M239="2048'h7$(printf 'f%.0s' $(seq 59))"        # 239 core con la memoria
taglia "servono 801 URAM" FNX_CORSIA=0 FNX_CORE_X=17 FNX_CORE_Y=19 "FNX_MASCHERA=$M239"
taglia "taglia: 14 x 23 core, 239 con la memoria di 32768 parole; 800 URAM" FNX_CORSIA=0 FNX_CORE_X=14 FNX_CORE_Y=23 "FNX_MASCHERA=$M239"
# lo spazio segue la forma dei core: l'ultima taglia che passa e la prima che non passa, con ognuna
F="FNX_CORSIA=0 FNX_PAROLE=1024 FNX_MASCHERA=2048'h4"
taglia "servono circa 1645.5 Block RAM, e per noi il chip ne ha 1644: con la cassetta in bram al massimo 342 core" $F FNX_CORE_X=7 FNX_CORE_Y=49 FNX_CASSETTA=bram; taglia "servono circa 1902 Block RAM" $F FNX_CORE_X=20 FNX_CORE_Y=20 FNX_CASSETTA=bram
taglia "taglia: 18 x 19 core, 1 con la memoria di 1024 parole; 343 URAM, circa 1641 Block RAM (100 %) e 833280 LUT (81 %); coda degli invii 512, cassetta in bram" $F FNX_CORE_X=18 FNX_CORE_Y=19 FNX_CODA=512 FNX_CASSETTA=bram
taglia "servono circa 1646 Block RAM, e per noi il chip ne ha 1644: con la cassetta in lut al massimo 385 core" $F FNX_CORE_X=2 FNX_CORE_Y=193
taglia "taglia: 5 x 77 core, 1 con la memoria di 1024 parole; 386 URAM, circa 1642 Block RAM (100 %) e 976250 LUT (94 %); coda degli invii 256, cassetta in lut" $F FNX_CORE_X=5 FNX_CORE_Y=77
# le LUT finiscono prima delle Block RAM solo con la corsia
taglia "servono circa 1036040 LUT, e per noi il chip ne ha 1034432" $F FNX_CORSIA=1 FNX_CORE_X=6 FNX_CORE_Y=59 FNX_CODA=512
taglia "taglia: 16 x 22 core, 1 con la memoria di 1024 parole; 361 URAM, circa 1510 Block RAM (92 %) e 1030520 LUT (100 %); coda degli invii 512, cassetta in lut" $F FNX_CORSIA=1 FNX_CORE_X=16 FNX_CORE_Y=22 FNX_CODA=512
taglia "taglia: 4 x 2 core, 8 con la memoria di 32768 parole; 32 URAM" "FNX_MASCHERA=2048'hff"
# caso 16d: la frequenza che il generatore non sa fare: si ferma dopo aver scaricato make_clock.py e prima di chiamare AWS
for v in 169.9 250.1 300 211.3; do pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(corri env FNX_MHZ=$v bash $QUI/lancia.sh 2>&1); rc=$?
  controlla "$O" "il generatore del clock non sa fare $v MHz" "frequenza $v"; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] || { echo "ERRATO (frequenza $v): codice $rc, o chiamato aws"; ok=0; }; done
for v in 170 225 250; do taglia "taglia: 4 x 2 core" FNX_MHZ=$v; controlla "$O" "clock of the cores: $v MHz, crossing 1" "frequenza $v"; done
# e arriva allo user-data come è stata scritta
for v in '' 0 1; do O=$(HOME=$T/home FNX_SHA=locale FNX_LOCALE=$RADICE FNX_SOLO_USERDATA=1 FNX_MMCM_CASCADE=$v FNX_CARTELLA=$T bash $QUI/lancia.sh 2>&1)
grep -qxF "export FNX_CORE_X=4 FNX_CORE_Y=2 FNX_PAROLE=32768 FNX_MASCHERA=\"2048'h41\" FNX_MHZ=187.5 FNX_CODA=256 FNX_CASSETTA=lut FNX_STADI=5 FNX_CORSIA=1 FNX_MMCM_CASCADE=${v:-0}" "$(sed -n 's/^solo user-data: //p' <<<"$O")" || { echo "MANCA: la taglia o la frequenza nello user-data (cascata <$v>)"; ok=0; }
  c=spento; [ "$v" = 1 ] && c=acceso; controlla "$O" "cassetta in lut; 5 stadi; con la corsia; FNX_MMCM_CASCADE $c" "cascata <$v>"; done
# caso 17: raccogli.sh con la macchina già''', 1),
    ],
    'test_macchina.sh': [
        ('# Fase 3, P10: prova', '# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/test_macchina.sh: non si cambia a mano): prova', 1),
        (f'({PIANO10} §6.2)', '', 1),
        ('/tmp/p10-macchina.XXXX', '/tmp/v4-macchina.XXXX', 1),
        # mai i valori di serie, che nasconderebbero una taglia persa per strada; prova_design.py ne chiede altre
        ('QUI=$(cd "$(dirname "$0")" && pwd);', 'read -r CX CY PAROLE MASCHERA MHZ CODA CASSETTA STADI CORSIA <<<"${TAGLIA:-4 2 32768 41}"; MHZ=${MHZ:-187.5}; CODA=${CODA:-256}; CASSETTA=${CASSETTA:-lut}; STADI=${STADI:-5}; CORSIA=${CORSIA:-1}; MASCHERA="2048\'h$MASCHERA"\nQUI=$(cd "$(dirname "$0")" && pwd);', 1),
        ('  HOME=$C/home FNX_SHA=0123456789abcdef FNX_LOCALE=$R', '  HOME=$C/home FNX_CORE_X=$CX FNX_CORE_Y=$CY FNX_PAROLE=$PAROLE FNX_MASCHERA=$MASCHERA FNX_MHZ=$MHZ FNX_CODA=$CODA FNX_CASSETTA=$CASSETTA FNX_STADI=$STADI FNX_CORSIA=$CORSIA FNX_SHA=0123456789abcdef FNX_LOCALE=$R', 1),
        ('echo "source $T/stub.tcl"', 'echo "set T $T; set DESIGN $T/af/hdk/cl/examples/fnx_cl_f2/design"; echo "source $T/stub.tcl"', 1),
        (CARTELLE10, CARTELLE, None),
        ('lab/rtl-fpga/fase3/aws/', f'{MIO}/aws/', None),
        # the shell of AWS: a checkpoint is a zip, and kit_clock.py reads in it the names of the clocks. Here they are the real ones, shell_clocks.txt
        ('cat > $T/wgetbin/wget <<EOS\n', '''python3 - "$QUI/../../core-v4-shell/aws/shell_clocks.txt" $T/shell.dcp <<'EOP'
import sys, zipfile
names = [x for x in open(sys.argv[1], encoding='utf-8').read().split('\\n') if x and x[0] != '#']
with zipfile.ZipFile(sys.argv[2], 'w') as z:
    z.writestr('top_late.xdc', ''.join(f'create_generated_clock -name {x} -source [get_pins x/I] [get_pins x/O]\\n' for x in names))
    z.writestr('top.xn', bytes(1990000))
EOP
cat > $T/wgetbin/wget <<EOS
''', 1),
        ('head -c 2000000 /dev/zero > "\\$O"', 'cp $T/shell.dcp "\\$O"', 1),
        ('proc report_utilization {args} {', 'proc report_utilization {args} {\n'
         '  if {[lsearch $args -hierarchical] >= 0} { set fd [open [lindex $args end] w]; set r {fnx_cl_f2 WRAPPER/CL u_exchange u_fnx u_m u_m4}\n'
         '    for {set k 0} {$k < 64} {incr k} { lappend r "g_core\\[$k\\].u_core" u_alu u_rf cp0 "g_core\\[$k\\].u_nodo" }; lappend r u_consegna u_passo u_raccolta g_lane.u_lane u_crossing\n'
         '    foreach n $r { puts $fd "|         $n |  mod |  1271 |" }; close $fd; return }', 1),
        ('echo "CRITICAL WARNING: [Constraints 18-1056] finto" > $LOGF',
         '{ for k in $(seq 20); do echo "CRITICAL WARNING: [Constraints 18-1056] finto"; done; echo "CRITICAL WARNING: [Route 35-7] finto"; } > $LOGF\n'
         # the check of the clocks is where kit_clock.py has put it in the scripts that this build runs; prova_clock.py runs them for real
         '    for k in 9000.500 41234.567 40000.1; do echo "x_design: Time (s): cpu = 00:00:01 ; elapsed = 00:00:01 . Memory (MB): peak = $k ; gain = 0.000 ; free physical = 9 ; free virtual = 9"; done >> $LOGF\n'
         '    [ -f $T/vincoli_sbagliati ] && { echo "FNXK CROSSING WRONG (after the synthesis): the cores have 0 clocks" >> $LOGF; echo "ERROR: [Common 17-39] finto"; exit 1; }\n'
         '    sed -n "s/^fnxk_check_or_stop \\([0-9.]*\\) {\\(.*\\)}$/FNXK CROSSING OK (\\2): cores at \\1 MHz/p" synth_fnx_cl_f2.tcl build_level_1_cl.tcl >> $LOGF', 1),
        (Tra('proc get_timing_paths {args}', 'proc get_clocks {args}'), r'''# il circuito finto ha i core scritti nel file della cartella design/, come quello vero
proc misura {n} { set fd [open $::DESIGN/fnx4_sizes.vh]; set t [read $fd]; close $fd; regexp -line "^`define FNX4_$n (?:2048'h)?(.*)$" $t -> v; return $v }
proc report_route_status {args} {
  if {[set i [lsearch $args -file]] >= 0} { set fd [open [lindex $args $i+1] w]; puts $fd "  # of routable nets... : 9 :"; close $fd; return }
  return [expr {[lindex $args end] eq "ROUTED_FULLY"}] }
proc get_cells {args} { set r {}
  foreach n [list u_passo/t_reg u_raccolta/riga_reg {g_core[0].u_core/cas_q_reg} "g_core\[0\].u_core/st_val_reg\[[expr {[misura L] < 5 ? 2 : 3}]\]"] { lappend r WRAPPER/CL/u_fnx/u_m/u_m4/$n }
  set m 0x[misura MEM_MASK]; set dati [expr {max(1, [misura W] / 16384)}]
  for {set k 0} {$k < [misura NX] * [misura NY]} {incr k} {
    lappend r "WRAPPER/CL/u_fnx/u_m/u_m4/g_core\[$k\].u_core/im_reg_uram_0"
    set c "WRAPPER/CL/u_fnx/u_m/u_m4/g_core\[$k\].u_core"; lappend r $c/cas_reg_[expr {([misura CAS_STYLE] eq {"block"}) != [file exists $::T/forma_sbagliata] ? {bram} : {lutram}}]_0 $c/xf_reg_lutram_0 "$c/x_w_reg\[[expr {[misura XF] == 256 ? 8 : 9}]\]"
    set u [expr {[misura L] - 1}]; lappend r [expr {$u == 2 ? "$c/st_val_reg\[2\]\[3\]" : "$c/g_st\[$u\].st_val_reg\[$u\]\[3\]"}]
    for {set j 0} {(($m >> $k) & 1) && $j < $dati} {incr j} { lappend r "WRAPPER/CL/u_fnx/u_m/u_m4/g_core\[$k\].u_core/g_mem.mem_reg_uram_$j" } }
  if {[misura LANE] != [file exists $::T/corsia_sbagliata]} { lappend r WRAPPER/CL/u_fnx/u_m/u_m4/g_lane.u_lane/left_reg; for {set j 0} {$j < 8} {incr j} { lappend r "WRAPPER/CL/u_fnx/u_m/u_m4/g_lane.u_lane/g_slot\[$j\].im_reg_uram_0" } }
  return [linsert $r 0 WRAPPER/CL/u_exchange/u_x/u_send/st_reg WRAPPER/IO_SHIM/x_reg] }
proc get_pins {args} { return pin }
proc get_timing_paths {args} { return [expr {[lindex $args [expr {[lsearch $args -from] + 1}]] eq {clk_main_a0} ? {s2} : {s1}}] }
rename source source_vero
proc source {f} { if {[file tail $f] ne {check_crossings.tcl}} { return [uplevel 1 [list source_vero $f]] }; if {![file exists $f]} { error "manca $f" }
  set fd [open $f]; set testo [read $fd]; close $fd; regexp -line {^set fnxk_clock (\S+)} $testo -> ::fnxk_clock
  proc fnxk_check {mhz} { puts "FNX|finto|controllo a $mhz MHz" }; proc fnxk_late {} {} }
''', 1),
        ('proc get_clocks {args} { return clk_main_a0 }', 'proc get_clocks {args} { return [lindex $args end] }', 1),
        ('SLACK {return -0.250} REQUIREMENT {return 4.000}', 'SLACK {if {$o eq "s2"} {return 0.100}; return -0.250} REQUIREMENT {return [expr {$o eq "s2" ? 4.000 : 5.333}]}', 1),
        ("  if {$o eq \"h1\"} { return 0.021 }\n", "  if {$p eq \"NAME\"} { return $o }\n  if {$p eq \"REF_NAME\"} { return [expr {[string match *_uram_* $o] ? \"URAM288\" : [string match *_bram_* $o] ? \"RAMB18E2\" : [string match *_lutram_* $o] ? \"RAM64M8\" : \"FDRE\"}] }\n  if {$p eq \"LOGIC_VALUE\"} { return zero }\n", 1),
        ('return u_m/nodo_3/r_q_reg/C', 'return WRAPPER/CL/u_fnx/u_m/u_m4/u_passo/t_reg/C', 1),
        ('return u_m/nodo_4/d_reg/D', 'return WRAPPER/CL/u_fnx/u_m/u_m4/u_raccolta/riga_reg/D', 1),
        ('FNX_SOLO_USERDATA=1 FNX_CARTELLA=$C FNX_SOLO_SIM=${SOLO_SIM:-0} \\', 'FNX_SOLO_USERDATA=1 FNX_CARTELLA=$C \\', 1),
        ('tutto passa fallisce tempi rapporti_tempo violata fino_phys_opt rotta solo_sim py_collegamento', 'tutto passa tempi rapporti_tempo violata fino_phys_opt fino_opt rotta vincoli memoria uccisa forma corsia mmcm mmcm_cascata py_collegamento', 1),
        # Vivado stops before there is a placed circuit: nothing counts its cores, only those asked for are written
        ('      [ $M = lenta ] && [ $s = post_place ] && {', '      [ $M = lenta ] && [ $s = post_place ] && { echo "[ 9999.2] Out of memory: Killed process 2 (altro) total-vm:1kB" >> $T/dmesg.log;', 1),
        ('      [ $M = fino_phys_opt ] &&', '      [ $M = memoria ] && [ $s = post_opt ] && echo "[ 9999.1] Out of memory: Killed process $$ (vivado) total-vm:70000000kB, anon-rss:62000000kB" >> $T/dmesg.log\n'
         '      [ $M = memoria ] || [ $M = uccisa ] && [ $s = post_opt ] && kill -9 $$\n      [ $M = fino_opt ] && [ $s = post_opt ] && { echo "ERROR: [Place 30-487] finto" >> $LOGF; exit 1; }\n      [ $M = mmcm ] && [ $s = post_opt ] && { echo "ERROR: [Place 30-718] Sub-optimal placement for an MMCM/PLL-BUFGCE-MMCM/PLL cascade pair" >> $LOGF; exit 1; }\n      [ $M = fino_phys_opt ] &&', 1),
        ('$T/rapporti_lento $T/pid_finti $T/top', '$T/rapporti_lento $T/vincoli_sbagliati $T/forma_sbagliata $T/corsia_sbagliata $T/pid_finti $T/top', 1),
        # the log of the kernel: a line that was there before the build does not count
        ('for c in shutdown poweroff; do', 'printf \'#!/bin/sh\\necho "[    1.0] Out of memory: Killed process 1 (prima) total-vm:1kB"; cat %s/dmesg.log 2>/dev/null; exit 0\\n\' $T > $T/bin/dmesg\nfor c in shutdown poweroff; do', 1),
        ('  [ "${RAPPORTI:-}" = lento ] && touch', '  [ "${VINCOLI:-}" = sbagliati ] && touch $T/vincoli_sbagliati\n  [ "${FORMA:-}" = sbagliata ] && touch $T/forma_sbagliata\n  [ "${CORSIA_FINTA:-}" = sbagliata ] && touch $T/corsia_sbagliata\n  [ "${RAPPORTI:-}" = lento ] && touch', 1),
        ('if vuole fino_phys_opt; then', 'if vuole memoria; then MODO_BUILD=memoria corri memoria   # il sistema ferma Vivado per la memoria, sotto il programma vero del kit, che esce con 1 come per ogni errore\n'
         '  ha memoria "FNX|build|memoria_finita|"; ha memoria "FNX|memoria_finita|build|[ 9999.1] Out of memory: Killed process"; non_ha memoria "(prima)"; ha memoria "FNX|build_uscita|"; ha memoria "Vivado exited with status "\n'
         '  ha memoria "FNX|memoria_vivado|build|picco scritto da Vivado, MB: 41234|"; righe_giuste memoria; fatto memoria\n'
         '  grep -qF "la memoria della macchina è finita" <<<"$got" || { echo "WRONG (memoria): $got"; ok=0; }; fi\n'
         'if vuole uccisa; then MODO_BUILD=uccisa corri uccisa   # ucciso da altro: non è la memoria\n'
         '  ha uccisa "FNX|build|codice_1|"; ha uccisa "Vivado exited with status "; non_ha uccisa "memoria_finita"; righe_giuste uccisa; fatto uccisa; fi\n'
         'if vuole forma; then FORMA=sbagliata corri forma   # Vivado non segue il consiglio e mette la cassetta altrove\n'
         '  ha forma "FNX|rapporti_errore|forma|il circuito non ha la forma chiesta, $((CX*CY)) core: core 0: coda $CODA in lut, cassetta in "; righe_giuste forma; fatto forma; fi\n'
         'if vuole corsia; then CORSIA_FINTA=sbagliata corri corsia   # il circuito finito ha la corsia quando non è chiesta, o non ce l\'ha quando è chiesta\n'
         '  ha corsia "FNX|rapporti_errore|corsia|il circuito non ha la corsia chiesta: "; non_ha corsia "FNX|rapporti_errore|forma|"; righe_giuste corsia; fatto corsia; fi\n'
         'if vuole vincoli; then VINCOLI=sbagliati corri vincoli   # il controllo dei due clock ferma Vivado: si legge perché, e non conta come tentativo\n'
         '  ha vincoli "FNX|passaggio|FNXK CROSSING WRONG (after the synthesis): the cores have 0 clocks"; ha vincoli "FNX|build|codice_1|"; righe_giuste vincoli; fatto vincoli; fi\n'
         'if vuole mmcm; then MODO_BUILD=mmcm corri mmcm   # il generatore del clock che non si piazza non dice niente sul core\n'
         '  ha mmcm "FNX|build_errore|ERROR: [Place 30-718]"; non_ha mmcm "cascade of the MMCM on"; righe_giuste mmcm; fatto mmcm; fi\n'
         'if vuole mmcm_cascata; then FNX_MMCM_CASCADE=1 MODO_BUILD=mmcm corri mmcm_cascata   # la stessa corsa con la cascata già accesa: non si rilancia uguale\n'
         '  ha mmcm_cascata ", cascade of the MMCM on"; ha mmcm_cascata "FNX|build_errore|ERROR: [Place 30-718]"; righe_giuste mmcm_cascata; fatto mmcm_cascata\n'
         '  grep -qF "FNX_MMCM_CASCADE=1 c\'era già" <<<"$got" && [[ $got != *"si rilancia con"* ]] || { echo "WRONG (mmcm_cascata): $got"; ok=0; }; fi\n'
         'if vuole fino_opt; then MODO_BUILD=fino_opt corri fino_opt\n'
         '  ha fino_opt "FNX|build_errore|ERROR: [Place 30-487] finto"; ha fino_opt "FNX|taglia|$CX x $CY core|"; non_ha fino_opt "FNX|taglia_costruita|"; righe_giuste fino_opt; fatto fino_opt; fi\n'
         'if vuole fino_phys_opt; then', 1),
        ('FNX|file|11 file', f'FNX|file|{N} file', 1),
        # the last check of every case: its lines, as raccogli.sh prints them, give the right verdict in regola.py
        ('fatto() { [', '''verdict() { local want A=$RADICE/''' + MIO + '''
  case $1 in tempi|fino_opt|fino_phys_opt) want='NON RIESCE';; ip_assenti|wget_no|sha|file_tempo|file|vincoli|mmcm|memoria|uccisa) want='SENZA NUMERI';; rapporti_tempo|rotta|mmcm_cascata|forma|corsia) want='NON SI DECIDE NIENTE';; *) want=V4;; esac
  cp $C/console $C/console-x.txt
  got=$(W=$C; eval "$(grep '^righe()' $A/aws/raccogli.sh)"; righe x > $C/run.txt; python3 $A/regola.py --corsa $C/run.txt 2>&1)
  # the table of regola.py is for 64 cores: with another number only the clocks, even when Vivado stops before there is a circuit to count
  [ $((CX*CY)) != 64 ] && [[ $want = V4 || $want = 'NON RIESCE' ]] && want='NON SI DECIDE NIENTE CON LA TABELLA'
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
         '  ha passa "FNX|percorso|solo_v4 -> raccolta|slack_ns=-0.250|richiesto_ns=5.333|mhz=179.1|livelli=12|dati_ns=4.100"\n'
         '  ha passa "FNX|clock|chiesti $MHZ MHz per i core|"; ha passa "FNX|clock_kit|constraints in cl_timing_user.xdc"; ha passa "FNX|finto|controllo a $MHZ MHz"\n'
         '  for s in "after the synthesis" "before the placement"; do ha passa "FNX|passaggio|FNXK CROSSING OK ($s): cores at $MHZ MHz"; done\n'
         '  ha passa "FNX|da_a|solo_v4 -> raccolta|u_m/u_m4/u_passo/t_reg/C -> u_m/u_m4/u_raccolta/riga_reg/D"\n'
         """  read -r N CON D <<<"$(python3 -c 'import sys; x, y, w = map(int, sys.argv[1:4]); print(x * y, bin(int(sys.argv[4][6:], 16)).count("1"), max(1, w // 16384))' $CX $CY $PAROLE $MASCHERA)"\n"""
         '  ha passa "FNX|taglia|$CX x $CY core|$PAROLE parole|maschera ${MASCHERA#*h}"\n'
         '  ha passa "FNX|taglia_costruita|chiesti $N core, $CON con la memoria di $PAROLE parole|contati $N core, $CON con la memoria, $((N + CON*D)) URAM"\n'
         '  ha passa "FNX|forma|coda $CODA|cassetta $CASSETTA|stadi $STADI|corsia $CORSIA"; f="coda $CODA in lut, cassetta in $CASSETTA, $STADI stadi"; ha passa "FNX|forma_costruita|chiesta: $f|contati: $N core con $f"\n'
         '  ha passa "FNX|corsia_costruita|chiesta: $CORSIA|contati: $((8*CORSIA)) URAM, $((9*CORSIA)) registri e memorie"\n'
         '  ha passa "FNX|memoria_vivado|build|picco scritto da Vivado, MB: 41234|libera al minimo durante la build, MB: "; non_ha passa "non letta|"; non_ha passa "memoria_finita"\n'
         '  ULTIMI=(alu=1 " stadi=$N"); [ $STADI = 3 ] && ULTIMI=(alu=$((N+1)) "")      # the last stage of a core that has 3 is the end of the ALU\n'
         '  ha passa "FNX|pezzi|${ULTIMI[0]} cassetta=$((N+1)) coda=$((2*N))$([ $CORSIA = 0 ] || echo " corsia=1") memoria=$((CON*D)) passo=1 programma=$((N + 8*CORSIA)) raccolta=1${ULTIMI[1]}"; ha passa "FNX|generale|solo_v4|1 arrivi|"; ha passa "FNX|regola|finale|clock=$(LC_ALL=C printf %.1f $MHZ)|S=179.1|oggi=179.1|scambio=179.1|memoria=179.1|host=?|aws=250.0|passaggio=ok|conto_pezzi=100.00%|conto_severo=100.00%|errori=0|post_route: collegato tutto"\n'
         '  ha passa "FNX|build_errore|CRITICAL WARNING: [Route 35-7] finto"\n'
         '  ha passa "FNX|util_pezzi|| g_core[0].u_core | mod | 1271 |"; non_ha passa "g_core[1].u_core"\n'
         '  [ "$(grep -c "^FNX|util_pezzi|" <<<"$CONS")" = 13 ] && for p in u_rf u_alu u_passo u_raccolta u_consegna u_exchange g_lane.u_lane u_crossing; do ha passa "FNX|util_pezzi|| $p |"; done || { echo "ERRATO (passa): righe util_pezzi"; ok=0; okc=0; }\n  ha', 1),
        ('"|sim=PASS|build=codice_0|"; righe_giuste passa', '"min|build=codice_0|"; righe_giuste passa', 1),
        (Tra('  # il kit al posto giusto: test e file', '  grep -q "^vivado -mode batch -source build_all.tcl'), '', 1),
        (Tra('  [ "$(cat $T/waves_usato.tcl)" =', '  # freni: solo quelli'), '', 1),
        ('shutdown -h +1260', 'shutdown -h +1100', 1),
        (Tra('if vuole fallisce; then', 'if vuole tempi; then'), '', 1),
        ('simulazione e build fermate', 'build fermata', 1),
        ('s/^SIM_MAX_MIN=.*/SIM_MAX_MIN=0.1/; ', '', 1),
        ('MODO_SIM=lenta ', '', 1),
        ('  ha tempi "FNX|sim|esito=TEMPO_SCADUTO|codice=124|"; ha tempi "FNX|sim_ultima|AVANZAMENTO|ops=403/8077"\n', '', 1),
        ('FNX|tempi|post_place|"', 'FNX|tempi|post_place"; ha tempi "FNX|memoria_finita|build|"; non_ha tempi "build|memoria_finita"', 1),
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

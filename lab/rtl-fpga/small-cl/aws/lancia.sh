#!/bin/bash
# Made by small-cl/aws/make_commands.py from core-v4-shell/aws/lancia.sh: not to be changed by hand.
# Sintesi di prova del core v4 su una m7i.4xlarge (fatto da fai_aws.py da fase3/aws/lancia.sh: non si cambia a mano). Da eseguire in AWS CloudShell
# (us-east-1) da Mirco, con i suoi permessi. Piano: docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md.
# Uso:  export FNX_SHA=<commit> FNX_EMAIL=<email per il budget, facoltativa>
#       export FNX_CORE_X=<core> FNX_CORE_Y=<core> FNX_PAROLE=<parole di memoria per core> FNX_MASCHERA="<quello che stampa memory_mask.py>"
#       export FNX_MHZ=<frequenza dei core in MHz, da 170 a 250: le porte di AWS restano a 250>
#       export FNX_CODA=<posti nella coda degli invii di un core: 256 o 512> FNX_CASSETTA=<dove sta la cassetta di un core: lut o bram>
#       export FNX_STADI=<stadi di un core, da 3 a 14: gli stessi con cui si è compilato il programma> FNX_CORSIA=<1 se la macchina ha la corsia, 0 se no>
#       export FNX_AFI=chiaro FNX_BUCKET=<deposito di storage.sh>      solo se il file della sintesi deve diventare un'immagine FPGA (o FNX_AFI=cifrato)
#       export FNX_MMCM_CASCADE=1        solo se una corsa prima si è fermata perché Vivado non riesce a piazzare il generatore del clock
#       curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/small-cl/aws/lancia.sh | bash
# Cosa fa: scarica i file della corsa al commit, legge i tempi da tetto.sh, prepara uno user-data piccolo (i due freni,
# poi scarica sulla_macchina.sh al commit e ne controlla lo sha256; gli altri file li controlla sulla_macchina.sh con
# le impronte scritte qui), crea (se manca) un budget di 10 $/mese, accende una m7i.4xlarge con l'immagine FPGA
# Developer 1.19.5 (Vivado 2025.2) e disco gp3 da 200 GB, che si cancella da sola allo spegnimento, mette un allarme
# CloudWatch che la termina da fuori circa TETTO_MIN dopo l'accensione, aspetta che la corsa parta (max AVVIO_MIN):
# se non parte, la termina. Alla fine stampa da quando e fino a quando lanciare raccogli.sh.
# Crea solo: la macchina, il suo disco, l'allarme fnx-v4-<macchina> (raccogli.sh lo cancella) e, se manca, il ruolo
# di servizio AWSServiceRoleForCloudWatchEvents che AWS chiede per le azioni EC2 degli allarmi (gratis).
# Non crea chiavi, utenti, porte aperte, bucket o immagini FPGA. Con FNX_AFI la macchina ha il permesso di scrivere nel deposito, e basta,
# e il tetto si allunga di AFI_MIN minuti.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell imposta AWS_REGION, che vince su AWS_DEFAULT_REGION
AMI=ami-00a9175da40155cbe      # FPGA Developer AMI 1.19.5, Rocky 8.10, Vivado 2025.2 (la stessa della prova licenza del 19/12)
TIPO=m7i.4xlarge; ETI=fnx-prova; VAL=core-v4-sintesi; DISCO_GB=200
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
URL=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA
P=lab/rtl-fpga/core-v4-shell
W=${FNX_CARTELLA:-$HOME}/fnx-v4-$(date -u +%Y%m%d-%H%M%S); mkdir -p $W/carico; cd $W
python3 - <<'EOP' || { echo "ERRORE: la taglia della macchina, la forma dei core o la loro frequenza manca o non va bene: non accendo niente"; exit 1; }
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
    con, uram = bin(mask).count('1'), x * y + bin(mask).count('1') * max(1, w // 16384) + 8 * corsia
    bad += [f'{x} x {y} core: al massimo 255 per lato e 2048 in tutto'] * (x > 255 or y > 255 or x * y > 2048)
    bad += [f'{x} x {y} core: con la corsia al massimo 2047'] * (corsia and x * y == 2048)
    bad += [f'{v["FNX_STADI"]} stadi: con la corsia ce ne vogliono almeno 5'] * (corsia and int(v['FNX_STADI']) < 5)
    bad += [f'{w} parole per core: ci vuole una potenza di 2 fra 1024 e 32768'] * (w not in [1024 << k for k in range(6)])
    bad += [f'la maschera nomina il core {mask.bit_length() - 1}, ma i core sono {x * y}'] * (mask >> (x * y) != 0)
    bad += ['la maschera non dà la memoria a nessun core'] * (not mask)
    coda, cassetta = v['FNX_CODA'], v['FNX_CASSETTA']
    per_core = {'bram': 4.5, 'lut': 4}[cassetta]          # Yosys: cl-v4-merge/space_large.py controlla questi numeri
    bram, lut = per_core * x * y + 102, {('256', 'bram'): 2220, ('512', 'bram'): 2340, ('256', 'lut'): 2450, ('512', 'lut'): 2580}[coda, cassetta] * x * y + 33000 + (26000 + 180 * x * y) * corsia
    bad += [f'servono {uram} URAM, e per noi il chip ne ha 800'] * (uram > 800)
    bad += [f'servono circa {bram:g} Block RAM, e per noi il chip ne ha 1644: con la cassetta in {cassetta} al massimo {int((1644 - 102) / per_core)} core'] * (bram > 1644)
    bad += [f'servono circa {lut} LUT, e per noi il chip ne ha 1034432'] * (lut > 1034432)
print('\n'.join('ERRORE: ' + b for b in bad) or f'taglia: {x} x {y} core, {con} con la memoria di {w} parole; {uram} URAM, circa {bram:g} Block RAM ({100 * bram / 1644:.0f} %) e {lut} LUT ({100 * lut / 1034432:.0f} %)'
      + f'; coda degli invii {coda}, cassetta in {cassetta}; {v["FNX_STADI"]} stadi; {"con la" if corsia else "senza"} corsia' + f'; FNX_MMCM_CASCADE {"acceso" if c == "1" else "spento"}')
sys.exit(bool(bad))
EOP
FNX_AFI=${FNX_AFI:-} FNX_BUCKET=${FNX_BUCKET:-}
case "$FNX_AFI" in ""|chiaro|cifrato) ;; *) echo "ERRORE: FNX_AFI=$FNX_AFI: ci vuole chiaro o cifrato. Se è il nome di un'immagine rimasto da un altro comando: unset FNX_AFI, e rilancia"; exit 1;; esac
[ -z "$FNX_AFI" ] || [[ "$FNX_BUCKET" =~ ^fnx-afi-[a-z0-9]{12}$ ]] || { echo "ERRORE: con FNX_AFI ci vuole il deposito: export FNX_BUCKET=<quello che stampa storage.sh>"; exit 1; }
echo "== 1. file della corsa al commit $FNX_SHA"
# file che la macchina scarica e controlla (percorsi dalla radice del repo); sulla_macchina.sh lo controlla lo user-data
FILE="lab/rtl-fpga/small-cl/aws/tetto.sh
  $P/aws/rapporti.tcl
  $P/aws/make_clock.py
  $P/aws/kit_clock.py
  lab/rtl-fpga/small-cl/aws/check_crossings.tcl
  $P/rtl/fnx_cl_f2.sv
  $P/rtl/fnx4_sizes.vh
  $P/rtl/fnxk_clock_cfg.vh
  lab/rtl-fpga/fase3/f2/fnx_cl_f2_defines.vh
  lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v
  lab/rtl-fpga/fase3/rtl/fnx_nodo.sv
  lab/rtl-fpga/core-v4/rtl/fnx4_alu.sv
  lab/rtl-fpga/core-v4/rtl/fnx4_core.sv
  lab/rtl-fpga/core-v4/rtl/fnx4_passo.sv
  lab/rtl-fpga/core-v4/rtl/fnx4_raccolta.sv
  lab/rtl-fpga/core-v4/rtl/fnx4_consegna.sv
  lab/rtl-fpga/lane-circuit/rtl/fnx5_lane.sv
  lab/rtl-fpga/lane-circuit/rtl/fnx5_crossing.sv
  lab/rtl-fpga/core-v4/rtl/fnx4_macchina.sv
  lab/rtl-fpga/scambio-pcim/rtl/fnxs_crc.svh
  lab/rtl-fpga/scambio-pcim/rtl/fnxs_send.sv
  lab/rtl-fpga/scambio-pcim/rtl/fnxs_receive.sv
  lab/rtl-fpga/scambio-pcim/rtl/fnxs_exchange.sv
  lab/rtl-fpga/exchange-shell/rtl/exchange_skid.sv
  lab/rtl-fpga/exchange-shell/rtl/exchange_ocl_tap.sv
  lab/rtl-fpga/exchange-shell/rtl/exchange_shell.sv
  $P/rtl/fnxk_cross.sv
  $P/rtl/fnxk_control.sv
  $P/rtl/fnxk_flush.sv
  $P/rtl/fnxk_crossing.sv
  $P/rtl/fnxk_clock.sv
  $P/rtl/fnx4_per_cl.sv
  $P/rtl/fnx4_cl.sv"
[ -z "$FNX_AFI" ] || FILE+="
  lab/rtl-fpga/small-cl/aws/afi_on_machine.sh
  lab/rtl-fpga/small-cl/aws/afi_encrypt.tcl
  lab/rtl-fpga/small-cl/aws/save_dcp.sh"
for f in $FILE lab/rtl-fpga/small-cl/aws/sulla_macchina.sh; do
  # FNX_LOCALE=<radice del repo>: copia locale, solo per le prove su questa macchina (test_aws_finto.sh, test_macchina.sh)
  if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/$f" carico/; else curl -fsSL "$URL/$f" -o carico/$(basename $f); fi
done
python3 - carico <<'EOP' || { echo "ERRORE: il circuito da spedire non è quello con lo scambio: non accendo niente"; exit 1; }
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
for v in TETTO_MIN AVVIO_MIN PRESTO_MIN LIMITE_MIN AFI_MIN; do
  grep -qE "^$v=[0-9]+$" carico/tetto.sh || { echo "ERRORE: tetto.sh illeggibile ($v)"; exit 1; }
done
. carico/tetto.sh
[ -z "$FNX_AFI" ] || { TETTO_MIN=$((TETTO_MIN + AFI_MIN)); LIMITE_MIN=$((LIMITE_MIN + AFI_MIN)); }
# allarme: TETTO_MIN/5 periodi da 300 s; CloudWatch vuole periodi x durata <= 1 giorno
[ $((TETTO_MIN % 5)) = 0 ] && [ $((TETTO_MIN / 5 * 300)) -le 86400 ] || { echo "ERRORE: tetto di $TETTO_MIN min oltre il limite dell'allarme (1440 min, multiplo di 5)"; exit 1; }
echo "tetto $TETTO_MIN min dall'avvio, avvio al più $AVVIO_MIN min"
echo "== 1b. user-data"
IMPRONTE=$(for f in $FILE; do printf '%s %s;' "$(sha256sum carico/$(basename $f) | cut -c1-64)" $f; done)
H=$(sha256sum carico/sulla_macchina.sh | cut -c1-64)
cat > user-data.sh <<EOF
#!/bin/bash
# Sintesi del core v4: user-data di lancia.sh (root). Prima i due freni, poi sulla_macchina.sh al commit, se lo sha256 torna.
export TETTO_MIN=$TETTO_MIN FNX_SHA=$FNX_SHA FNX_T0=\$(date +%s)
export FNX_IMPRONTE="$IMPRONTE"
export FNX_CORE_X=$FNX_CORE_X FNX_CORE_Y=$FNX_CORE_Y FNX_PAROLE=$FNX_PAROLE FNX_MASCHERA="$FNX_MASCHERA" FNX_MHZ=$FNX_MHZ FNX_CODA=$FNX_CODA FNX_CASSETTA=$FNX_CASSETTA FNX_STADI=$FNX_STADI FNX_CORSIA=$FNX_CORSIA FNX_MMCM_CASCADE=${FNX_MMCM_CASCADE:-0}${FNX_AFI:+ FNX_AFI=$FNX_AFI FNX_BUCKET=$FNX_BUCKET}
shutdown -h +\$TETTO_MIN "core-v4-sintesi: tetto"
nohup bash -c "sleep \${FNX_FRENO_S:-\$((TETTO_MIN*60))}; poweroff -f" >/dev/null 2>&1 &
D=\${FNX_DIR:-/root/fnx}; mkdir -p \$D; cd \$D
CON=\${FNX_CON:-/dev/ttyS0}; [ -w \$CON ] || CON=/dev/console
if [ -n "\${FNX_SORGENTE:-}" ]; then cp "\$FNX_SORGENTE/lab/rtl-fpga/small-cl/aws/sulla_macchina.sh" sulla_macchina.sh
else timeout -k 5 300 curl -fsSL --retry 5 -m 60 $URL/lab/rtl-fpga/small-cl/aws/sulla_macchina.sh -o sulla_macchina.sh; fi
[ "\$(sha256sum sulla_macchina.sh 2>/dev/null | cut -c1-64)" = $H ] && exec bash sulla_macchina.sh
R=\$(echo "FNX|INIZIO|\$(date -u +%FT%TZ)|user-data"; echo "FNX|ERRORE|sulla_macchina.sh mancante o diverso dal commit")
{ echo "\$R"; echo "FNX|FINE|0min|file|righe=3|errori=1|impronta=\$(echo "\$R" | tr -d '\n' | md5sum | cut -c1-12)"; } >> \$CON
EOF
B=$(wc -c < user-data.sh); echo "user-data: $B byte"; [ "$B" -lt 16000 ] || { echo "ERRORE: user-data oltre 16 KB"; exit 1; }
[ "${FNX_SOLO_USERDATA:-0}" = 1 ] && { echo "solo user-data: $W/user-data.sh"; exit 0; }
echo "== 2. account e immagine"
aws sts get-caller-identity --query Account --output text
IFS=$'\t' read -r NOME RADICE <<<"$(aws ec2 describe-images --image-ids $AMI --query 'Images[0].[Name,RootDeviceName]' --output text)"
GB=$(aws ec2 describe-images --image-ids $AMI --query "Images[0].BlockDeviceMappings[?DeviceName=='$RADICE'].Ebs.VolumeSize | [0]" --output text)
case "$GB" in ''|*[!0-9]*) echo "ERRORE: dimensione del disco non letta ($GB)"; exit 1;; esac
echo "immagine: $NOME  disco dell'immagine: $RADICE $GB GB, portato a $DISCO_GB GB"
case "$NOME" in *FPGA*Developer*|*FPGA*Dev*|*fpga*dev*) ;; *) echo "ERRORE: immagine inattesa"; exit 1;; esac
[ "$GB" -le $DISCO_GB ] || { echo "ERRORE: il disco dell'immagine ($GB GB) è più grande dei $DISCO_GB GB del conto del costo"; exit 1; }
# il deposito dev'essere nostro e il permesso pronto prima di accendere: se no la sintesi si paga e il file si perde
if [ -n "$FNX_AFI" ]; then
  OUT=$(aws s3api get-bucket-tagging --bucket "$FNX_BUCKET" --query "TagSet[?Key=='$ETI'].Value | [0]" --output text 2>&1) && [ "$OUT" = f2-exchange ] \
    || { echo "ERRORE: il deposito $FNX_BUCKET non c'è o non è di storage.sh ($OUT): non accendo niente"; exit 1; }
  OUT=$(aws iam get-instance-profile --instance-profile-name fnx-afi-writer --query 'length(InstanceProfile.Roles)' --output text 2>&1) && [ "$OUT" = 1 ] \
    || { echo "ERRORE: manca il permesso di scrivere nel deposito (profilo fnx-afi-writer: $OUT). Prima storage.sh create: non accendo niente"; exit 1; }
  echo "file per l'immagine FPGA: $FNX_AFI, nel deposito $FNX_BUCKET"
fi
ATTIVE=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'length(Reservations[].Instances[])' --output text)
[ "$ATTIVE" = 0 ] || { echo "ERRORE: c'è già una macchina della corsa ($ATTIVE): prima raccogli.sh, con questo comando:"; echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"; exit 1; }
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
[ "$VPC" != None ] || { echo "ERRORE: nessuna VPC predefinita (si crea con 'aws ec2 create-default-vpc', gratis: chiedere prima)"; exit 1; }
# zone che offrono la m7i.4xlarge e la sottorete predefinita di ognuna: se una zona non ha posto, si prova la seguente
ZONE=$(aws ec2 describe-instance-type-offerings --location-type availability-zone --filters Name=instance-type,Values=$TIPO \
  --query 'InstanceTypeOfferings[].Location' --output text)
[ -n "$ZONE" ] && [ "$ZONE" != None ] || { echo "ERRORE: nessuna zona di us-east-1 offre la $TIPO"; exit 1; }
echo "zone con la $TIPO: $ZONE"
# l'allarme che termina la macchina da fuori chiede il ruolo di servizio di CloudWatch Events (guida CloudWatch,
# "Stop, terminate, reboot, or recover an EC2 instance"): se manca si crea ora, prima di spendere
if aws iam get-role --role-name AWSServiceRoleForCloudWatchEvents >/dev/null 2>&1; then echo "ruolo per l'allarme: c'è"
elif OUT=$(aws iam create-service-linked-role --aws-service-name events.amazonaws.com 2>&1); then
  echo "ruolo per l'allarme: creato (AWSServiceRoleForCloudWatchEvents, gratis)"
elif grep -q 'has been taken' <<<"$OUT"; then echo "ruolo per l'allarme: c'è (già creato)"
else echo "ERRORE: ruolo per l'allarme non creato ($OUT): senza il freno esterno non accendo"; exit 1; fi
echo "== 3. budget (facoltativo)"
if [ -n "${FNX_EMAIL:-}" ]; then
  ACC=$(aws sts get-caller-identity --query Account --output text)
  if aws budgets describe-budget --account-id $ACC --budget-name fnx-10usd-mese >/dev/null 2>&1; then echo "budget già presente"
  else
    aws budgets create-budget --account-id $ACC \
      --budget '{"BudgetName":"fnx-10usd-mese","BudgetLimit":{"Amount":"10","Unit":"USD"},"TimeUnit":"MONTHLY","BudgetType":"COST"}' \
      --notifications-with-subscribers "[{\"Notification\":{\"NotificationType\":\"ACTUAL\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":80,\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$FNX_EMAIL\"}]},{\"Notification\":{\"NotificationType\":\"ACTUAL\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":100,\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$FNX_EMAIL\"}]}]" \
      && echo "budget creato: 10 \$/mese, avviso all'80% e al 100%" || echo "ATTENZIONE: budget NON creato (la corsa va avanti: il freno vero è il tetto di $TETTO_MIN min)"
  fi
else echo "FNX_EMAIL vuota: budget non creato"; fi
ETI_AFI=""; [ -z "$FNX_AFI" ] || ETI_AFI=",{Key=fnx-afi,Value=$FNX_AFI}"      # raccogli.sh ne ricava il tetto
args() { # $1 = sottorete
  ARGS=(--image-id $AMI --instance-type $TIPO --count 1 --user-data file://user-data.sh --subnet-id $1
    --instance-initiated-shutdown-behavior terminate
    --block-device-mappings "[{\"DeviceName\":\"$RADICE\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\",\"VolumeSize\":$DISCO_GB}}]"
    --tag-specifications "ResourceType=instance,Tags=[{Key=$ETI,Value=$VAL},{Key=Name,Value=fnx-core-v4-sintesi}$ETI_AFI]"
                         "ResourceType=volume,Tags=[{Key=$ETI,Value=$VAL}]")
  [ -z "$FNX_AFI" ] || ARGS+=(--iam-instance-profile Name=fnx-afi-writer); }
echo "== 4. prova a secco (non spende) e accensione, zona per zona"
ID=""
for Z in $ZONE; do
  SUB=$(aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC Name=default-for-az,Values=true Name=availability-zone,Values=$Z \
    --query 'Subnets[0].SubnetId' --output text)
  [ -n "$SUB" ] && [ "$SUB" != None ] || { echo "  $Z: nessuna sottorete predefinita, salto"; continue; }
  args $SUB
  if OUT=$(aws ec2 run-instances "${ARGS[@]}" --dry-run 2>&1); then :; fi
  case "$OUT" in *DryRunOperation*) ;; *OptInRequired*) echo "ERRORE: manca l'abbonamento Marketplace all'immagine"; exit 1;;
    *) echo "ERRORE (prova a secco, $Z): $OUT"; exit 1;; esac
  E=$(mktemp)
  if OUT=$(aws ec2 run-instances "${ARGS[@]}" --query 'Instances[0].InstanceId' --output text 2>$E); then rm -f $E
    [[ "$OUT" =~ ^i-[0-9a-zA-Z]+$ ]] || { echo "ERRORE: AWS ha acceso una macchina ma il suo nome non si legge ('$OUT'): cercala in EC2 > Istanze con l'etichetta fnx-prova=core-v4-sintesi e terminala"; exit 1; }
    ID=$OUT; echo "  $Z: accesa"; break; fi
  OUT="$OUT $(cat $E)"; rm -f $E
  case "$OUT" in *InsufficientInstanceCapacity*|*Unsupported*) echo "  $Z: nessun posto ($OUT), provo la zona seguente";;
    *VcpuLimitExceeded*) echo "ERRORE: quota delle macchine Standard insufficiente (servono 16 vCPU: c'è un'altra macchina Standard accesa?)"; exit 1;;
    *) echo "ERRORE: $OUT"; exit 1;; esac
done
[ -n "$ID" ] || { echo "ERRORE: nessuna zona ha posto per la $TIPO adesso: riprova più tardi (non si è speso niente)"; exit 1; }
echo "$ID" > $W/istanza.txt; echo "macchina: $ID  (cartella $W)"
echo "se questa pagina si chiude, la corsa va avanti da sola: si controlla e si raccoglie con questo comando"; echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"
# freno esterno: CPUUtilization (misurata da AWS fuori dalla macchina, ogni 5 min) >= 0 per TETTO_MIN/5 punti di
# fila: l'allarme scatta circa TETTO_MIN dopo l'accensione anche se la macchina è bloccata, e la termina. Punti
# mancanti = non scatta (con "breaching" scatterebbe subito, perché prima dell'accensione non ci sono punti).
if aws cloudwatch put-metric-alarm --alarm-name fnx-v4-$ID --namespace AWS/EC2 --metric-name CPUUtilization \
     --dimensions Name=InstanceId,Value=$ID --statistic Maximum --period 300 --evaluation-periods $((TETTO_MIN/5)) \
     --datapoints-to-alarm $((TETTO_MIN/5)) --threshold 0 --comparison-operator GreaterThanOrEqualToThreshold \
     --treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate \
   && [ "$(aws cloudwatch describe-alarms --alarm-names fnx-v4-$ID --query 'length(MetricAlarms)' --output text)" = 1 ]; then
  echo "allarme fnx-v4-$ID: termina la macchina circa $TETTO_MIN min dopo l'accensione"
else
  echo "ERRORE: allarme non creato: termino la macchina (senza il freno esterno non si parte)"
  aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text \
    || echo "ERRORE: terminazione NON riuscita: lancia raccogli.sh o console EC2 > $ID > Terminate"
  exit 1
fi
# le ore per raccogli.sh, contate dall'accensione come l'allarme
LT=$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].LaunchTime' --output text 2>/dev/null || true)
T_L=$(date -u -d "$LT" +%s 2>/dev/null || date -u +%s)
ora() { TZ=Europe/Rome date -d @$((T_L + $1*60)) '+%d/%m alle %H:%M'; }   # sempre ora italiana
echo "== 5. attendo FNX|INIZIO sulla console (max $AVVIO_MIN min)"
for i in $(seq 1 $((AVVIO_MIN*2))); do
  sleep ${FNX_ATTESA_S:-30}
  C=$(aws ec2 get-console-output --instance-id $ID --latest --output text --query Output 2>/dev/null || true)
  if grep -qF 'FNX|INIZIO|' <<<"$C"; then
    if grep -qF 'FNX|FINE|' <<<"$C"; then echo "ERRORE: la corsa si è fermata subito:"; grep -a 'FNX|' <<<"$C" | sed 's/^.*FNX|/FNX|/'
      echo "Lancia raccogli.sh adesso (termina la macchina):"; echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"; exit 1; fi
    echo "CORSA PARTITA dopo $((i/2)) min."
    echo "Se va tutto bene la corsa finisce dal $(ora $PRESTO_MIN) in poi: lancia raccogli.sh (stesso FNX_SHA, con export) da quell'ora."
    echo "Se qualcosa si ferma presto (la sintesi che non legge il codice) la corsa finisce prima e la macchina resta accesa"
    echo "senza lavoro (0,94 euro l'ora): per non pagarle, lancia raccogli.sh anche fra circa un'ora ($(ora 60)); se la corsa"
    echo "non è finita non tocca niente."
    echo "Se raccogli.sh dice 'non ancora finita', dice anche a che ora rilanciarlo. Ora limite: $(ora $LIMITE_MIN)."
    echo "Il $(ora $TETTO_MIN) la macchina si cancella da sola e le righe si perdono. Tutte le ore sono italiane."
    echo "Il comando per raccogliere, sempre questo:"; echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"
    exit 0; fi
  echo "  ... $((i*30/60)) min"
done
echo "ERRORE: la corsa non è partita in $AVVIO_MIN min: termino la macchina"
aws ec2 get-console-output --instance-id $ID --latest --output text --query Output > $W/console.txt 2>&1 || true
# qui lo user-data non è partito: sulla macchina non ci sono freni, l'allarme si toglie solo a terminazione confermata
if aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text \
   && aws ec2 wait instance-terminated --instance-ids $ID \
   && [ "$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].State.Name' --output text)" = terminated ]; then
  echo "terminata"
  aws cloudwatch delete-alarms --alarm-names fnx-v4-$ID || echo "ATTENZIONE: allarme fnx-v4-$ID non cancellato: lo cancella raccogli.sh"
else echo "ERRORE: terminazione NON riuscita: l'allarme fnx-v4-$ID resta e la termina dopo circa $TETTO_MIN min; lancia raccogli.sh (la termina) o console EC2 > $ID > Terminate"; fi
echo "console salvata in $W/console.txt"; exit 1

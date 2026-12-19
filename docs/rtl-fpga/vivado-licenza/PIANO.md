# Prova della licenza Vivado per la VU47P (F2): piano (19/12/2026)

Richiesta: Mirco, 19/12 08:33 UTC ("si" alla prova di circa 2 €, proposta dal coordinatore). Programmi in
`lab/rtl-fpga/vivado-licenza/`. Questo file è il piano: i risultati vanno in `RISULTATI.md` (stessa cartella).

## Cosa si vuole sapere

1. **Licenza:** l'immagine AWS "FPGA Developer AMI" dà a Vivado una licenza valida per la parte della F2
   (`xcvu47p-fsvh2892-2-e`, RIPORTATO da `aws/aws-fpga` ramo `f2`, `build_all.tcl`) **su una macchina non F**
   (m7i)? Oggi è solo RIPORTATO da un ingegnere AWS in un forum (`FASE0-crediti-quota.md` §4). Prova: le righe del
   log di Vivado `Got license for feature 'Synthesis' and/or device 'xcvu47p'` e lo stesso per `Implementation`;
   l'errore contrario è `A valid license was not found`.
2. **Risorse e frequenza (MISURATO, primo numero vero):** il banco dei registri della prova A2 di N4, variante 3
   "diviso" (`lab/rtl-fpga/n4-memoria/a2/rf_2w4r_diviso.v`, usato così com'è) e, se il tempo basta, la variante 2d
   (`rf_2w4r_lvt_xor_m8.v`). Sintesi, piazzamento e collegamento fuori contesto (out-of-context) sulla VU47P -2.
   Si confrontano i BRAM e i LUT con quelli di Yosys (`RISULTATI-A4-A2.md`, tabella A2).

## Cosa esiste già (cercato prima di proporre)

- `FASE0-crediti-quota.md` §4: la licenza è RIPORTATA, mai provata. §3.1: quota Standard 64 vCPU (ora approvata,
  RIPORTATO dall'email AWS incollata da Mirco il 19/12).
- `n4-memoria/RISULTATI-A4-A2.md`: celle Yosys delle varianti (BRAM, LUT); i tempi sono "NON verificato".
- Nessuna sintesi Vivado nel repository (`grep -ril vivado lab/` trova solo testi e Yosys). Nessuna cartella
  `vivado-licenza`. Quindi la prova non esiste: si fa.
- Immagine: `aws/aws-fpga` ramo `f2`, `User_Guide_AWS_EC2_FPGA_Development_Kit.md` r. 217-224: versione **1.19.5**,
  `ami-00a9175da40155cbe` in us-east-1, Vivado 2025.2, Rocky Linux 8.10; "free-to-use ... on a variety of AWS EC2
  instance types" (RIPORTATO). Pagina Marketplace `prodview-7mukkbz7l2uvu`: software 0 $, abbonamento obbligatorio.

## Come (perché senza chiave di accesso)

Nessuna chiave IAM: non si incolla in chat, e nelle impostazioni dell'ambiente la vede solo una sessione nuova.
Mirco usa **AWS CloudShell** (terminale gratuito nella console, con i suoi permessi): incolla un comando che scarica
`lancia.sh` dal repository a un commit fissato e lo esegue.

```
Mirco (CloudShell) ── lancia.sh ──► run-instances m7i.4xlarge, AMI 1.19.5, user-data = sulla_macchina.sh + file
                                     │ attende "FNX|INIZIO" sulla console seriale (max 15 min, altrimenti termina)
macchina ── sulla_macchina.sh: shutdown -h +100 (tetto), trova Vivado, 2 corse vivado -mode batch (prova.tcl)
         └── scrive righe "FNX|..." sulla console seriale, poi resta accesa fino al tetto dei 100 min
Mirco (CloudShell) ── raccogli.sh ──► aspetta FNX|FINE al più 10 min; se c'è: salva la console, termina la macchina,
                                       controlla che non resti né la macchina né un disco della prova; stampa il
                                       riassunto. Se non c'è: si rilancia fra 10 min; la termina comunque se
                                       dopo 20 min non c'è FNX|INIZIO o se è accesa da 115 min
Mirco ── incolla il riassunto (o carica il file) in chat ──► io scrivo RISULTATI.md
```

- **Spegnimento:** `InstanceInitiatedShutdownBehavior=terminate` e disco con `DeleteOnTermination=true`: lo
  spegnimento dal sistema cancella macchina e disco. Tre freni: (a) `shutdown -h +100` alla prima riga sulla
  macchina; (b) `lancia.sh` termina la macchina se in 15 min non vede `FNX|INIZIO` (user-data non partito);
  (c) `raccogli.sh` termina e controlla. Freno manuale: console EC2, Terminate. Un secondo freno indipendente
  (`sleep` + `poweroff -f`) resta anche se `shutdown` fallisse. CloudShell chiude la sessione dopo 20-30 min senza
  tasti premuti (RIPORTATO, [limiti CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html)):
  per questo `lancia.sh` attende al più 15 min e `raccogli.sh` al più 10.
- **Budget:** `lancia.sh` crea un budget mensile da 10 $ con avviso via email all'80% e al 100% del reale, se Mirco
  passa la sua email in `FNX_EMAIL` (non la vedo io). Il budget avvisa con ore di ritardo: il freno vero sono i 100 min.
- **Niente IMDSv2 obbligatorio e indirizzo pubblico lasciato:** se la licenza controlla la macchina via metadati o
  rete, toglierli darebbe un falso "no". Nessuna porta aperta in entrata (gruppo di sicurezza predefinito, nessuna
  chiave SSH).
- **Strumenti esterni così come sono:** Vivado e l'immagine non si toccano; i file N4 si usano senza modificarli,
  dentro un involucro nostro (`involucro_*.v`) che registra ingressi e uscite, così i percorsi misurati sono da
  registro a registro.

## Frequenza: come si legge

Clock a 1,6 ns (625 MHz). Dopo il collegamento: WNS (setup) e WPWS (larghezza d'impulso: è il limite dei BRAM,
DS923). Periodo minimo = max(1,6 − WNS, 1,6 − WPWS); frequenza = 1000 / periodo minimo (MHz). È la frequenza del
solo banco dei registri con ingressi e uscite registrati: un tetto per il core, non la frequenza del core (che arriva
con la fase 3). DS923 dice 637 MHz per i BRAM -2 in READ_FIRST (RIPORTATO, `RISULTATI-A4-A2.md`).

## Costo (STIMATO, `costo.py`, rifatto in `costo.awk`)

m7i.4xlarge 0,8064 $/h (RIPORTATO, listino del 14/12, `docs/rtl-fpga/PIANO.md` r. 111), al più 15 min di avvio più
100 min di tetto (115 min), disco gp3 fino a 300 GB a 0,08 $/GB-mese (esempio della pagina EBS), IPv4 pubblico 0,005 $/h, cambio 1,0855 e IVA 22% (come `piano-v4/costi_v4.py`). Risultato (`risultati/costo.txt`): **al più
1,82 €** con IVA, circa 0,71 € se la prova dura 45 min. Se il conto supera 2 € ci si ferma prima di lanciare.

## Durata (STIMATO, lavoro per lavoro)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Avvio della macchina e prima lettura del disco | 5-10 min | immagine grande letta dal disco a pezzi la prima volta |
| Vivado: caricare la VU47P | 3-6 min per corsa | parte grande (1,3 M LUT) |
| Sintesi + piazzamento + collegamento del banco diviso | 5-10 min | 8 RAMB18, meno di 200 celle |
| Lo stesso per la 2d | 5-12 min | 64 RAM64M8 e 8 RAMB36 |
| Totale macchina | 25-45 min, tetto 100 | |

## Piano B

- **Licenza rifiutata su m7i:** la stessa prova su una f2.6xlarge (serve quota F, oggi 0: richiesta in corso) o
  la catena di `FASE0-crediti-quota.md` §3.2; prima si cerca nel log quale licenza Vivado ha cercato e dove.
- **User-data non partito:** `lancia.sh` termina entro 15 min (costo al più 15 min = 0,24 € STIMATO, `costo.py` con 15 min); si legge la
  console salvata e si corregge lo script.
- **Vivado non trovato o in errore:** la macchina scrive `vivado_settings|NON_TROVATO` o le ultime righe dell'uscita di
  Vivado (`FNX|uscita|`), poi `FINE`; `raccogli.sh` la termina. Costo: fino a quando si lancia `raccogli.sh`, al più
  100 min (1,82 € con l'avvio).
- **Abbonamento Marketplace mancante:** `lancia.sh` prova prima con `--dry-run` e lo dice senza spendere.
- **Account senza VPC predefinita:** `lancia.sh` lo dice e si ferma; piano: si crea con
  `aws ec2 create-default-vpc` (gratis), con il sì di Mirco.

## Non in questa prova

- Il core intero della fase 3 (non esiste ancora): qui solo il banco dei registri.
- La quota F e le istanze F2: non servono per la sintesi.
- Ricerca della frequenza massima con più corse a periodi diversi: una corsa, periodo stretto.

# Revisore esterno, giro 2: contratto ISA versione 2 (banco dei registri diviso) — 19/12/2026

Revisore: un'altra istanza di Claude, indipendente. Ha ricevuto solo i file e la domanda. Non ha letto gli altri file in `gstack/`.

Domanda: il contratto ISA v2 è giusto? È coerente in tutte le sue sezioni e con i documenti da cui nasce? Le
affermazioni hanno l'etichetta giusta?

File letti: `docs/rtl-fpga/contratti/ISA.md` (tutto, ramo `claude/agenti`, commit e929807), `isa.csv`,
`n4-memoria/BANCO-DIVISO.md` (senza la tabella "Revisione"), le righe di `RISULTATI-A4-A2.md` e `N4-MEMORIA.md` che
citano `ISA.md` o la decisione del 19/12, `lab/rtl-fpga/n4-memoria/banco-diviso/` (script e risultati), `CLAUDE.md` e
la regola dei contratti in `PIANO-v4.md` (r. 130-134). Ho letto anche `ISA.md` v1 (`git show 34f4103~1:...`) per
controllare le righe citate.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO)

## Cosa ho rifatto io (MISURATO dal revisore, copie in `/tmp/rev-isa2b-est/`)

1. **Allocazione vera, fatta da me in modo indipendente** (`alloc_greedy.py`, scritto da zero, non copiato dagli script
   del thread; legge `/tmp/n4/*/prog.pkl`). Ogni valore occupa un registro da emissione + 1 (scrittura in volo, §2
   punto 5) fino all'ultima lettura. Se il valore si legge nel Vcycle dopo, occupa anche [0, lettura]. Se lo legge
   l'host a fine Vcycle, resta fino a VCPL. Per i `SEND` l'occupazione parte dal ciclo dopo l'emissione nel core che
   manda, con il tempo di arrivo t + L + h + 1 della §4. I registri si assegnano in modo avido, controllando che non ci
   siano sovrapposizioni. I registri dell'host si aggiungono a parte, nel modo prudente.
   - Gemmini 16×16, k 80: pipeline al più **1.504** registri, rete al più **84**, pipeline + rete + host al più 1.534.
     Con Rn = 256 stanno 80 core su 80. Con Rn = 1.024 non ne stanno 4: l'allocatore avido non è ottimo, i valori
     vivi dicono 3.
   - 64 core, 8 FPGA, k 256: pipeline al più **350**, rete al più **133**, totale al più **1.252**. Con Rn = 256 stanno
     2.048 core su 2.048. Con Rn = 128 non ne sta 1.
   - Quindi Rn = 256 è confermato con un'allocazione costruita, non solo con i valori vivi. Gli stessi numeri (1.504,
     133, 1.252) sono in `BANCO-DIVISO.md`.
2. **Violazioni della regola v2 nei programmi di oggi** (`viola.py`): Gemmini 80 core su 80 (3.031 `SEND` con
   `#rd` < 1.792 e 208 scritture della pipeline con rd ≥ 1.792); 64 core 2.047 su 2.048 (83.154 `SEND`). Torna con la
   §9: "il compilatore di oggi la viola in quasi tutti i core".
3. **Numeri riletti dai risultati** (`risultati/*.txt`, `*.tsv`): Pv 1.187 / 1.149 / 1.096 nei core 28, 30 e 36 di
   Gemmini; Nv 133 nel core (3, 230); somma Pv + Nv + Hv al più 1.226 in Gemmini e 1.252 nel 64 core; core che stanno
   per Rn = 128 / 256 / 512 / 1.024; celle Yosys (rete 256 in LUTRAM: 4 RAMB36E2, 48 RAM64M8, 88 + 68 LUT = 156 di
   logica, 540 LUT con le RAM64M8, 24.576 bit); 420 / 504 dai conti in python e in awk; Verilator: 0 errori nel banco
   giusto e 31.292 cicli con errori in quello rotto. Tutto uguale a `BANCO-DIVISO.md` e a `ISA.md` §0.
4. **Righe di `ISA.md` v1 citate in `RISULTATI-A4-A2.md`** (r. 123, 124-125 e 126 della v1): giuste.
5. **Coerenza interna di `ISA.md` v2:**
   - §1, §2 punto 5, §4 e §8 dicono la stessa regola: la pipeline scrive solo in 0 … R − Rn − 1, `SEND` solo in
     R − Rn … R − 1, l'host in una parte qualsiasi.
   - `Rn` è un parametro senza campo nell'istruzione (§1 r. 49-51). Sta nel JSON (§8).
   - `isa.csv` non cambia e non deve cambiare.
   - Il cambio è scritto in fondo al file (§9) e richiamato in cima (r. 3), come chiede `PIANO-v4.md` r. 132-134.
   - Rn = 256 è segnato "deciso da Claude, da rivedere" (§9, r. 211). L'avviso ai thread è passato al coordinatore
     ed è dichiarato.
   - Il banco `rf_diviso_rete256_lutram.v` fa quello che dice il contratto: legge la parte della rete se
     `&ra[10:8]`, cioè se ra ≥ 1.792.

## Rilievi provati

**B1 (BASSO) — In `N4-MEMORIA.md` i numeri di riga di `ISA.md` sono rimasti quelli della v1.** Le r. 51 e 147 citano
"`ISA.md` r. 38-40" per i tetti della codifica (W ≤ 32.768). Nella v2 quei tetti stanno alle r. 49-51. Prova:
`sed -n 38,40p ISA.md` dà "## 1. Macchina", una riga vuota e "- **Macchina** = F FPGA …", mentre `sed -n 49,51p` dà
"R, Rn, W, … tetti". In `RISULTATI-A4-A2.md` lo stesso difetto è già corretto (lì c'è scritto "v1"). Correzione:
scrivere "`ISA.md` r. 49-51" oppure "`ISA.md` v1 r. 38-40".

**B2 (BASSO) — Frasi su "`ISA.md` com'è" che oggi valgono solo per la v1.** `RISULTATI-A4-A2.md` dice:
- r. 102: "Con il contratto di oggi (2 scritture) … 8 BRAM";
- r. 104: "con `ISA.md` §4 com'è, O8 non aggiunge core";
- r. 127: "`ISA.md` com'è";
- r. 131: "Con il contratto com'è".

`N4-MEMORIA.md` r. 68 dice: "Con le 2 scritture di `ISA.md` §4 com'è".

`ISA.md` §4 oggi (v2, r. 140-142) dice invece una sola scrittura per memoria e 4 BRAM. Chi legge quelle righe da sole
trova il contrario del contratto attuale. Il danno è piccolo, perché le stesse pagine dicono subito dopo che la v2 ha
cambiato la regola: `RISULTATI-A4-A2.md` r. 64 e r. 133-136, `N4-MEMORIA.md` r. 73-74. Correzione: "`ISA.md` v1 §4".

**B3 (BASSO) — In `ISA.md` manca l'etichetta RIPORTATO sulla conferma dei revisori.** La r. 33 dice: "lo hanno
confermato i revisori del 19/12 con un'allocazione vera (riallocazione e modello di riferimento: stesse uscite)",
senza etichetta. `BANCO-DIVISO.md` r. 20-23 dice la stessa cosa come RIPORTATO dai rapporti dei revisori. Il contenuto
è giusto: l'ho rifatto io con un'allocazione indipendente (punto 1 sopra). Ho rifatto la parte sull'allocazione, non la
corsa del modello di riferimento. Correzione: "(RIPORTATO dai rapporti dei revisori in `n4-memoria/gstack/`)".

**B4 (BASSO) — Il nome "ISA v2" e il numero `isa` = 2 sono già usati nel piano per altri cambi.**
- `PIANO-v4.md` r. 396 dice che la regola del giro "corri da solo" "alza la versione (campo `isa` = 2 …)". Oggi `isa`
  = 2 è il banco diviso (`ISA.md` r. 194).
- `PIANO-v4.md` r. 287-322 e 399, 505-506, e `controllo-piano/CONTROLLO.md` r. 165 e 361 (decisione D4 di Mirco:
  "ISA v2 prima o dopo il core della fase 3?") chiamano "ISA v2" lo scambio sovrapposto. Il piano dice che lo scambio
  sovrapposto "quando arriva prende il numero dopo" (r. 396), ma la regola del giro resta fissata a `isa` = 2.
- `ISA.md` §9 non avverte che "ISA v2" nel piano e in `CONTROLLO.md` è un'altra cosa.

Il rischio: un thread della fase 3 o 4 legge "core sull'ISA v1, ISA v2 in parallelo" (D4) e confonde il banco diviso
con lo scambio sovrapposto. Inoltre la regola del giro dovrà usare `isa` = 3. I file sono di un altro thread, quindi
la correzione va al coordinatore insieme all'avviso già previsto. Basta una riga in §9: "nel piano "ISA v2" è lo
scambio sovrapposto; il prossimo cambio prende `isa` = 3".

## Punti aperti (non provati, quindi non contano come rilievi)

- §4 r. 142 e §9 r. 213: "ne servirebbero 8" e "invece di 8" sono detti in generale. Il file di origine
  (`RISULTATI-A4-A2.md` r. 102) dice "tutte le forme sintetizzate". Esistono metodi per memorie a più porte che usano
  le due porte vere dei BRAM (memorie a doppia porta piena) e potrebbero usarne meno di 8. Non l'ho misurato, quindi
  non è un errore provato. Aggiungere "nelle forme provate" renderebbe la frase esatta.
- La citazione di Manticore (arXiv 2301.09413, app. A.2) non l'ho potuta ricontrollare: la rete della sessione
  rifiuta arxiv.org (HTTP 403). Resta RIPORTATO.
- Quanto cambia il VCPL quando il compilatore rispetta la regola: non misurato, ed è già dichiarato in
  `BANCO-DIVISO.md`.
- Ho provato solo due chip. Che 256 registri per la rete bastino ad altri chip è STIMATO, ed è già dichiarato.

## Programmi del revisore

Stanno in `/tmp/rev-isa2b-est/` (fuori dal repo):
- `alloc_greedy.py`: allocazione avida. Gemmini 21 s, 64 core 92 s, sotto 1 GB di memoria.
- `alloc_bound.py`: limite più grezzo, usato solo come primo passo.
- `viola.py`: conta le violazioni della regola v2.

Comandi: `/home/claude/strumenti/venv/bin/python alloc_greedy.py /tmp/n4/gem/prog.pkl` e lo stesso con
`/tmp/n4/c64/prog.pkl`.

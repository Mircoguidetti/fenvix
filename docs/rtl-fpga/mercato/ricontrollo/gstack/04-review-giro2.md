# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 2, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`,
non modificata). Letti: `SKILL.md`, `checklist.md`, `sections/review-army.md`, l'inizio di `sections/edge-case-audit.md`
(modo inline e casi Codex) e tutti i file in `specialists/`.

Bersaglio: `git diff 6835746 8304d44 -- docs/rtl-fpga/mercato docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato`
(correzioni del giro 1): programmi, dati e uscite in `lab/rtl-fpga/mercato/ricontrollo/`, `RICONTROLLO.md`, le due
aggiunte a `MERCATO.md` e "Tempo reale" in `piano-b-uvm/STIMA.md`. Rapporto del giro 1: `gstack/02-review.md`.

Vincoli rispettati: cambiato solo questo file. Non lanciati telemetria, `gstack-skill-start`, `gstack-*-log`, Codex,
`git commit/push/fetch`; come al giro 1 non ho lanciato neanche gli altri programmi gstack (`gstack-gate-diff`,
`gstack-review-precision`): i loro passi li ho fatti a mano. Niente rete. Prove su copie in `/tmp/rev04/`.

## Scelte della skill (deciso da Claude, da rivedere)

- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: `CODEX_MODE: disabled` per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Specialisti eseguiti da me in sequenza (niente sotto-agenti).
- Gate edits: `none`: il diff non tocca test, CI o soglie di controllo (solo programmi di analisi, dati e documenti).
- Gravità come al giro 1: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione;
  MEDIO = numero o affermazione sbagliata o non provata nel documento, senza effetto sui gruppi; BASSO = tracciabilità.

PR type: mixed (Python, awk, CSV, Markdown).

## Specialisti eseguiti

| Specialista | Pertinente | Esito |
|---|---|---|
| testing | sì | nessun rilievo nuovo (le uscite salvate fanno da controllo; tutte rifatte uguali) |
| maintainability | sì | rilievo 5 (intestazione di `costo_terzo.py`) |
| security | sì (solo file locali, niente rete né comandi) | NO FINDINGS |
| performance | sì (280 righe) | NO FINDINGS |
| simplification | sì | NO FINDINGS |
| reliability + edge-case audit inline ("defensive-security and chaos engineer") | sì | rilievi 1, 2, 3 |
| cross-cutting (diff > 200 righe) | sì | rilievi 4 (stessa causa del giro 1 in un file nuovo), 6, 7, 8 |
| data-migration, api-contract, design, state-machines | no: niente migrazioni, API, interfaccia, macchine a stati | non applicabile |

## Correzioni del giro 1: verificate

Tutto lanciato da `lab/rtl-fpga/mercato` con `python3 -I` (Python 3.13.18) e `cmp` contro le uscite salvate:

| Programma | Uscita salvata | Esito |
|---|---|---|
| `terzo_modo.py` | `uscita_terzo_modo.txt` | uguale |
| `terzo_modo.py --senza-sponsor` | `uscita_terzo_modo_senza_sponsor.txt` | uguale |
| `estrapola.py` | `uscita_estrapola.txt` | uguale |
| `awk -F';' -f ricontrollo/estrapola.awk dati/gruppi-per-azienda.csv` | `uscita_estrapola_awk.txt` | uguale |
| `costo_terzo.py` | `uscita_costo_terzo.txt` | uguale |
| `intervalli.py` | `uscita_intervalli.txt` | uguale; la riga awk del commento dà `73.5 28.5` |
| `campione.py` | `uscita_campione.txt` | uguale; i 15 nomi D1 sono quelli di `campione-d1.csv` |
| `c1_emulatore.awk ... \| sort` | `uscita_c1_emulatore.txt` | uguale con `LC_ALL` C, en_US.UTF-8, it_IT.UTF-8 |

1. **Citazioni con `;` in `terzo_modo.py:81`: giusta.** In tutti e tre i file `citazione` è l'ultima colonna (10 su 10),
   quindi i pezzi in più finiscono solo nella chiave `None` e nessuna colonna degli strumenti si sposta (controllato:
   9 righe con pezzi in più, 1 negli annunci e 8 in GitHub, nessun valore `None`). Secondo modo indipendente, in awk
   (unisce i campi dal 10° in poi e cerca le stesse parole): **10**, stesse 10 righe. Il 13 → 10 è giusto.
2. **Soglia in `estrapola.py` e `.awk`: il numero 25 è giusto** (81/(16+24) = 2,025; 81/(16+25) = 1,976), e
   13,6% = 16/118. Il modo di scriverlo no: rilievo 1.
3. **`costo_terzo.py`**: i 7 numeri (46,84; 5,55; 2,203; 1,58; 2,43; 5,22; 11,46) sono in `calcoli/uscita_costo.txt`
   (2,203 in `calcoli/uscita_piccoli.txt` riga 8). Ingressi uguali a `MERCATO.md` §6 e a `calcoli/costo.py`
   (G = 9,27/0,45 = 20,6 come `lab/rtl-fpga/dati/parendi_tab3.csv`). Nota: usa le stesse formule di `costo.py`, quindi
   controlla l'aritmetica, non le formule (il secondo modo diverso resta `costo.awk`).
4. **`intervalli.py`**: le formule sono quelle di Clopper-Pearson nei casi k = n e k = 0 (0,025^(1/12) = 73,5%;
   1 − 0,025^(1/11) = 28,5%). Il conto è giusto; l'etichetta e l'uso del 28,5% no: rilievi 2 e 3.
5. **`c1_emulatore.awk`**: con `| sort` il comando scritto rifà il file salvato (36, 45, 1).
6. **Riassunti UVM in `ricontrollo/uvm-log/`**: i 5 file sono tutti quelli che `uvm/esegui.sh` scrive (righe 13-27);
   tolti percorso e secondi sono uguali a `uvm/log/` (29, 26, 3 errori; errore interno; `UVM_ERROR : 0`). UVM 2020.3.1
   = `uvmcore`, 1.2 = `uvm12` (`uvm/prepara.sh` righe 22-23): come scritto.
7. **`ALTRI` senza `biren`**: le uscite dei gruppi non cambiano (stessi file salvati); intestazione ora onesta.
8. **Microchip in `fonti-verificate.csv`**: aggiunta, 6 campi, giusta.

## Ogni numero di RICONTROLLO.md: da dove esce

Ricontati da me: gruppi A 7, B 12, C1 82, C2 17, D1 156, D2 6 e fuori 4/12/81/15/99/6 (`uscita_terzo_modo.txt`);
senza sponsor 6/11/83/18 (`uscita_terzo_modo_senza_sponsor.txt`); C1 58 della prova rotta (`gstack/02-review.md`);
36 / 45 e **7 / 29** (awk su `gruppi-per-azienda.csv`: 36 C1 fuori senza emulatore né FPGA, 7 con sim_comm 1);
FPGA fuori 34 + Efficient Computer = 35; 19 aziende A+B; 15 file GitHub; 12 su 12; 10 citazioni (4 rilette +
Microchip + 5 con VCS/Xcelium/Questa o AMD: Delos, OXMIQ, Niobium, Neurophos hanno sim_comm 1); campione D1 15 = 11 + 3
+ 1, **16 ricerche** (contate in `campione-d1.csv`); **70 D1 cercate su GitHub** (rifatto: 70, 44 fuori, da
`github-org*.csv`; nessun programma salvato, rilievo 7); 29,4 / 149; 25; 13,6%; 73,5%; 28,5%; Arm Palladium Z2
(citato con la frase in `gstack/01-plan-ceo-review.md` righe 55-56); conteggi dei revisori del giro 1 (0/0/1/6,
0/0/2/6, 0/0/1/4: uguali ai tre rapporti). Non verificabili da file: 07:49 UTC (messaggio del thread) e i tempi di
`STIMA.md`, che il documento stesso dà come dubbi (orologio della macchina).

## Rilievi

### 1. MEDIO (skill: INFORMATIONAL, 9/10): la soglia è scritta come una condizione sbagliata

`RICONTROLLO.md:74-75` (in grassetto), uscita di `estrapola.py:24-25` e `estrapola.awk:17`: "C1 / (A+B) scende sotto 2
**solo se** almeno 25 delle 99 D1 usano Verilator **e nessuna D1 è C1**". La seconda parte non è necessaria. Con x D1
che usano Verilator e y D1 che finiscono in C1, il rapporto (81 + y) / (16 + x) scende sotto 2 se e solo se 2x − y ≥ 50
(provato su tutte le coppie x + y ≤ 99 con un programma, e in awk). Esempio: x = 26, y = 2 → 83/42 = 1,976, sotto 2 con
2 D1 in C1. Ci sono 1.825 casi così. Il 25 è il **minimo** (caso y = 0, il più sfavorevole al Piano B), come dice bene
il commento in `estrapola.py:20`; la frase invece fa sembrare il caso più difficile di quanto è. Nessun gruppo cambia,
e la frase finale "C1 resta più grande di A+B" regge comunque (serve x ≥ 66 con y = 0).
Correzione: "scende sotto 2 solo se almeno 25 delle 99 D1 usano Verilator (25 basta solo se nessuna D1 è C1; in
generale serve 2x − y ≥ 50)", nel documento e nelle due stampe.

### 2. MEDIO (skill: INFORMATIONAL, 8/10): il "massimo 28,5%" conta come "no Verilator" 10 aziende senza dati

`RICONTROLLO.md:68` e `:75-76`, `intervalli.py:6`. Il limite 1 − 0,025^(1/11) tratta le 11 D1 cercate come 11 prove
"Verilator no". Ma `campione-d1.csv` dice che per 10 delle 11 l'esito è "nessun dato" (o "nessun annuncio di verifica
RTL trovato", "nessun dato sugli strumenti RTL"), e il documento stesso scrive "per le altre 10 nessun annuncio
leggibile". Solo Neuchips ha un dato sugli strumenti; con 0 su 1 il limite alto è 97,5%. Quindi "la quota di D1 con
Verilator è al massimo 28,5%" non è dimostrata: 28,5% è il limite delle D1 **per cui una ricerca web trova Verilator**.
Il numero è usato a riga 75-76 come appoggio di "lontano dai dati". La conclusione non cambia (resta l'altro appoggio,
13,6% fra le 118 con una fonte, e C1 > A+B richiede 66 D1 con Verilator).
Correzione: togliere il 28,5% come limite sulle D1, o scrivere a cosa vale ("ricerche che trovano Verilator") e che
il campione non dà un limite sulla quota vera.

### 3. BASSO (skill: INFORMATIONAL, 8/10): "95%, una coda" ma il conto usa una coda al 2,5%

`RICONTROLLO.md:51` e `:68`; `intervalli.py:2` dice giusto "una coda al 2,5%". 0,025^(1/n) è l'estremo
dell'intervallo al 95% **a due code** (o un limite a una coda al 97,5%). A una coda al 95% i numeri sarebbero 77,9%
e 23,8%. I numeri scritti sono più prudenti, quindi nessuna conclusione cambia; l'etichetta è sbagliata.
Correzione: "(intervallo al 95%, Clopper-Pearson)" o "(97,5%, una coda)".

### 4. BASSO (skill: INFORMATIONAL, 9/10): `campione-d1.csv` ripete il problema del `;` del giro 1

Intestazione di 4 colonne (`azienda;ricerche_web_19_12;pagine_provate;esito`), ma 7 righe su 15 hanno 5 o 6 campi
perché le ricerche (e alcune pagine) sono separate da `;` senza virgolette: per Phison, letto con `csv`, `esito`
diventa "nessuna pagina di Phison nei risultati" e "nessun dato" finisce fuori dalle colonne. Oggi nessun programma
legge il file (`grep`), quindi nessun numero cambia. Stesso difetto, già presente prima del diff: la riga di Efficient
Computer in `fonti-verificate.csv` ha 7 campi su 6.
Correzione: virgolette attorno ai campi con `;`, o un altro separatore dentro il campo (es. `|`).

### 5. BASSO (skill: INFORMATIONAL, 9/10): `costo_terzo.py` dice "9 numeri", ne stampa 7

`costo_terzo.py:2`: "terzo modo ... per 9 numeri". Il programma stampa 7 righe; `RICONTROLLO.md:29` e
`gstack/revisore-esterno.md` dicono 7 ("9 → 7 numeri"). Correzione: "7 numeri".

### 6. BASSO (skill: INFORMATIONAL, 8/10): `MERCATO.md` §10-bis rimette "conti rifatti in tre modi"

`MERCATO.md:414`: "conti rifatti in tre modi, fonti di A, B e di un campione di C1 e D1 rilette". Il giro 1
(plan-ceo-review, rilievo 4) ha fatto correggere proprio questa frase in `RICONTROLLO.md`: in tre modi ci sono i gruppi
e 7 numeri del costo; velocità e conti piccoli sono in due. Le D1 poi non hanno fonti da rileggere: sono state cercate.
Correzione: "gruppi rifatti in tre modi, gli altri conti in due; fonti di A, B e di un campione di C1 rilette, un
campione di D1 cercato di nuovo".

### 7. BASSO (skill: INFORMATIONAL, 7/10): il "70" non ha ancora un programma, ma §7 dice "tutti corretti"

`RICONTROLLO.md:64` ("70 ... MISURATO, `dati/github-org*.csv`") e `:110` ("Rilievi del giro 1, tutti corretti"). Il
rilievo 7 del giro 1 chiedeva anche "un programma per il 70": non c'è (`grep` nei `.py`/`.awk` di `ricontrollo/` e
`calcoli/`). Il numero è giusto (rifatto da me: 70 D1 in `github-org.csv` + `github-org-2.csv`, 44 fuori dalla Cina,
le stesse 70 in `github-codice*.csv`), ma la regola di `CLAUDE.md` chiede un programma salvato.
Correzione: salvare il conto (poche righe) o scrivere che questa parte del rilievo è rimasta aperta.

### 8. BASSO (skill: INFORMATIONAL, 7/10): GreenWave non "poteva cambiare un gruppo"

`RICONTROLLO.md:54-57`: le 4 pagine rilette sarebbero quelle "che potevano cambiare un gruppo o la riga di A", e
"gli altri 5 non cambiano gruppo (hanno anche VCS, Xcelium o Questa ...)". Ma GreenWave Radios ha sim_comm 1 dalla
stessa riga (citazione "NC Verilog, VCS"; `gruppi-per-azienda.csv`: C1 con sim_comm 1): resta C1 anche senza UVM,
come gli altri 5. Rileggerla non fa male; la divisione 4 / 5 è descritta male (sono 3 + 6). La frase esisteva già
prima del diff, ma sta nel paragrafo riscritto.

## Note senza rilievo

- `estrapola.py`/`.awk`: se il rapporto non scendesse mai sotto 2, non stampano niente (oggi non succede).
- `costo_terzo.py` rifà l'aritmetica con le formule di `costo.py`: un errore nelle formule passerebbe anche qui; il
  documento non dice che è indipendente.
- `STIMA.md` "Tempo reale" 07:49-08:10 è segnato MISURATO ma con la riserva sull'orologio; l'ora del commit `8304d44`
  (08:10:43) torna. Non verificabile oltre.

## Esito

```
Pre-Landing Review: 8 issues (skill: 0 critical, 8 informational)
Gate edits: none: nessun test, CI o soglia di controllo nel diff
Codex: disabled (vincolo del chiamante) — copertura esterna mancante
```

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 2 / B 6**.
Le correzioni del giro 1 sono giuste e tutte le uscite si rifanno uguali. I due medi toccano il modo in cui è scritta
la parte nuova del §4 (soglia e limite del 28,5%), non i gruppi né la conclusione: C1 resta più grande di A+B a meno
che almeno 66 delle 99 D1 usino Verilator.

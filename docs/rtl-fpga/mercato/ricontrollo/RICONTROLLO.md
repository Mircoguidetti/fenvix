# Ricontrollo da capo dello studio di mercato (19/12/2026)

Richiesta: domanda 2 del coordinatore, "Si entrambi" di Mirco alle 07:49 UTC del 19/12/2026. Motivo: `MERCATO.md` è
finito in circa 2,5 ore contro 23-31 ore stimate (`STIMA-LAVORO.md`), e la regola del progetto dice che allora il
lavoro va rivisto da capo. Programmi e uscite in `lab/rtl-fpga/mercato/ricontrollo/`; stima di questo lavoro in
`docs/rtl-fpga/piano-b-uvm/STIMA.md`. Etichette come in `MERCATO.md`.

## In breve

**La conclusione regge: no, il ricontrollo non la ribalta.** Tutti i conti escono uguali in tre modi, le fonti che
fanno i gruppi A, B e C1 dicono quello che dice il repo, e la prova UVM rifatta da zero dà gli stessi errori. Ho trovato
due piccole imprecisioni che non cambiano nessun gruppo (sotto, punto 6) e un numero nuovo che rafforza il Piano B:
**fuori dalla Cina, le aziende C1 senza un emulatore nominato sono 36, contro 4 del gruppo A** (MISURATO).

## 1. Conti rifatti (MISURATO)

- Gli 11 comandi di `MERCATO.md` §9 (tranne la ricerca GitHub, circa 45 minuti di rete) rifatti il 19/12 con uscita in
  una cartella a parte: **tutte le uscite uguali byte per byte** ai file del repo (`diff -q`).
- **Terzo modo, scritto da zero** (`ricontrollo/terzo_modo.py`): parte dai file grezzi delle fonti (lavoro del 17/12,
  annunci nuovi, altre fonti, GitHub) e non da `dati/prove.csv`, che è l'ingresso comune di `gruppi.py` e `gruppi.awk`.
  Un errore in `prove.py` sarebbe passato in tutti e due i modi vecchi; qui no. Risultato: **A 7, B 12, C1 82, C2 17,
  D1 156, D2 6** (fuori dalla Cina 4, 12, 81, 15, 99, 6), stessi nomi in A e B; senza la pagina degli sponsor A 6, B 11,
  C1 83, C2 18, come `MERCATO.md` §3 (`uscita_terzo_modo.txt`, `uscita_terzo_modo_senza_sponsor.txt`).
- Conto del costo (§6) rifatto a mano su 5 numeri: 46,84 $/h (S 3, w 0,25), pareggio S 5,55 in regressione, S 2,203 al
  prezzo medio, pareggio S_c 1,58 e 2,43, S_c 5,22 e 11,46 (G 20,6, GEM media): tutti uguali a `uscita_costo.txt`.

## 2. Prova UVM rifatta da zero (MISURATO)

Verilator 5.054 compilato di nuovo da `lab/rtl-fpga/installa.sh` (è l'ultima versione: `git ls-remote`, 19/12),
`uvm/prepara.sh` in una cartella nuova, `uvm/esegui.sh` con i riassunti in una cartella a parte: banco UART di
OpenTitan con UVM 2020.3.1 **29 errori**, con UVM 1.2 **26**, senza la definizione `VERILATOR` **3**; diagnosi con i file
corretti a mano: lo stesso errore interno di Verilator; esempio Antmicro `UVM_ERROR : 0`. Tolti i percorsi e i secondi,
i riassunti sono uguali a `uvm/log/` (stesse righe, stesso numero). Tempo di `esegui.sh`: 92 s.

## 3. Fonti lette di nuovo il 19/12 (`ricontrollo/fonti-verificate.csv`)

- **Tutte le prove "Verilator sì" dei gruppi A e B** (19 aziende): i 16 file su GitHub esistono e nominano Verilator
  (scaricati da raw.githubusercontent.com); la pagina degli sponsor elenca Fractile, Intel, Marvell, Tenstorrent e
  Western Digital fra gli sponsor passati; l'annuncio di Morse Micro dice "Verilator CASIM". Restano valide le riserve di
  `MERCATO.md` §2 (7 su 16 fuori dalla Cina sono di un altro gruppo dell'azienda o solo sponsor).
- **12 aziende C1 a caso** (seme fisso, `ricontrollo/campione.py`): 12 su 12 nominano UVM (e SiPearl e Rebellions anche
  VCS) nella pagina citata.
- **I 13 "1" senza la parola nella citazione** (trovati da `terzo_modo.py`): ho letto le 4 pagine che potevano
  cambiare un gruppo o la riga di A (Velaura, Celero, Morse Micro, GreenWave): tutte nominano UVM; la citazione nel repo
  era solo un pezzo della pagina. Gli altri 9 non cambiano gruppo (hanno anche VCS, Xcelium o Questa, o sono di GitHub
  con il file indicato).
- **PlanV (DVCon Europe 2025)**: tab. II, 3 banchi UVM su Verilator, 1 passa, 1 si ferma nella compilazione, 1 nella
  corsa: come scritto.

## 4. Il gruppo D (la parte che il lavoro veloce non ha fatto)

Il lavoro è stato veloce soprattutto perché il punto 2 si è fermato a 56 annunci e 594 ricerche su GitHub: 156 aziende
sono rimaste senza fonte (D1). Di queste, 70 erano state cercate su GitHub senza risultati (MISURATO,
`dati/github-org*.csv`). **Campione di 15 aziende D1 fuori dalla Cina** (seme fisso, `campione.py`), cercate di nuovo
con 16 ricerche web: 1 trovata (Neuchips: "Familiarity with SystemVerilog and UVM", 6/11/2026: sarebbe C1), 0 con
Verilator; Cadence è un venditore, non un cliente; per le altre 13 nessun annuncio leggibile (pagine che non si aprono
da questa macchina o nessun annuncio di verifica). Il campione non basta a dire quante D1 usano Verilator: dice solo che
non è facile trovarle.

**Quanto può cambiare la conclusione (STIMATO, `ricontrollo/estrapola.py`, rifatto in `estrapola.awk`: stessi
numeri):** se le 99 D1 fuori dalla Cina avessero gli stessi tassi delle 118 con una fonte, A+B passerebbe da 16 a 29,4
e C1 da 81 a 149; A da 4 a 7,4 e C1 senza emulatore da 36 a 66,2. Il rapporto C1 / (A+B) resta 5,06 e C1 senza
emulatore / A resta 9,00 per costruzione: **il gruppo raggiungibile solo con il Piano B resta 5-9 volte quello dei test
Verilator.** Limite: chi ha una fonte pubblica è di solito più grande; i tassi in D1 possono essere diversi.

## 5. Cosa vuol dire per il Piano B

- La prova UVM e le fonti (PlanV, Antmicro) dicono ancora che i banchi UVM scritti per VCS non girano su Verilator così
  come sono: il Piano B serve.
- Il numero nuovo: delle 81 C1 fuori dalla Cina, **36 non nominano né un emulatore né prototipi FPGA** e 45 sì
  (MISURATO, `ricontrollo/c1_emulatore.awk` e `terzo_modo.py`: stessi numeri). Le 36 sono il primo bersaglio del Piano B:
  usano UVM su un simulatore a pagamento e non hanno, nelle fonti, uno strumento più veloce.
- Il rischio che resta è quello già scritto in `MERCATO.md` §6: il conto è a favore del cliente C solo se il suo chip
  scala con i thread di Verilator come lr10 e il suo simulatore sta vicino alla media di GEM. Si chiude solo con una
  misura nel simulatore a pagamento (serve il sì di Mirco).

## 6. Imprecisioni trovate (nessuna cambia un gruppo)

| # | Cosa | Effetto | Dove si corregge |
|---|---|---|---|
| R1 | Efficient Computer: la pagina citata dice anche "familiarity with FPGA prototyping flows", ma nel file del 17/12 la riga non nomina FPGA, quindi `prove.py` scrive fpga 0 | prototipi FPGA fuori dalla Cina almeno 35, non 34; gruppo C1 uguale (ha già un emulatore) | file del 17/12 (`aziende-ai-revisione/`), non di questo lavoro: scritto qui e in `MERCATO.md` §2 |
| R2 | 13 citazioni sono pezzi della pagina che non contengono la parola dello strumento segnato 1 | nessuno: le 4 che contano sono confermate | scritto in `fonti-verificate.csv` |

## 7. Tempo

Inizio 07:49 UTC (sì di Mirco), fine del ricontrollo prima della revisione: vedi `piano-b-uvm/STIMA.md`, "Tempo reale".

# Ricontrollo da capo dello studio di mercato (19/12/2026)

Richiesta: domanda 2 del coordinatore, "Si entrambi" di Mirco alle 07:49 UTC del 19/12/2026. Motivo: `MERCATO.md` è
finito in circa 2,5 ore contro 23-31 ore stimate (`STIMA-LAVORO.md`), e la regola del progetto dice che allora il
lavoro va rivisto da capo. Programmi e uscite in `lab/rtl-fpga/mercato/ricontrollo/`; stima di questo lavoro in
`docs/rtl-fpga/piano-b-uvm/STIMA.md`. Etichette come in `MERCATO.md`.

**Cosa vendiamo e a chi (riga di riferimento, in breve; quella intera, con il calendario, è in `MERCATO.md`):** ore di
simulazione RTL su FPGA di AWS (f2.48xlarge), nell'account del cliente e dentro la sua CI, più veloci del simulatore che
usa oggi, ad aziende che progettano chip. Oggi gira i test scritti per Verilator; dopo la fase 5 anche UVM e cocotb; si
vende solo a prodotto finito (fase 6). Ogni numero fuori da questa riga non entra.

## In breve

**La conclusione regge: il ricontrollo non la ribalta.** Con i soli test Verilator il mercato che si vede resta
piccolo (18 aziende nominano Verilator, alcune con prova debole; se tutte comprassero al prezzo medio, dopo il 3% ad AWS, 0,80-2,4 M$
l'anno (0,76-2,28 senza Loongson, che è nella Entity List: `MERCATO.md` §7), che non è né un minimo né un massimo; un massimo del numero di aziende non lo abbiamo: il punto 4 misura il
rapporto C1/(A+B), non la grandezza assoluta), e per banchi UVM come quello di OpenTitan serve il Piano B. I gruppi escono uguali in tre modi,
le prove "Verilator sì" di A e B e un campione di C1 dicono quello che dice il repo (le prove di emulatore e FPGA che
separano A da B le ho rilette nella seconda passata, §3-bis), e la prova UVM rifatta da zero dà gli stessi errori. Ho
trovato cinque imprecisioni (punto 6): tre non cambiano nessun gruppo; R4 sposta Western Digital da A a B (A 6, B 12,
A+B sempre 18); R3 sposta FuriosaAI da B a C1 (la sua sola prova di
Verilator erano esempi, che per la regola dello studio non contano), quindi **le aziende con Verilator sono 18, non 19,
e C1 sale a 83**. Va nella stessa direzione della conclusione. Il ricontrollo **non** dimostra che tutti i banchi
UVM del gruppo C1 abbiano bisogno del Piano B: è misurato su un banco nostro e su 3 di PlanV (punto 5).

## 1. Conti rifatti (MISURATO)

- `MERCATO.md` §9 ha 15 comandi. Rifatti gli 11 di conto (tolte le 2 ricerche GitHub: stimati circa 45 minuti di rete per le 420 del primo comando, misurati poi 48, e 68 per tutte e 594, §3-ter; la
  prova UVM, rifatta a parte al punto 2; la prova slang, non rifatta perché pyslang non è installato su questa
  macchina) il 19/12 con uscita in
  una cartella a parte: **tutte le uscite uguali byte per byte** ai file del repo (`diff -q`). Gruppi, velocità, costo e
  conti piccoli hanno così i loro due modi già scritti (Python e awk).
- **Terzo modo per i gruppi** (`ricontrollo/terzo_modo.py`): parte dai file grezzi delle fonti (lavoro del 17/12,
  annunci nuovi, altre fonti, GitHub) e non da `dati/prove.csv`, che è l'ingresso comune di `gruppi.py` e `gruppi.awk`.
  Un errore in `prove.py` sarebbe passato in tutti e due i modi vecchi; qui no (prova della revisione gstack: rotta la
  regola UVM in una copia di `prove.py`, prima di R3 `gruppi.py` scendeva a C1 58 fuori dalla Cina e `terzo_modo.py`
  restava a 81; rifatta dopo R3 il 19/12, MISURATO: 59 e 82). Non è indipendente
  nell'abbinamento dei nomi: la tabella dei nomi scritti in un altro modo è la stessa scelta di `prove.py`. Risultato:
  prima della correzione R3 (punto 6) **A 7, B 12, C1 82, C2 17, D1 156, D2 6** (fuori dalla Cina 4, 12, 81, 15, 99, 6),
  stesso gruppo per tutte le 280 aziende; senza la pagina degli sponsor A 6, B 11, C1 83, C2 18. Dopo R3, con i dati
  corretti: **A 7, B 11, C1 83** (fuori dalla Cina 4, 11, 82), di nuovo uguali in tutti e tre i modi e come
  `MERCATO.md` §3. Dopo R4 (seconda passata, §3-bis): **A 6, B 12, C1 83** (fuori dalla Cina 3, 12, 82), uguali in tutti
  e tre i modi (`uscita_terzo_modo.txt`, `uscita_terzo_modo_senza_sponsor.txt`).
- **Terzo modo per 7 numeri del costo** (`ricontrollo/costo_terzo.py`, scritto da zero dagli ingressi di §6): 46,84 $/h
  (S 3, w 0,25), pareggio S 5,55 in regressione, S 2,203 al prezzo medio (in `calcoli/uscita_piccoli.txt`), pareggio
  S_c 1,58 e 2,43, S_c 5,22 e 11,46 (G 20,6, GEM media): tutti uguali ai file del repo (`uscita_costo_terzo.txt`).

## 2. Prova UVM rifatta da zero (MISURATO)

Verilator 5.054 compilato di nuovo da `lab/rtl-fpga/installa.sh` (è l'ultima versione: `git ls-remote`, 19/12),
`uvm/prepara.sh` in una cartella nuova, `uvm/esegui.sh` con i riassunti in `ricontrollo/uvm-log/`: banco UART di
OpenTitan con UVM 2020.3.1 **29 errori**, con UVM 1.2 **26**, senza la definizione `VERILATOR` **3**; diagnosi con i file
corretti a mano: lo stesso errore interno di Verilator; esempio Antmicro `UVM_ERROR : 0`. Tolti i percorsi e i secondi,
i riassunti sono uguali a `uvm/log/` (stesse righe, stesso numero). L'hanno rifatta anche i revisori esterni dei giri 1-3 e 8 (§8; nel giro 1 le revisioni gstack hanno solo confrontato i log, la `01` e i riassunti, la `02`):
stessi numeri.

## 3. Fonti lette di nuovo il 19/12 (`ricontrollo/fonti-verificate.csv`)

- **Tutte le prove "Verilator sì" dei gruppi A e B** (19 aziende prima di R3): i 15 file su GitHub con Verilator esistono e lo
  nominano (scaricati da raw.githubusercontent.com; il sedicesimo "sì" di GitHub, Morse Micro, è solo cocotb); la pagina
  degli sponsor elenca Fractile, Intel, Marvell, Tenstorrent e Western Digital fra gli sponsor passati; l'annuncio di
  Morse Micro dice "Verilator CASIM". Non rilette 2 prove del 17/12 (Fractile e Tenstorrent, annunci): le due aziende
  hanno comunque un'altra prova confermata. **Che il file esista non basta sempre** (revisore esterno, giro 5): per
  FuriosaAI il file è il README di una libreria cocotb (`cocotbext-fcov`) con esempi che girano su Verilator (e VCS e
  Questa), in parte copiati da cocotb. La regola di `MERCATO.md` §2 dice che gli esempi non contano, ed è stata
  applicata così ad altre aziende (`dati/github-controllo.md`). Cercata il 19/12 un'altra prova: gli annunci di
  FuriosaAI (furiosa.ai, "Senior Design Verification Engineer",
  https://furiosa.ai/career/hardware-senior-design-verification-engineer-4005781201, e "Design Verification Engineer",
  https://furiosa.ai/career/hardware-design-verification-engineer-4005782201; tutti e due in `fonti-verificate.csv`) nominano UVM, cocotb ed
  emulazione, non Verilator. Correzione R3 (punto 6). Restano valide le riserve di `MERCATO.md` §2 (7 su 15 fuori dalla
  Cina sono di un altro gruppo dell'azienda o solo sponsor). Per Enfabrica il file citato ha il test Verilator commentato, ma il secondo file della stessa riga installa
  "verilator-4.202": il sì regge.
- **12 aziende C1 a caso** (seme fisso, `ricontrollo/campione.py`; il campione è estratto dalle 81 C1 fuori dalla Cina
  di prima di R3, per questo `uscita_campione.txt` stampa "C1 fuori: 81": il programma toglie FuriosaAI per rifare lo
  stesso campione, e FuriosaAI non c'era): 12 su 12 nominano UVM (SiPearl e Rebellions anche
  VCS) nella pagina citata. Con 12 su 12, la quota vera di C1 con la prova giusta è almeno 73,5% (limite basso di un
  intervallo al 95% a due code, `ricontrollo/intervalli.py`).
- **I 10 "1" senza la parola nella citazione** (trovati da `terzo_modo.py`; la prima versione ne contava 13, perché 3
  citazioni con un `;` senza virgolette venivano tagliate: corretto). Ho letto 4 pagine (Velaura,
  Celero, Morse Micro e GreenWave): tutte e 4 nominano UVM. Solo per Celero la pagina poteva cambiare il gruppo (non ha
  altri strumenti di C1); Morse Micro è in A; GreenWave ha anche VCS; Velaura ha anche un "si" UVM nel file del 17/12,
  la cui citazione però non nomina UVM e la cui pagina questa macchina non apre (lever.co, HTTP 403); la citazione nel repo era solo un pezzo della pagina. La
  revisione ha letto Microchip: "Experience with FPGA-based acceleration platforms". Gli altri 5 non cambiano gruppo
  (hanno anche VCS, Xcelium o Questa, o, per AMD, il file con Verilator controllato sopra).
- **PlanV (DVCon Europe 2025)**: tab. II, 3 banchi UVM (fatti girare prima in QuestaSim) su Verilator: 1 passa, 1 si
  ferma nella compilazione, 1 nella corsa: come scritto in `MERCATO.md`.

## 3-bis. Seconda passata (19/12 pomeriggio, chiesta da Mirco: "ripassa da capo le parti fatte troppo in fretta")

Le parti rifatte sono quelle che la prima passata aveva lasciato a metà (elenco e motivo in `piano-b-uvm/TEMPO.md`).
Pagine lette il 19/12 con WebFetch; tutte in `fonti-verificate.csv` (righe "seconda passata").
- **Prove di emulatore e FPGA del gruppo B (11 aziende), mai rilette prima:** 11 su 11 confermate. Tenstorrent, Enfabrica,
  Google, Microsoft, AMD, Intel, Axelera e SiFive nominano l'emulazione nella pagina citata; Tachyum e NVIDIA i prototipi
  FPGA (Tom's Hardware, comunicato Cadence Protium X1). Due riserve: Marvell solo nel titolo ("Principal Emulation
  Engineer", annuncio chiuso, testo tagliato); l'annuncio di Intel è del gruppo dei PC, non di Habana (l'azienda resta in
  B: il gruppo conta l'azienda).
- **R4, Western Digital da A a B.** Nessuno aveva cercato un emulatore per le aziende del gruppo A.
  Cercato per le 4 fuori dalla Cina (una ricerca o più ciascuna): un annuncio di Western Digital, "Emulation Engineer" (Longmont,
  scaduto, senza data, https://jobs.smartrecruiters.com/WesternDigital/744000020283287), chiede "Expertise with Cadence,
  Siemens and/or Synopsys emulators". Con la regola degli annunci (`MERCATO.md` §2) passa in B. Rifatti tutti i conti
  (§9 di `MERCATO.md` e i programmi di questa cartella; Python, awk e terzo modo uguali): **A 6 (3 fuori dalla Cina),
  B 12, C1 83**, emulatore nominato da 69 aziende fuori dalla Cina. A+B resta 18: incasso, rapporto C1/(A+B) 5,47 e
  soglie 27 e 68 non cambiano. Fractile (1 ricerca, 2 annunci), Morse Micro (1 ricerca, 2 pagine) e Morphing
  Machines (1 ricerca, un articolo di Inc42): nessun emulatore né FPGA trovato, restano in A.
- **R5, una prova del 17/12 sbagliata, senza effetto.** L'annuncio di Tenstorrent usato il 17/12 per "Verilator sì"
  (utoronto, "Sr Staff Engineer Emulation Validation Lead") non nomina Verilator. Tenstorrent resta con Verilator per le
  altre due prove confermate (GitHub `tt-oca-harness`, sponsor). L'annuncio di Fractile del 17/12, non riletto prima, nomina
  "Cocotb ..., Verilator, Icarus Verilog" e UVM: confermato.
- **C1 senza emulatore né FPGA: 8 su 36 rilette** (campione con seme 19122026: Qualcomm, Niobium, Rambus, ST,
  proteanTecs, Infineon, Realtek, Arm). 8 su 8 non nominano emulatori nella pagina citata: lo "0" è letto giusto.
  Arm nomina "hardware prototyping systems" senza dire FPGA; Realtek nomina le FPGA come chip da verificare, non come
  prototipo. Resta vero che "non nominato" non è "non usato" (Arm ha un emulatore pubblico, §5).
- **Gruppo D, campione di 15:** cercate anche le 3 lasciate "per tempo" (Mastiska, HyperX Logic, GrAI Matter Labs) e
  ricercate le 10 senza dati (15 ricerche in più su 13 aziende, 9 "extended"; testo delle ricerche e pagine in
  `campione-d1.csv`, colonne `seconda_passata_*`). Trovato solo un annuncio di Flex Logix del 2022 (UVM, Questa, Veloce:
  sarebbe C1, ma è di 4 anni fa). Bilancio: 14 aziende cercate, dati per 2 (Neuchips, Flex Logix), tutte e 2 senza
  Verilator. Le ricerche per il gruppo A sono in `ricerche-seconda-passata.md`.
  Neuchips (annuncio del 6/11/2026 con UVM) e Flex Logix (annuncio del 2022) **non** sono stati spostati da D1 a C1:
  il campione serve a stimare quante D1 usano Verilator, e spostare le aziende trovate cambierebbe la base del conto del
  §4 (deciso da Claude, da rivedere). Spostarle va nel verso della conclusione: con Neuchips C1 fuori dalla Cina sale a
  83 e D1 scende a 98; la soglia "sotto 2" resta 27, quella "sotto A+B" passa da 68 a 69 (83 + y < 15 + x vuol dire x − y > 68; 2(15 + x) > 83 + y vuol dire 2x − y > 53); spostando anche Flex Logix, C1 84, D1 97 e
  soglie 28 e 70. Il limite resta quello scritto sotto: il campione non dà un tetto.
- **Comandi di §9 non rifatti la prima volta:** prova slang rifatta con un venv nuovo (pyslang 9.1.0): uscita uguale
  byte per byte a `guscio-slang/uscita.txt`. Le due ricerche GitHub: vedi sotto (§3-ter).

## 3-ter. Ricerche GitHub rifatte (seconda passata)

Rifatte il 19/12 dalle 14:42 alle 15:50 UTC (MISURATO): `calcoli/github_codice.py` su `dati/github-org.csv` e
`dati/github-org-2.csv`, 594 ricerche (420 + 174), nessuna fallita. Le uscite nuove sono salvate a parte, in
`ricontrollo/github-codice-19-12.csv` e `ricontrollo/github-codice-2-19-12.csv`; i file del 18/12 (`dati/github-codice*.csv`)
non sono stati sovrascritti, perché i totali nuovi non servono a nessun conto. Confronto in due modi scritti a parte: `ricontrollo/confronta_github.py` (uscite `uscita_confronta_github.txt` e
`uscita_confronta_github_2.txt`) e `ricontrollo/confronta_github.awk` (uscite `uscita_confronta_github_awk.txt` e
`uscita_confronta_github_2_awk.txt`). Tutti e due contano righe lette, chiavi doppie (0), chiavi da una parte sola (0),
ricerche fallite in ciascun file e in uno solo (0), passaggi da 0 a più di 0 e al contrario (0) e, per le ricerche con
risultati in tutti e due, totali cambiati, repo dei primi 10 cambiati e file cambiati nello stesso repo, con le stesse
definizioni: su 400 coppie di file finti a caso (`ricontrollo/prova_confronta_github.py`, uscita
`uscita_prova_confronta_github.txt`) danno gli stessi numeri. Il formato dei file è scritto
in testa all'awk e controllato da tutti e due i programmi, che si fermano se un file non lo rispetta (la prova mette
anche righe fuori formato: in quei casi si fermano tutti e due); i 4 CSV veri lo rispettano.
**Nessuna ricerca è passata da 0 a più di 0 o al contrario, e per ogni ricerca con risultati i repo dei primi 10 file
sono gli stessi.** Cambiano i totali di 7 ricerche su organizzazioni grandi (5 + 2; per esempio Tenstorrent, "verilator"
da 2.068 a 2.156 file) e, in 2 ricerche, un file fra i primi 10, sempre in un repo che c'era già (Tenstorrent "verilator",
google "cocotb" con in più `google/hw-verifier-lint:README.md`, il linter già scartato a mano). Nessun giudizio a mano
cambia: il controllo dei file (`dati/github-controllo.md`), i 16 "sì" e i 70 D1 cercati senza un "sì" valgono ancora.

## 4. Il gruppo D (la parte che il lavoro veloce non ha fatto)

Il lavoro è stato veloce soprattutto perché il punto 2 si è fermato a 56 annunci e 594 ricerche su GitHub: 156 aziende
sono rimaste senza fonte (D1). Di queste, 70 erano state cercate su GitHub senza un "sì" valido: 63 senza risultati e 7
con risultati scartati a mano in `dati/github-controllo.md` (MISURATO, `ricontrollo/conta_d1_github.py`, rifatto in
`conta_d1_github.awk`). **Campione di 15 aziende D1 fuori dalla Cina** (seme fisso, `campione.py`; ricerche e pagine
in `ricontrollo/campione-d1.csv`): nella prima passata 11 cercate con 16 ricerche web, 3 non cercate per tempo (cercate nella seconda passata, §3-bis), Cadence esclusa (vende i
simulatori). Trovata 1 (Neuchips: "Familiarity with SystemVerilog and UVM", 6/11/2026: sarebbe C1), 0 con Verilator;
per le altre 10 nessun annuncio leggibile. "Nessun dato" non è "Verilator no": **il campione non dà nessun limite** a
quante D1 usano Verilator (1 sola azienda con dati; 2 dopo la seconda passata, §3-bis, nessuna con Verilator), e dice solo che le D1 sono difficili da trovare.

**Quanto può cambiare la conclusione (`ricontrollo/estrapola.py`, rifatto in `estrapola.awk`: stessi numeri).**
- STIMATO: se le 99 D1 fuori dalla Cina avessero gli stessi tassi delle 118 con una fonte, A+B passerebbe da 15 a 27,6
  e C1 da 82 a 150,8. I rapporti restano uguali per costruzione.
- Il conto che serve è la soglia (MISURATO sui dati di oggi; x = D1 con Verilator, y = D1 in C1): C1 / (A+B) scende
  sotto 2 se 2x − y > 52, quindi **servono almeno 27 delle 99 D1 con Verilator**; C1 scende sotto A+B se x − y > 67,
  quindi **servono almeno 68**. Fra le 118 aziende con una fonte il tasso di Verilator è 12,7% (sarebbero 12,6 delle 99).
  I tassi in D1 possono essere diversi (STIMATO: chi ha una fonte pubblica è di solito più grande; nessun dato sulla
  grandezza nel repo), e il campione non li misura:
  27 è possibile ma lontano (27,3%, più del doppio del 12,7%); 68 lo è molto di più.

## 5. Cosa vuol dire per il Piano B

- **Quello che i dati reggono:** i banchi UVM scritti per un simulatore a pagamento spesso non girano su Verilator così
  come sono: 1 su 1 nostro (OpenTitan, MISURATO), 2 su 3 di PlanV (RIPORTATO). Per banchi come questi serve il Piano B.
  Antmicro (RIPORTATO) dice che UVM 2017 si elabora senza patch sugli esempi: alcuni banchi possono girare su Verilator.
- **Quello che i dati non reggono:** quante delle 82 C1 fuori dalla Cina hanno banchi che non girano su Verilator. Non
  è misurato. Il gruppo raggiungibile "solo con il Piano B" è quindi al massimo C1, non tutto C1.
- **Numero nuovo, con il suo limite:** delle 82 C1 fuori dalla Cina, 36 non nominano né un emulatore né prototipi FPGA
  e 46 sì (FuriosaAI ha un emulatore) (MISURATO, `ricontrollo/c1_emulatore.awk` e `terzo_modo.py`: stessi numeri; senza un emulatore nominato, FPGA
  ammessa, sono 37: Olix nomina solo FPGA). Quante non **nominano** queste cose è un numero esatto; quante non **usano**
  né un emulatore né prototipi FPGA è al massimo 36 (al massimo 37 senza emulatore): per 34 delle 36 la fonte è un solo
  annuncio di lavoro (Quadric ne ha 2, EdgeCortix un annuncio e un comunicato Cadence; `ricontrollo/c1_dettagli.py`,
  rifatto in `c1_dettagli.awk`), e nella prima passata nessuno "0" sull'emulatore è stato riletto (nella seconda, §3-bis, 8 su 36: tutti giusti); fra le 36 ci sono grandi aziende
  con un emulatore pubblico (Arm usa Palladium Z2, comunicato Cadence del 5/4/2021, RIPORTATO dalla revisione gstack).
  Delle 36, 7 nominano anche VCS, Xcelium o Questa; per le altre 29 il simulatore a pagamento è STIMATO da "UVM"
  (`c1_dettagli.py`).
- Il rischio che resta è quello già scritto in `MERCATO.md` §6: il conto è a favore del cliente C solo se il suo chip
  scala con i thread di Verilator come lr10 e il suo simulatore sta vicino alla media di GEM. Si chiude solo con una
  misura nel simulatore a pagamento (serve il sì di Mirco).

## 6. Imprecisioni trovate

| # | Cosa | Effetto | Dove si corregge |
|---|---|---|---|
| R1 | Efficient Computer: la pagina citata dice anche "familiarity with FPGA prototyping flows", ma nel file del 17/12 la riga non nomina FPGA, quindi `prove.py` scrive fpga 0 | prototipi FPGA fuori dalla Cina almeno 35, non 34; gruppo C1 uguale (ha già un emulatore) | il file del 17/12 (`aziende-ai-revisione/`) non è di questo lavoro: scritto qui e in `MERCATO.md` §2 |
| R2 | 10 citazioni sono pezzi della pagina che non contengono la parola dello strumento segnato 1 | nessuno: le 5 rilette sono confermate | scritto in `fonti-verificate.csv` |
| R3 | FuriosaAI: il "sì" a Verilator, VCS e Questa veniva solo dagli esempi della libreria `cocotbext-fcov`, che per la regola di §2 non contano; gli annunci non nominano Verilator | FuriosaAI da B a C1: aziende con Verilator 18 (fuori dalla Cina 15), B 11, C1 83 (fuori 82), VCS & co. nominati 24 fuori dalla Cina; incasso dei test Verilator 0,80-2,4 M$ invece di 0,85-2,5; soglie del punto 4 27 e 68 | `dati/github-esito.csv` (resta cocotb), `dati/github-controllo.md`, tutti i conti rifatti, `MERCATO.md` |
| R4 | Western Digital: l'annuncio letto (verifica del SoC) non nomina emulatori, ma un suo annuncio "Emulation Engineer" (scaduto, scritto prima del 21/02/2025) chiede "Expertise with Cadence, Siemens and/or Synopsys emulators" | da A a B: A 6 (fuori dalla Cina 3), B 12, emulatore nominato da 69 fuori dalla Cina; A+B 18, incasso e soglie invariati | `dati/strumenti-annunci-nuovi.csv`, conti rifatti, `MERCATO.md` (seconda passata, §3-bis) |
| R5 | Tenstorrent: l'annuncio del 17/12 usato per "Verilator sì" (utoronto) non nomina Verilator | nessuno: Tenstorrent ha altre 2 prove confermate | il file del 17/12 (`aziende-ai-revisione/`) non è di questo lavoro: scritto qui e in `fonti-verificate.csv` |

## 7. Revisione

Ogni giro: gstack `plan-ceo-review` (HOLD SCOPE) sul documento, gstack `review` (full, tutti gli specialisti) su
programmi e dati, revisore esterno nuovo (solo file e domanda). Rapporti in `gstack/`.

| Giro | plan-ceo-review (C/A/M/B) | review (C/A/M/B) | Revisore esterno (C/A/M/B) |
|---|---|---|---|
| 1 | PULITO 0/0/1/6 | PULITO 0/0/2/6 | PULITO 0/0/1/4 |
| 2 | PULITO 0/0/2/3 | PULITO 0/0/2/6 | PULITO 0/0/1/4 |
| 3 | PULITO 0/0/0/2 | PULITO 0/0/1/4 | PULITO 0/0/1/3 |
| 4 | PULITO 0/0/1/3 | PULITO 0/0/0/1 | PULITO 0/0/1/1 |
| 5 | PULITO 0/0/0/2 | PULITO 0/0/0/0 | PULITO 0/0/1/1 |
| 6 | PULITO 0/0/3/3 | PULITO 0/0/3/4 | PULITO 0/0/1/4 |
| 7 | PULITO 0/0/1/2 | PULITO 0/0/1/3 | NON PULITO 0/1/0/3 |
| 8 | PULITO 0/0/1/4 | PULITO 0/0/1/3 | PULITO 0/0/1/1 |
| 9 | PULITO 0/0/1/2 | PULITO 0/0/1/2 | PULITO 0/0/0/4 |
| 10 | PULITO 0/0/0/4 | PULITO 0/0/0/4 | PULITO 0/0/1/1 |

Rilievi del giro 1, tutti corretti in questa versione: "36, primo bersaglio del Piano B" oltre i dati (ora è un
massimo); "i banchi UVM scritti per VCS non girano" troppo generale (PlanV ne fa passare 1 su 3); 13 → 10 citazioni
(`;` senza virgolette); abbinamento dei nomi non indipendente (scritto); 16 → 15 file GitHub; conto del costo senza
programma (ora `costo_terzo.py`); campione D1 non salvato e senza intervalli (ora `campione-d1.csv`, `intervalli.py`, e
0 su 11, non 0 su 14); estrapolazione che non cambia i rapporti (ora la soglia); riassunti UVM solo in `/tmp` (ora in
`ricontrollo/uvm-log/`); ordine dell'uscita di `c1_emulatore.awk` (ora `| sort`); "tre modi" troppo largo; rimando a
"Tempo reale" mancante (ora in `piano-b-uvm/STIMA.md`).

Rilievi del giro 2, corretti in questa versione: il "massimo 28,5%" sulle D1 contava "nessun dato" come "no" (tolto: il
campione non dà limiti); la soglia "solo se ... e nessuna D1 è C1" aggiungeva una condizione che non serve (allora 2x − y >
49 e x − y > 65; dopo R3, giro 6, 52 e 67); etichetta "95%, una coda" (è il limite di un intervallo al 95% a due code); "per tutte e 36 un solo
annuncio" (34 su 36); "70 senza risultati" (63 senza risultati e 7 scartati a mano, ora con un programma); GreenWave
aveva anche VCS; `costo_terzo.py` diceva 9 numeri invece di 7; righe CSV con `;` senza virgolette in
`campione-d1.csv` e `fonti-verificate.csv`; `MERCATO.md` §10-bis ripeteva "tre modi" e "36 senza emulatore".

Rilievi del giro 3, corretti in questa versione: `MERCATO.md` §10-bis diceva "al massimo 36 non nominano un emulatore"
(sono 37 senza emulatore, 36 senza emulatore né FPGA; "al massimo" vale per chi non ne usa uno); "In breve" diceva che le
fonti di A e B erano rilette (sono rilette le prove di Verilator, non quelle di emulatore e FPGA); 13,5 → 13,4 (dopo R3: 12,6); "più
grande" senza etichetta (ora STIMATO); "4 pagine che potevano cambiare un gruppo" (erano 3, più GreenWave); 7/29, 34/36
e 70 senza secondo modo (ora `c1_dettagli.py`/`.awk` e `conta_d1_github.awk`); riga "cosa vendiamo e a chi" mancante.

Rilievi del giro 4, corretti in questa versione: `MERCATO.md` §10-bis diceva ancora "fonti di A, B ... rilette" (ora:
prove di Verilator di A e B); "4 pagine che potevano cambiare un gruppo" (3; inoltre Velaura ha un'altra prova UVM del
17/12, quindi la sua pagina da sola non poteva cambiare il gruppo); "al massimo 36 non usano un emulatore" (36 senza
emulatore né FPGA; con Olix 37); riga "cosa vendiamo e a chi" non uguale a quella di `MERCATO.md` (ora con cocotb e
"solo a prodotto finito"); ordine della lista in `c1_dettagli.awk` (ora ordinata dentro l'awk).

Rilievi del giro 5, corretti in questa versione: "tutte le prove Verilator di A e B confermate" controllava solo che il
file esistesse; per FuriosaAI il file sono esempi (ora fra le prove deboli, cercata un'altra prova senza trovarla);
testo su Velaura in §3 diverso da §7 (allineato); "ordinata con `sort`" (è ordinata dentro l'awk).

Rilievi del giro 6, corretti in questa versione: FuriosaAI era tenuta come "prova debole" mentre la regola dello studio
dice che gli esempi non contano (applicata: R3, FuriosaAI in C1, tutti i conti rifatti e `MERCATO.md` aggiornato in ogni
numero: 18 aziende con Verilator, B 11, C1 83, soglie 27 e 68); `MERCATO.md` diceva ancora "7 delle 16" (ora 7 delle 15);
le 2 righe nuove di `fonti-verificate.csv` erano finite in un file sbagliato sotto `docs/` (spostate nel file di `lab/`,
dove ora FuriosaAI è "non conta" ed Enfabrica è confermata dal secondo file); §8 diceva che ogni giro aveva rifatto la
prova UVM (non è così, ora scritto); "4-8 minuti" senza fonte e "08:40" dopo l'ultimo commit (corretti); totale di
`STIMA.md` 16-27 h (è 17-27 h, 17,5-27,5 con la lettura); `campione.py` ora toglie FuriosaAI per rifare lo stesso
campione estratto dalle 81 C1 di allora.

Rilievi del giro 7, corretti in questa versione: **ALTO** (revisore esterno) "il mercato è troppo piccolo" diceva più
dei dati: A e B sono un minimo e un massimo non c'è (allora `MERCATO.md` "In breve" punto 4, §7 e qui "In breve" sono diventati
"il mercato che si vede è piccolo, almeno 18 aziende e almeno 0,80-2,4 M$, un massimo non lo abbiamo"; cambiato di
nuovo al giro 8, vedi sotto; la parte
operativa, C1 molto più grande di A+B e quindi Piano B, resta). `MERCATO.md` §7 diceva ancora "lo nominano 25" (24:
quindi la frase del giro 6 "aggiornato in ogni numero" non era vera per quel numero; ora lo è); "11 comandi di §9" (§9
ne ha 15, detto quali sono esclusi); GEM "la più recente e la meno favorevole" (BSG PR 797 è più recente e meno
favorevole; ora detto); numeri della prova per mutazione di prima di R3 non segnati (ora segnati, e rifatta: 59 e 82);
indirizzo del secondo annuncio di FuriosaAI mancante (aggiunto qui e in `fonti-verificate.csv`); "C1 fuori: 81" in
`uscita_campione.txt` spiegato solo nel programma (ora al punto 3); `MERCATO.md` §10-bis non diceva che FuriosaAI è
passata da B a C1 (ora lo dice). Non corretto, con il motivo: `dati/github-esito.csv` riga 3 ha un `;` senza virgolette
nella citazione, come altre 8 righe del file; i programmi lo gestiscono già (`terzo_modo.py` riattacca i pezzi) e
`prove.py` legge solo i campi prima della citazione, quindi i conti non cambiano.

Rilievi del giro 8, corretti in questa versione: **MEDIO** (tutti e tre i revisori) "almeno 18 aziende" e "almeno
0,80-2,4 M$" non sono un minimo: 7 delle 15 prove fuori dalla Cina sono deboli (senza sponsor A 6 e B 10) e l'incasso
suppone che tutte comprino 2.000 ore al prezzo medio, mentre §6 di `MERCATO.md` dà prezzi più bassi per le regressioni
e per la parte bassa della S di fase 2 (ora: "ordine di grandezza, non un minimo né un massimo"). Bassi: Loongson è nella Entity List dal
2/3/2023 (regola pubblicata il 6/3/2023) e il contratto di AWS (§11.6) esclude chi ci sta (ora scritto in `MERCATO.md` §7: 17 aziende, 0,76-2,28 M$;
verificati il Federal Register 2023-04558 e il contratto AWS); "Quello che i dati dicono con sicurezza è il rapporto"
senza il limite del gruppo D (ora con la soglia 27); rimando a "§2 e §4" sbagliato (ora §1, §3 e questo §4); "GEM è il
più recente" alla riga di §4 (ora con BSG); "6 giri" in §8 (ora 8). Osservazione non corretta, con il motivo:
`piano-b-uvm/STIMA.md` dice ancora "mercato troppo piccolo" perché è la stima scritta prima del ricontrollo.

Rilievi del giro 9, corretti in questa versione: **MEDIO** (gstack) la frase tolta al giro 8 era rimasta in tre punti:
`MERCATO.md` §10-bis ("ma è un minimo"), "In breve" punto 1 ("almeno 18 usano Verilator", ora "18 nominano") e
l'elenco del giro 7 qui sopra (ora detto "allora ... cambiato al giro 8"); cercati con `grep` tutti i "minimo" e
"almeno 18" dei due documenti: in `MERCATO.md` §3 "minimo" resta, ora detto "rispetto al gruppo D". Bassi: "con la S
stimata in fase 2 il prezzo è sotto quello medio" (vale solo sotto S 2,2: a S 2,32 è 26,50 $/h); Loongson nella Entity
List dal 2/3/2023 (in vigore), non dal 6/3/2023 (pubblicazione); "solo se almeno 27" vale con le classi di oggi (ora
detto). Aggiunto anche, senza rilievo: il conto dell'incasso è al netto del 3% ad AWS.

Rilievi del giro 10, corretti in questa versione: **MEDIO** (revisore esterno) "senza emulatore nominato" usato per il
gruppo A, che è "né emulatore né FPGA": Tachyum e NVIDIA (B) nominano solo prototipi FPGA, quindi senza emulatore sono 9
(6 fuori dalla Cina), senza emulatore né FPGA 7 (4); ora `MERCATO.md` "In breve" punti 1 e 4 e §7 dicono "né FPGA".
Bassi: §8 non contava la prova UVM rifatta dal revisore esterno del giro 8 (aggiunto); storia dei giri 2 e 3 con le
soglie e il 13,4 di prima di R3 (ora segnati, con 52, 67 e 12,6); "27 è possibile, 68 è lontano" diverso da
`MERCATO.md` (ora "possibile ma lontano"); i due "In breve" davano l'incasso senza il 3% ad AWS e contando Loongson
(ora con 0,76-2,28 senza Loongson; 4,55 M$ nel conto raddoppiato); la nota del giro 9 metteva il 3% fra i rilievi
(ora "senza rilievo"). Queste correzioni le rilegge il giro di revisione del piano (passo 2).

## 8. Tempo, e la regola "molto prima della stima"

Il ricontrollo fino al giro 5 è durato circa 50 minuti di orologio (07:49-08:37 UTC, MISURATO con `date -u`, che
coincide con l'ora di un server esterno secondo la revisione del giro 6), contro
11,3-17,3 ore stimate in `piano-b-uvm/STIMA.md`. **La regola del progetto scatta anche qui.** Il motivo è nella stima,
non nel lavoro: le ore erano contate come lavoro fatto in fila da una persona (fonti lette una per una, 30-60 minuti per
giro di revisione), mentre le ricerche e i revisori sono girati in parallelo e ognuno dei giri 1-5 ha preso 6-11 minuti fra un commit di correzione e il
successivo (MISURATO dalla revisione del giro 6 sugli orari dei commit). La
revisione da capo che la regola chiede è stata fatta: 10 giri, ogni volta con istanze nuove che hanno rifatto da sé tutti
i conti e una parte delle fonti (la prova UVM l'hanno rifatta i revisori esterni dei giri 1-3 e 8; l'hanno confrontata le revisioni gstack dei giri
1-2 e i revisori esterni dei giri 4 e 7; gli altri giri non l'hanno né rifatta né confrontata: alcuni ne parlano solo per correggere il testo di §8 o per dire
che era esclusa); il giro 5 ha trovato ancora una prova che per la regola non contava
(FuriosaAI, R3), segno che i giri servono. Quello che mancava davvero, e che un altro giro di revisione non dà, era scritto nei limiti: le prove di emulatore
e FPGA di A e B non rilette, il gruppo D1 quasi non cercato, il Piano B misurato su 1 banco nostro e 3 di PlanV. Le prime
due le ha rifatte la seconda passata del 19/12 pomeriggio (§3-bis; tempo parte per parte in `piano-b-uvm/TEMPO.md`); D1
resta poco conosciuto anche dopo (dati per 2 aziende su 14 cercate), e il Piano B resta misurato su 4 banchi.

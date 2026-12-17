# Revisione gstack `plan-ceo-review` di REVISIONE.md (giro 1, 17/12/2026)

- **Skill:** gstack `plan-ceo-review`, versione gstack 1.112.1.0 (commit 37b3e49df), file non modificati. Letti per
  intero: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md`, `sections/checklist.md`.
- **Modo:** HOLD SCOPE (scelto da chi ha lanciato la revisione). Nessun utente presente: a ogni punto di approvazione
  ho preso la raccomandazione, "deciso da Claude, da rivedere".
- **Cosa ho letto:** `REVISIONE.md`; `dati/censimento.csv`, `dati/censimento-fonti.md`, `dati/emulatore-13.csv`,
  `dati/emulatore-usa-canada.csv`, `dati/emulatore-resto-del-mondo.csv`; tutti i file di `calcoli/`; per il contesto
  `CLAUDE.md`, `../aziende-ai/ANALISI.md` (§1), `../aziende-ai/calcoli/*`, `../testbench-clienti/STIMA.md` (§1, mappa),
  `../PIANO-v4.md` (obiettivo 27,8 kHz), `lab/rtl-fpga/dati/parendi_tab3.csv`,
  `lab/rtl-fpga/fase1/prova_rocket.py`, `lab/rtl-fpga/fase1/risultati/misura-core-64.txt`,
  `rocket-64core-300cicli.txt`, `lab/rtl-fpga/fase2/risultati/catene-mux.txt`, `docs/rtl-fpga/fase2/SPOSTA.md`.
  Pagine web rilette: Electronic Design (JPR 146), TechNode (Cina 3.901), Synopsys NeuReality, Synopsys SiMa.ai (due
  pagine), Cadence Akeana, annuncio Unconventional AI.
- **Cosa non ho fatto (vincoli di questo giro):** nessuna scrittura fuori da questo file. Quindi non ho lanciato gli
  script del preambolo gstack (`gstack-skill-start`, telemetria, registri in `~/.gstack`), né TODOS.md, né il log
  della revisione, né il file JSONL dei compiti: tutto questo è **non salvato** (sta solo qui). Il "revisore esterno"
  della skill (Codex o un sottoagente Plan) **non è disponibile** in questa sessione (Codex non installato, nessuno
  strumento per lanciare agenti): copertura esterna mancante, va fatta da chi mi ha lanciato. Sezione 11 (UI)
  saltata: nessuna interfaccia.

## Rilievi per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 1 | R1 |
| MEDIO | 3 | R2, R3, R4 |
| BASSO | 4 | R5, R6, R7, R8 |

Verdetto: **non pulito** (1 ALTO). I programmi rigirano tutti uguali e quasi tutti i conteggi sono giusti; l'errore
alto è una frase sulle 15 aziende "N" che il CSV non sostiene.

## Rilievi, con prova e correzione

### R1 (ALTO) - "Le 15 aziende N usano simulatori commerciali e UVM": il CSV non lo dice

**Dove:** §1 punto 4 ("Le 15 aziende senza emulatore nominato usano **simulatori commerciali** (VCS, Xcelium, Questa)
e UVM, non Verilator"); §3.3 ("Tutte, tranne Fractile, nominano simulatori commerciali o 'strumenti Cadence e
Synopsys' con UVM"); §5 S2 ("14 delle 15 aziende N usano UVM con un simulatore commerciale"); C5 ("cliente = aziende
senza emulatore **che simulano con strumenti commerciali**").

**Prova** (comando: `awk -F';' 'FNR>1 && $6=="N"{print $1" | sim="$8" | uvm="$11}' dati/emulatore-*.csv`):

| Azienda N | simulatori_nominati | uvm |
| --- | --- | --- |
| Fractile | Verilator, Icarus | desiderabile |
| DeepX | VCS Questa Xcelium | si |
| Mobilint | n | si |
| EdgeCortix | Xcelium (PR Cadence 2021) | si |
| Preferred Networks | n (SystemVerilog o SystemC) | n |
| Semron | n (Python) | si |
| Normal Computing | Xcelium, vManager, Jasper | si |
| Tensordyne | n | si |
| Eliyan | n | si |
| Quadric | n | si |
| Unconventional AI | n (strumenti Cadence/Synopsys generici) | si |
| TetraMem | n | si |
| femtoAI | n | si |
| Syntiant | n (gate-level sim generico) | n |
| EdgeQ | n ("RTL simulator" generico) | n |

Conti: un simulatore commerciale è nominato da **3 su 15** (DeepX, EdgeCortix, Normal Computing), più 1 generico
(Unconventional AI: "industry standard tools from companies such as Cadence and Synopsys", annuncio riletto da me).
UVM "si" in **11 su 15** (12 contando Fractile "desiderabile"). UVM **e** simulatore commerciale nominati insieme:
3 su 15 (4 con Unconventional). Preferred Networks, Syntiant ed EdgeQ non nominano né UVM né un simulatore
commerciale. Quindi "14 delle 15" e "tutte tranne Fractile" sono sbagliati; e §1 punto 4 dice "non Verilator" per
tutte e 15, mentre Fractile (N) usa Verilator (lo dice anche §3.3).

**Perché è ALTO:** la frase regge la conclusione "il concorrente reale delle aziende N è il simulatore commerciale" (A2,
C5, S1) e la proposta S2 di anticipare UVM nel piano. Il dato vero (11 su 15 chiedono UVM) va ancora nella stessa
direzione, ma "usano un simulatore commerciale" è una **deduzione** (UVM gira di solito su un simulatore commerciale),
non un dato MISURATO.

**Correzione:** riscrivere §1.4, §3.3, S2 e C5 con i numeri sopra: "UVM chiesto da 11 su 15; simulatore commerciale
nominato da 3 su 15 (4 con un generico Cadence/Synopsys); Fractile usa Verilator; 3 non nominano né l'uno né l'altro".
Etichettare "il concorrente è il simulatore commerciale" come STIMATO, con il motivo (UVM). Se serve la prova, il
passo dopo è leggere un secondo annuncio per le 8 aziende con UVM "si" e simulatore "n" (ricerca, 0 €).

### R2 (MEDIO) - Fasi di finanziamento: Lightelligence e Olix sbagliate, il gruppo seed/A/B cambia

**Dove:** §3.2 riga "Solo seed, A, B: 23; P 1, A 9, F 0, N 4, X 9; 10 su 14 (71%)", ripresa in §1 punto 5 e C5.
Il metodo dice: "La fase di finanziamento mancante è presa dal censimento dove c'era".

**Prova:**
- `grep -i lightel dati/censimento.csv` → `Lightelligence;Cina;n;fotonica/analogico;privata;C;...;Series C oltre $210M`.
  In `emulatore-usa-canada.csv` la riga è `Lightelligence;USA/Cina;seed (dal censimento);...;X`: il censimento dice
  **C**, non seed. Lightelligence è stata contata fra le seed/A/B.
- `grep -i olix dati/censimento.csv` → `Olix;UK;...;B;532;...;$312M Series B ago 2026`. In `emulatore-13.csv` Olix
  ha fase `n`: la regola "presa dal censimento" non è stata applicata al file delle 13. Olix (classe F) manca dal
  gruppo seed/A/B.
- Conto corretto (a mano sui numeri del programma): togliere Lightelligence (X) e aggiungere Olix (F) → 23 aziende,
  P 1, A 9, F 1, N 4, X 8; con dati 15; P+A **10 su 15 (66,7%)**, non 10 su 14 (71,4%).
- In più, Velaura AI (ex Auradine) è contata come "Series A 2026" ma la stessa cella dice "dopo Series C 153 come
  Auradine 2025": non è una startup ai primi anni. Senza Velaura: 9 su 14 (64%).

**Effetto:** la conclusione (la maggior parte delle startup giovani nomina l'emulazione, C5 smentita) resta; cambia il
numero in §1.5, §3.2 e C5.

**Correzione:** in `emulatore-13.csv` riempire `fase_finanziamento` dal censimento per tutte le 13 (Etched C,
SambaNova D+, Fractile C, Tenstorrent D+, Positron C, Olix B, FuriosaAI D, Groq D+, Lightmatter D+, ...); correggere
Lightelligence in "C (dal censimento)"; decidere e scrivere la regola per i casi tipo Velaura (ultimo round o fase
più alta raggiunta); rigirare `conta_emu.py` e `conta_emu.awk`.

### R3 (MEDIO) - Pareggio: compilazione di un chip da 64 core, velocità di un chip da 97 core

**Dove:** §4.2 C6 e "Conto del pareggio": "per vincere servono 25-33 milioni di cicli per compilazione al 3×".

**Prova:**
- La compilazione nostra (2.202-2.711 s = 54 + 144 + 2.004 e 54 + 298,4 + 2.359 s) e quella di Verilator (754,9 s / 2)
  sono misurate sul **Rocket a 64 core** (`lab/rtl-fpga/fase1/risultati/misura-core-64.txt`: "== N=64 ...",
  "Verilator 754.9 s").
- Le velocità usate (Verilator 9,27 kHz e il nostro traguardo 27,8 kHz) sono quelle di **lr10**, che ha 10 × 10 − 3 =
  **97 core** (regola N × N − 3 di ANALISI.md; `parendi_tab3.csv` riga `lr10,0.45,9.27,0.37,6.27,38.24,5888`).
- Sul design di Parendi più vicino a 64 core, lr8 (61 core), il miglior Verilator è 12,52 kHz
  (`lr8,0.74,12.52,0.74,8.60,...`). Con il 3× (37,56 kHz) e le stesse compilazioni, la formula di `pareggio.awk`
  dà **34,3-43,8 milioni di cicli** (comando: `python3 -c` con C = (comp_n − 377,45) × f_v × f_n / (f_n − f_v)),
  non 25,4-32,5.
- La REVISIONE scrive tutti e due i dati ("Rocket a 64 core" e "lr10") ma non dice che vengono da chip diversi.

**Effetto:** il bordo "25-33 milioni" è un punto di una forbice più larga (circa 25-44 milioni al 3×); la raccomandazione
(regressioni lunghe, non il singolo commit) non cambia, anzi si rafforza.

**Correzione:** aggiungere in `pareggio.py`/`pareggio.awk` il caso lr8 (stesse compilazioni, velocità di lr8) e
scrivere nel testo: "compilazioni misurate sul 64 core, velocità di lr10 (97 core) o lr8 (61 core): pareggio 25-44
milioni di cicli al 3× (STIMATO)". Una misura della compilazione su lr10 non c'è: dirlo.

### R4 (MEDIO) - "I clienti possibili esistono (15 aziende)": N vuol dire "non nominato", non "senza emulatore"

**Dove:** §1 punto 6 ("I clienti possibili esistono (15 aziende nominate al §3.3...)"); §5 S1 ("Esempi nominati: le
15 del §3.3" per "startup ... senza emulatore proprio").

**Prova:** la classe N è definita in §3.1 come "annunci di verifica letti, emulazione mai nominata": è assenza di una
prova, come A è presenza di una richiesta. La stessa REVISIONE lo mostra in A1: delle 5 aziende "senza emulazione né
prototipi" di `STIMA.md` (Tenstorrent, d-Matrix, Fractile, Axelera, Codasip), con più annunci **3 su 5** sono
diventate A (d-Matrix, Axelera, Tenstorrent nei CSV). In più fra le 15 ci sono aziende grandi o mature, non
"startup": Syntiant D, DeepX D (dal censimento), Preferred Networks. E alcune N poggiano su un solo annuncio vecchio
(EdgeQ: PDF del 2023 per un ruolo in Grecia; Syntiant: annuncio career.com 2023, URL con "j202301...").

**Correzione:** in §1.6 e S1 scrivere "15 candidati da verificare (nessun annuncio letto nomina l'emulazione; non
prova che non l'abbiano)", segnare le non-startup, e mettere in S5 un secondo annuncio o una storia di venditore per
ognuna delle 15 prima di usarle come esempi di cliente.

### R5 (BASSO) - SiMa.ai non "lo noleggia": ha comprato ZeBu in casa

**Dove:** §1 punto 5 e C5: "tre startup lo **noleggiano** nel cloud (NeuReality, Akeana, SiMa.ai)".

**Prova:** la pagina Synopsys del 21/10/2024 (`cloud-ai-chip-emulation.html`, citata nel CSV) dice che SiMa.ai è
partita da ZeBu Cloud e poi "invested in on-premises ZeBu systems" (riletta oggi). Il CSV lo dice già ("ZeBu Cloud poi
ZeBu on-prem") e anche §3.2 ("poi ZeBu in casa"): il §1.5 contraddice il resto del documento.

**Correzione:** "due lo noleggiano (NeuReality, Akeana); SiMa.ai è partita dal noleggio e poi l'ha comprato". Il
punto (le startup usano l'emulatore anche senza comprarlo all'inizio) si rafforza.

### R6 (BASSO) - Biren è nel censimento; le aziende in più sono 18

**Dove:** §1 punto 1: "circa 20 trovate solo nella ricerca sugli emulatori (Akeana, Snowcap, Upscale AI, Chain
Reaction, Hygon, **Biren** e altre)".

**Prova:** `grep -n -i biren dati/censimento.csv` → riga 80 `Biren Technology;Cina;...`. Confronto per nome fra i CSV
degli emulatori (senza big tech) e il censimento: mancano **18** aziende (Black Sesame, Chain Reaction, Hygon, Sapeon,
SpiNNcloud, Codasip, Black Semiconductor, Salience Labs, Bitfury, Akeana, Ventana, Baya Systems, Upscale AI, Snowcap,
TetraMem, femtoAI, Eridu AI, Kinara). 169 + 18 = 187, dentro "185-190".

**Correzione:** togliere Biren dall'elenco, scrivere "18" e salvare l'elenco (o aggiungerle al censimento, come già
previsto in S5). Nota: alcune delle 18 (Ventana, Codasip, Akeana: RISC-V; Bitfury, Chain Reaction: anche cripto) non
sono "chip per l'IA" nella definizione di `censimento-fonti.md`: dirlo se si sommano.

### R7 (BASSO) - Fisher p = 0,32 senza programma salvato

**Dove:** §1 punto 3 e A4, `calcoli/risultato_fisher.txt` (una riga: "Fisher p = 0.319").

**Prova:** in `calcoli/` non c'è un programma che produca quel file (`ls calcoli/`: solo conta_emu.*, pareggio.*,
risultati). La regola di `CLAUDE.md` chiede "fatto da un programma salvato con i dati, rifatto in un secondo modo".
Ho rifatto il conto (tabella 11/2 contro 33/15, test esatto a due code, somma delle probabilità ≤ di quella
osservata): **0,319**, quindi il numero è giusto.

**Correzione:** salvare `calcoli/fisher.py` (con la tabella e il metodo scritti in testa) e un secondo modo (awk o
`scipy` se c'è), e rigenerare `risultato_fisher.txt`.

### R8 (BASSO) - Percorso vecchio in censimento-fonti.md

**Prova:** `dati/censimento-fonti.md` riga 5: "File dati: `/tmp/revisione/censimento.csv`". Il file è
`dati/censimento.csv` (in `/tmp` non resta).

**Correzione:** cambiare in `dati/censimento.csv`.

### Note minori, non rilievi (nessun errore provato)

- Pareggio, due dettagli che spostano poco: la nostra compilazione include l'elaborazione (54 s) che serve anche a
  Verilator (in `prova_rocket.py` il tempo di Verilator parte dopo firtool e conversione): togliendola il pareggio
  scende a 24,6 milioni. Un'altra corsa sullo stesso 64 core dà Verilator 609,9 s per due compilazioni
  (`rocket-64core-300cicli.txt`), cioè circa 305 s: pareggio 26,4-33,5 milioni. Si possono scrivere come forbice
  insieme a R3.
- Il confronto "169 trovate" contro "146 di JPR" mescola definizioni diverse (il censimento conta 15 chip di big tech,
  11 IP, 7 aziende comprate; JPR conta aziende indipendenti). Il testo non dice che 169 > 146 significhi qualcosa, ma
  una riga lo eviterebbe.
- §7 (gstack e revisore esterno) è ancora vuoto: atteso, si riempie dopo i giri.

## Cosa ho controllato ed è giusto

- **Programmi della REVISIONE rigirati, `diff` vuoto:** `conta_emu.py` → `risultato_conta_emu.txt`;
  `conta_emu.awk` → `risultato_conta_emu_awk.txt`; `pareggio.py` → `risultato_pareggio.txt`; `pareggio.awk` →
  `risultato_pareggio_awk.txt`.
- **Programmi dell'analisi originale (`../aziende-ai/calcoli/`) rigirati, `diff` vuoto tutti e 6:** `conta.py`,
  `conta.awk`, `ore.py`, `ore.awk`, `parendi.awk`, `piccoli.awk`. La frase della REVISIONE §4.1 ("i 6 programmi
  rigirano con uscita uguale") è giusta.
- **Tabella del censimento (§2) ricontata con awk:** 169 righe, nessun nome doppio; tipi 44/41/25/18/15/11/6/9; fasi
  seed 11, A 16, B 17, C 16, D e oltre 14 (11 D+ e 3 D), quotate 29, comprate 7, non trovata 59; paesi USA 73, Cina
  42, UK 9, Corea 7, Israele 6, Giappone 5; startup seed/A/B 44. Tutto uguale al testo.
- **Tabella §3.2:** 13 (P1 A10 F1 N1 X0), 79 (P8 A25 F1 N14 X31), 92 (P9 A35 F2 N15 X31), big tech 6 A; 44 su 61
  (72,1%), 11 su 13 (84,6%), 33 su 48 (68,8%), 15 su 61 (24,6%). Verilator 2 su 92 (Fractile, Tenstorrent, tutte e
  due nelle 13: "2 su 13" e "nessuno dei 79 nuovi" sono giusti); cocotb 3 su 92 (+ Olix).
- **Elenco P (9) e N (15)** coincide con i CSV.
- **Fonti rilette oggi:** JPR 146 a fine 2025, 21 acquisizioni o fallimenti, 28 mld $ (Electronic Design); Cina 3.451
  / 3.626 / 3.901 (TechNode); NeuReality "Rather than go through the costly, time-consuming process..." su ZeBu Cloud
  (Synopsys); Akeana "adopted Cadence's Xcelium Logic Simulator, Palladium Emulation Cloud" (Cadence); Unconventional
  AI: UVM/SystemVerilog e strumenti Cadence/Synopsys, nessuna emulazione. Tutte come scritto.
- **Ingressi del pareggio contro il repo:** 54 s di elaborazione e 754,9 s di Verilator (`misura-core-64.txt`);
  2.004 s (`catene-mux.txt` riga 73) e 2.359 s (`SPOSTA.md`); 298,4 s di conversione (`misura-core-64.txt`); 9,27
  kHz = miglior Verilator su lr10 (`parendi_tab3.csv`); 27,8 kHz = 3 × 9,27 (`PIANO-v4.md` riga 41). Formula e
  aritmetica giuste; 13,9 kHz (1,5×) sta dentro l'1,4-2,1× di `STIMA.md`.
- **A1:** le 5 di `STIMA.md` sono davvero Tenstorrent, d-Matrix, Fractile, Axelera, Codasip (STIMA.md righe 95-96), e
  nei CSV d-Matrix, Axelera e Tenstorrent sono A, Fractile N, Codasip X. Giusto.
- **C2:** 600/27,8 = 21,6; 1.400/27,8 = 50,4; 2.000/27,8 = 71,9 (`risultato_conta.txt`). Giusto.
- **C3:** nel repo non c'è la capacità in porte di uno ZeBu Server 5 (grep su tutto il repo): "non calcolato" è giusto.
- **Etichette:** MISURATO sui conteggi dei CSV, DICHIARATO sulle frasi dei venditori, RIPORTATO su JPR/TechNode, con
  "non letto da me" su heise; STIMATO sul pareggio. Coerenti con le definizioni in testa, salvo R1 (deduzione
  presentata come dato).
- **Nessun file fuori dalla cartella toccato:** `git status` mostra solo `docs/rtl-fpga/aziende-ai-revisione/` nuova.

## Parti della skill (HOLD SCOPE, documento di analisi, non codice)

**Audit iniziale.** Ramo `claude/agenti`, ultimo commit `561ad72`; la cartella della revisione non è ancora in git.
Nessun design doc di `/office-hours` (sessione lanciata da un agente: l'offerta si salta). Learnings, brain context e
ricerca Aside: non lanciati (scriverebbero fuori da questo file o fuori dai vincoli).

**0A Premessa.** Problema vero: sapere se il cliente del piano ("startup che usano Verilator e non comprano
emulatori") esiste e quanto è grande. La REVISIONE risponde al problema giusto (non solo un indicatore) e la sua
scoperta principale (Verilator quasi assente, 2 su 92) è sostenuta dai dati. Costo del non fare niente: si
costruisce per un cliente stretto senza saperlo.

**0B Cosa esiste già / righe di realtà.**

```
REALITY: premise-table finding 1 frase dichiarata come dato non è sostenuta (R1); unverified=0 sui numeri ricontati REVISIONE.md §1 p.4, §3.3, §5 S2
REALITY: already-done pass nessun lavoro precedente rifà questa revisione; l'analisi originale è in ../aziende-ai/ (5 giri) ../aziende-ai/ANALISI.md:1
REALITY: surface-check pass tutti i comandi d'uso scritti nei programmi girano come scritti calcoli/conta_emu.py:2, calcoli/pareggio.awk:1
REALITY: binding-decisions pass la riga "cosa vendiamo e a chi" del PIANO-v4 è rispettata in testa REVISIONE.md:9
REALITY: numbers finding tutti i numeri rifatti; errati: seed/A/B 10/14 (R2), pareggio 25-33 M senza forbice (R3), "circa 20" e Biren (R6) dati/emulatore-usa-canada.csv (Lightelligence), dati/emulatore-13.csv (Olix)
REALITY: deferred-asks pass la richiesta di Mirco (trovare altre aziende, non solo le 13) è soddisfatta: 169 + 18 REVISIONE.md:3
REALITY: pr-count n/a nessuna pull request (documento di ricerca)
PLAN_REALITY: non lanciato (lo script scrive o legge stato gstack fuori da questo file); righe compilate a mano
```

**0C Stato ideale.**

```
  OGGI                          QUESTA REVISIONE                    TRA 12 MESI
  13 aziende scelte, cliente    169+18 aziende, 92 con classe       lista di clienti veri con flusso di
  "usa Verilator, niente   ---> emulatore; Verilator 2/92;     ---> verifica provato (2 fonti ciascuna),
  emulatore" non misurato       cliente da riscrivere (S1)          prezzo del noleggio, pilot avviato
```

**0D / 0E.** Nessuna scelta di approccio nuova. Modo HOLD SCOPE dato da chi ha lanciato la revisione (nessuna
domanda; "deciso da Claude, da rivedere" per tutte le scelte qui sotto).

**0G HOLD SCOPE.** Il lavoro minimo per chiudere: correggere R1-R8 nei file esistenti (REVISIONE.md, 2 CSV,
censimento-fonti.md, 2 programmi del pareggio, 1 programma Fisher nuovo). Nessun rinvio necessario: sono tutte
correzioni di testo o di dati, 1-2 ore. Deciso da Claude, da rivedere: tenerle tutte in questo giro.

**0I Ordine del lavoro di correzione.** Ora 1: R2 (fasi nei CSV) e rigiro di `conta_emu.*`; R7 (fisher.py). Ora 2:
R1 e R4 (testo §1, §3.3, §5), R3 (caso lr8 nei programmi del pareggio), R5, R6, R8. Poi revisore nuovo.

**Sezioni 1-10 (adattate a un documento di analisi).**
1. *Architettura:* catena dati → programmi → risultati → testo; diagramma sotto. Punto debole: le fasi copiate a mano
   dal censimento nei CSV degli emulatori (R2). Rilievi: R2.
2. *Mappa errori e rimedi:* vedi registro sotto. Rilievi: R1, R3, R4.
3. *Sicurezza:* nessun dato personale o segreto nei file (solo aziende, URL pubblici). Nessun problema trovato.
4. *Flusso dati e casi limite:* celle "n", "dal censimento", fasi composte (Velaura) e nomi diversi fra file (Celestial
   AI / CelestialAI, Tachyum B nel censimento e C nel CSV emulatori) non sono gestiti dal programma: rilievo R2.
5. *Qualità dei programmi:* semplici e leggibili; `presto()` decide la fase dal prefisso del testo, fragile (R2). Manca
   il programma Fisher (R7).
6. *Test:* il secondo modo (awk) c'è per conta ed emulatore e per il pareggio; manca per Fisher (R7). Nessun test che
   controlli che le fasi dei CSV coincidano con il censimento: proposto in R2 (confronto per nome, come ho fatto io).
7. *Prestazioni:* non pertinente (pochi KB). Nessun problema trovato.
8. *Osservabilità:* ogni riga ha citazione e URL; data della fonte quasi sempre presente. Nessun problema trovato
   oltre R4 (annunci vecchi usati come unica prova).
9. *Uscita / rilascio:* il documento non è ancora in git; §7 vuoto. Nessun errore, solo da completare.
10. *Traiettoria:* reversibilità 5 su 5 (testo). Rischio: S1 e S2 entrano nel piano con un dato gonfiato (R1).
11. *Design e UX:* SALTATA (nessuna interfaccia).

**Registro errori e rimedi (livello strategia).**

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo controlla |
| --- | --- | --- | --- |
| Classe N come "cliente possibile" | assenza di prova letta come prova di assenza | nessuno (R4) | correzione R4, secondo annuncio per ognuna |
| "Concorrente = simulatore commerciale" | deduzione da UVM presentata come dato | nessuno (R1) | correzione R1 |
| Fasi di finanziamento | copiate a mano, divergono dal censimento | nessuno (R2) | confronto per nome nel programma |
| Pareggio | ingressi di chip diversi | nessuno (R3) | caso lr8 nei programmi |
| Numeri senza programma | non rifacibili | nessuno (R7) | fisher.py + secondo modo |

**Registro dei modi di guasto.**

```
  PARTE               | GUASTO                       | CORRETTO? | TEST? | SI VEDE?          | SCRITTO?
  --------------------|------------------------------|-----------|-------|-------------------|---------
  §1.4 / S2           | 14/15 invece di 3-4/15       | N         | N     | no (sembra dato)  | N  <- R1
  conta_emu (presto)  | fase sbagliata/mancante      | N         | N     | no                | N  <- R2
  pareggio            | 64 core contro lr10          | N         | N     | in parte          | N  <- R3
  §1.6 / S1           | N letto come "senza emul."   | N         | N     | no                | in parte (§3.4) <- R4
  Fisher              | nessun programma             | N         | N     | sì                | N  <- R7
```

Nessuna riga è "silenziosa e grave" al livello CRITICO: i numeri si possono rifare e le conclusioni principali
reggono.

**Diagramma del flusso dei dati.**

```
  fonti web ──> 3 lavoratori Claude ──> dati/emulatore-*.csv ──┐
                                           ^ fase "dal         ├─> conta_emu.py / .awk ─> risultato_conta_emu*.txt ─> §1, §3
  liste/aggregatori ──> dati/censimento.csv ┘ censimento" (a mano, R2)
  repo (misure 64 core) + parendi_tab3 (lr10) ──> pareggio.py / .awk ──> risultato_pareggio*.txt ──> C6 (R3)
  (nessun programma) ──> risultato_fisher.txt ──> §1.3, A4 (R7)
  ombra: cella "n" -> fuori dal gruppo seed/A/B (Olix); cella copiata male -> dentro (Lightelligence)
```

Diagrammi di stato, deploy e rollback: non pertinenti (nessun codice in produzione). Diagrammi vecchi nei file
toccati: nessuno.

**NON in questo giro:** la ricerca nuova di S3, S4, S5 (proposte della REVISIONE, da approvare da Mirco); il prezzo
degli emulatori (C8). Motivo: HOLD SCOPE, sono lavori nuovi.

**Compiti (non salvati in JSONL: scrittura vietata in questo giro).**

- [ ] T1 (P1, ~30 min) — R1: riscrivere §1.4, §3.3, S2, C5 con 3-4/15 e 11/15; STIMATO per la deduzione. Verifica: il
  comando awk di R1.
- [ ] T2 (P2, ~30 min) — R2: fasi dal censimento in `emulatore-13.csv`, Lightelligence C, regola per Velaura; rigirare
  `conta_emu.*`. Verifica: `diff` fra i due modi e confronto per nome con il censimento.
- [ ] T3 (P2, ~30 min) — R3: caso lr8 in `pareggio.py`/`.awk` e forbice nel testo. Verifica: 34,3-43,8 milioni.
- [ ] T4 (P2, ~15 min) — R4: "candidati da verificare" in §1.6 e S1.
- [ ] T5 (P3, ~20 min) — R5, R6, R8 (testo) e R7 (`fisher.py` + secondo modo). Verifica: p = 0,319.

## RAPPORTO DI REVISIONE GSTACK

| Revisione | Comando | Perché | Giri | Stato | Rilievi |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | strategia e scope | 1 | ISSUES OPEN (non salvato nel registro gstack) | 0 C, 1 A, 3 M, 4 B |
| Outside Review | Codex / sottoagente Plan | seconda opinione | 0 | non disponibile | - |
| Eng Review | `/plan-eng-review` | - | 0 | non lanciata | - |
| Design Review | `/plan-design-review` | - | 0 | non pertinente | - |
| DX Review | `/plan-devex-review` | - | 0 | non pertinente | - |

- **COPERTURA ESTERNA:** non disponibile in questa sessione (Codex non installato, nessuno strumento per agenti). Per
  la regola di `CLAUDE.md` serve un revisore esterno nuovo, lanciato da chi coordina.
- **VERDETTO:** nessuna revisione CLEAR; prossimo passo: correggere R1-R8 e rifare il giro con un revisore nuovo.

**UNRESOLVED DECISIONS:**
- R1: riscrivere la frase sui simulatori commerciali (raccomandato sì; deciso da Claude, da rivedere)
- R2: regola per la fase (ultimo round o fase più alta) nei casi tipo Velaura (raccomandato: fase più alta raggiunta;
  deciso da Claude, da rivedere)
- Revisore esterno di questo giro: mancante

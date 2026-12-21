# gstack `plan-eng-review` del piano della fase 3 (core RTL ISA v2 + N1), giro 2 (21/12/2026)

- **Piano rivisto (bersaglio fisso):** `docs/rtl-fpga/fase3/PROGETTO-fase3.md`, commit `1b7ba910`, sha256
  `da691ebd882b0f3a` (le correzioni del giro 1 sono nella tabella del §6).
- **Domande del giro:** (1) le correzioni del giro 1 sono giuste e complete? (2) hanno portato errori nuovi? (3) il
  piano intero regge contro il contratto `contratti/ISA.md` v2 e il codice citato?
- **Chi:** un'istanza di Claude che esegue la skill `plan-eng-review` completa (gstack in `~/.claude/skills/gstack`).
  La seconda opinione esterna è fatta a parte da un'altra istanza (Codex non è installato).
- **Come è girata la skill:** gli script funzionano (`gstack-skill-start` → `SKILL_START_PROTO: 1`, `SESSION_KIND:
  interactive`; `gstack-slug`, `gstack-plan-reality`, `gstack-review-read`, `gstack-learnings-search`,
  `gstack-decision-search` rispondono). Le domande all'utente della skill (menu del bersaglio, offerta di
  `/office-hours`, impostazione delle "learnings" fra progetti, messaggi di benvenuto) non le ho fatte: sono
  un'istanza lanciata da un'altra, il bersaglio è nominato nella richiesta, e ai punti di decisione ho scelto la
  raccomandazione, scritto "deciso da Claude, da rivedere". Nessuna ricerca sul web: non serviva, tutto si controlla
  sul repo.
- **Niente è cambiato nel repo** tranne questo file. Prove e conti in `/tmp/rev-f3-eng2/` (fuori dal repo):
  `vcpl_pico.py`, `vcpl2.py` (copia di quello del revisore del giro 1), `conti2.py`.

## Esito: PULITO — 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO

In breve:
1. **Correzioni del giro 1:** 13 su 16 sono giuste e complete. Tre hanno un difetto: la correzione M3 ha messo
   al posto del numero vecchio di Rocket un altro numero vecchio, e anche quello di PicoRV32 non è più quello di
   oggi (**M1** sotto); la correzione M1 cita un rapporto che vale solo per i registri, non per tutto lo stato
   (**B1**); la correzione M2 lascia P6 a 2,5 g anche se la porta è passata a P3 (**B2**).
2. **Errori nuovi portati dalle correzioni:** nessuno di grave. B1 e B2 sono nati con le correzioni.
3. **Piano intero:** i tempi del §4 tornano con l'ISA v2 per ogni programma valido (rifatto il controllo del giro 1,
   sotto); il trucco di P2 funziona; il modo veloce del modello C++ tiene i controlli che dipendono dai dati, quindi i
   programmi a caso filtrati dal modello sono davvero validi anche dopo il primo Vcycle. Due buchi piccoli nuovi:
   l'ordine delle righe della traccia (**B3**) e la memoria per core di O8, che il piano dice di reggere ma che non
   si può provare così (**B4**).

---

## Controllo delle correzioni del giro 1 (una per una)

| Rilievo del giro 1 | Correzione nel piano | Giusta e completa? | Prova |
| --- | --- | --- | --- |
| M1 gstack (lettura di tutto lo stato a ogni Vcycle troppo cara) | §2 punto 2: lettura diretta dalle memorie simulate a ogni Vcycle; N1 ai Vcycle 0, 1, 2, ogni 1.000 e all'ultimo; traccia nello stesso processo | **Giusta, con un numero sbagliato** (B1) | r. 38-42; conti in `conti2.py` |
| M2 gstack (N1 serve già a P4-P5) | porta di base in P3 (r. 68), P6 resta a 2,5 g (r. 71) | **Giusta, stima non rifatta** (B2) | `CONTROLLO.md` r. 196-201 |
| M3 gstack (Rocket con k vecchio) | "k 32, toro 6×6, VCPL 1.531 con il compilatore di oggi" (r. 25, r. 70) | **No: è un altro numero vecchio** (M1 di questo giro) | `m-gen.txt` è del 16/12; corse di oggi sotto |
| M4 gstack (modello rivisto solo alla fine) | revisione dopo ogni parte (r. 81-83) e in P1 "prima di usarla come riferimento" (r. 66) | sì | r. 66, 81-83 |
| M5 gstack (`corsia.v` non citato) | riga in §1 (r. 26) | sì (l'ALU è a r. 162-187, il piano dice 160-185: differenza di 2 righe, non conta) | `corsia.v` r. 162-187 |
| B1 gstack (totale 17,0) | 17 g (r. 74) | sì | `conti2.py`: 17,0 e 17,0 in due ordini |
| B2 gstack (strumenti già presenti) | P0 "installa.sh finito oggi" (r. 65) | sì | `verilator --version` → "Verilator 5.054 2026-11-01"; `firtool --version` → "CIRCT firtool-1.165.0" |
| B3 gstack (O7 scritto male) | "così com'è non sta in 64 KiB; ci sta con la soluzione A" (r. 21) | sì | `N4-MEMORIA.md` r. 41; `RISULTATI-A4-A2.md` r. 48 |
| B4 gstack / R2 esterno (piano B di P1 senza traccia) | la traccia la dà la copia Python (r. 66) | sì | `modello_rif.py` è ciclo per ciclo (ISA.md r. 12) |
| B5 gstack (`test_fuzz.py`) | §1 r. 27 e P4 r. 69 | sì | `test_fuzz.py` r. 60-100 |
| R1 esterno (L minimo, parametri) | L ≥ 6, parametri fissi, prove a L 6, 8, 14 (r. 51-55) | sì (la lista non ha P e F: un programma più lungo della memoria si ferma comunque al caricamento, non conta) | r. 52-55 |
| R3 esterno (`installa-rocket.sh`) | in P0 (r. 65) | sì | `installa-rocket.sh` esiste; non installa pacchetti di sistema (`grep apt\|sudo` vuoto) |
| R4 esterno (volumi) | traccia nello stesso processo, N1 ogni N (r. 38-45) | sì | r. 44-45 |
| R5 esterno (ciclo della traccia nel modo veloce) | ciclo vero calcolato (r. 47-49) | sì, ma manca l'ordine delle righe (B3) | `motore.cpp` r. 470-545 |
| R6 esterno (prove v1 da riscrivere) | "riscritte dove serve ... per esempio r. 187" (r. 66) | sì | `test_modello.py` r. 187: `SEND rd=5` |
| Totale e ordine | revisione dopo ogni parte, commit dopo ogni parte | sì | r. 81-83 |

---

## Controllo dei tempi (§4 contro ISA v2), rifatto

Fatti letti di nuovo: il banco N4 legge in modo sincrono e dà il valore vecchio nello stesso ciclo della scrittura
(`rf_diviso_rete256_lutram.v` r. 7-10: `if (we) m[wa] <= wd; rd <= m[ra];`), scrive 17 bit (V + C) su tutte e due le
parti (r. 25-26: `wdp`, `wdn` da 17 bit), e la parte della rete prende l'indirizzo meno 1.792 (`wan [7:0]`, r. 26).

| Effetto | Piano §4 | ISA v2 | Torna? |
| --- | --- | --- | --- |
| scrittura della pipeline | entra a t + L − 1, visibile da t + L | visibile da t + L (§2 punto 3) | sì |
| arrivo di un `SEND` | scritto a t + L + h, visibile da t + L + h + 1 | arriva a t + L + h, visibile da t + L + h + 1 (§4) | sì |
| `LST` | scrive a t + L − 1 | effetto a t + L, `LLD` emessa a t + L la vede | sì |
| `LLD` letta a t + δ | "qualche ciclo dopo t" | letta al ciclo di emissione | sì, con δ ≤ L − 2 (il risultato entra a t + L − 1): le `LST` che cambiano quella lettura sono in volo al ciclo t, cioè un errore (§2 punto 5) |
| fine del Vcycle | ultima scrittura a VCPL − 1 | t + L ≤ VCPL, t + L + h + 1 ≤ VCPL (§2 punto 3) | sì |
| L minimo | L ≥ 6 | L ≥ 1 | sì per i programmi che il banco accetta: con L = 6 ci sono 5 cicli (t + 1 ... t + 5) per lettura del banco + 4 stadi |
| porte della rete | due porte di scrittura in due memorie diverse | §4 (v2) | sì: l'host usa la porta della pipeline per 0-1.791 e quella della rete per 1.792-2.047 (§4 del piano, r. 98-99), come le due porte del banco |

Nessun controesempio trovato.

**Programmi a caso "validi":** il dubbio era che dopo il primo Vcycle il modello C++ (modo veloce) non controllasse
più le regole che dipendono dai valori (indirizzo ≥ W, `LLD` con una `LST` in volo), e che un programma "valido" al
Vcycle 0 diventasse non valido più avanti, facendo vedere al core una differenza finta. Non è così: `motore.cpp`
r. 7-10 "restano i controlli che dipendono dai dati (indirizzi, LLD con un LST in volo, bit sopra la larghezza,
copie)", e il codice li fa (r. 485-490: `if (ind >= p.W) throw ...` e "legge l'indirizzo ... con un LST in volo"; r. 500-505: coda `lst` delle `LST` in volo). In
`modello-cpp.txt` r. 102 il fuzz conta 332 programmi su 20.000 con "errore dopo" il primo Vcycle: il filtro li prende.

---

## Rilievi

Formato di gstack accanto al voto del progetto: `[CRITICAL|INFORMATIONAL] (confidence: N/10) file:riga`.

### M1 (MEDIO) — I numeri "di oggi" di PicoRV32 e Rocket piccolo non sono di oggi, e la prova di P2 "stesso VCPL di oggi" non ha un punto fisso
`[INFORMATIONAL] (confidence: 9/10)` `PROGETTO-fase3.md` r. 25: "PicoRV32 (k 4, VCPL 635, RIPORTATO da
`fase2/risultati/t8-pico-oggi.txt`) e Rocket piccolo (k 32, toro 6×6, VCPL 1.531 con il compilatore di oggi,
RIPORTATO da `fase2/risultati/m-gen.txt` r. 49)"; r. 67 (P2): "prova: stesso VCPL di oggi, modello v2 uguale
all'interprete su PicoRV32 e Rocket piccolo"; r. 70 (P5): "Rocket piccolo (k 32, VCPL 1.531 ...)".

Prova 1, PicoRV32 (MISURATO oggi, `/tmp/rev-f3-eng2/vcpl_pico.py`, stessa strada di
`confronto_verilator.compila_programma` con F = 1: `compila_fpga.prepara` + `compila.compila`, FNX-IR rifatto oggi da
`picorv32.v` con `converti.py`, sha256 `42c73f1085104117`):
```
operazioni FNX-IR 1991
k richiesto None -> k 8 vcpl 587 W 16384
k richiesto 4 -> k 4 vcpl 638 W 16384
```
Il 17-18/12 era "FNX-IR 1987 operazioni; F = 1, k = 4, VCPL 635" (`t8-pico-oggi.txt` r. 4,
`confronto-verilator-oggi.txt` r. 5). Il compilatore non è cambiato da allora (ultimo commit sul codice del
compilatore: `9407c5bf` del 17/12 19:17; dopo solo prove, `d033cf67`), il convertitore sì: 14 commit di N5 su
`fase1/fnxir/converti.py` dal 18/12 al 21/12 10:33 (`git log --since=2026-12-17 -- lab/rtl-fpga/fase1/fnxir`), e N5 è
ancora in corso. Quindi oggi PicoRV32 dà 1.991 operazioni e k 8 / VCPL 587 da solo, o VCPL 638 a k 4: nessuno dei
due è 635.

Prova 2, Rocket piccolo (RIPORTATO, non rimisurato: il FIRRTL di Rocket non c'è sulla macchina, `find
/home/claude/strumenti -name '*.fir'` vuoto): "k 32, VCPL 1.531" viene da `m-gen.txt` (intestazione r. 46: "16/12/2026
10:05 UTC") e da `modello-cpp.txt` §6 (16/12). Dopo il 16/12 il compilatore è cambiato (riparto dei registri e
spostamento di serie, 17/12): a k 64 il VCPL era 1.565 il 16/12 (`m-gen.txt` r. 49, "64: 1565") e 1.232 il 18/12
(`confronto-verilator-oggi.txt` r. 13, "k = 64, VCPL 1232", con `--k` dato a mano, r. 2). Quindi "1.531 con il
compilatore di oggi" non è una misura di oggi, e non è detto che oggi il compilatore scelga ancora k 32.

Perché conta: la prova di P2 confronta con un numero che oggi non esce più (falso allarme, o peggio un numero
cambiato a mano per farla passare), e P5 dimensiona il banco Verilator (4 o 8 core per PicoRV32; 32 o 64 per Rocket)
su numeri che non valgono. La correzione M3 del giro 1 aveva lo stesso scopo e ha messo un altro numero vecchio.

**Correzione proposta (deciso da Claude, da rivedere):** in P2 fissare l'ingresso: FNX-IR di PicoRV32 e di Rocket
piccolo salvati con il loro sha256 e il commit del convertitore, k scritto (per esempio k 4 per PicoRV32 come nella
fase 2, e il k che il compilatore sceglie oggi per Rocket, misurato in P0 dopo `installa-rocket.sh`); "stesso VCPL"
vuol dire: nello stesso processo, sullo stesso FNX-IR, VCPL con `_registri` originale = VCPL con quello a due parti
(non un numero letto da un file). In §1 scrivere i numeri con la data e il commit da cui vengono.

### B1 (BASSO) — Il rapporto citato per la lettura con N1 a ogni Vcycle vale solo per i registri
`[INFORMATIONAL] (confidence: 9/10)` r. 38-42: "il banco confronta **tutto** lo stato di ogni core (V e C dei 2.048
registri, le W parole di memoria) ... lo stesso stato si legge con la porta dell'host N1 ... leggerlo con N1 a ogni
Vcycle costerebbe da 12,9 a 42,8 volte la corsa (RIPORTATO dalla revisione, `gstack/01-plan-eng-review.md` M1)".
In M1 del giro 1, 12,9 e 42,8 sono la colonna "parole di registri per Vcycle" con una porta per FPGA; con le W parole
(W = 16.384, `compila.py` r. 80-83) la stessa tabella dà 116× e 385×. Rifatto (`conti2.py`, due modi, e `awk`):
```
pico k4: solo registri, una porta 12.9x | tutto lo stato, una porta 116.1x | tutto lo stato, una porta per core 29.0x
rocket k32: solo registri, una porta 42.8x | tutto lo stato, una porta 385.3x | tutto lo stato, una porta per core 12.0x
pico k4 (secondo modo): 116.1x ; con N1 ogni 1.000 Vcycle: 11.7% della corsa (una porta)
rocket k32 (secondo modo): 385.3x ; con N1 ogni 1.000 Vcycle: 44.9% della corsa (una porta)
```
La scelta del piano (lettura diretta a ogni Vcycle, N1 ogni 1.000) resta giusta, anzi più giusta. Ma il numero
scritto è sbagliato, e il piano non dice ancora se la porta legge un core alla volta o tutti insieme (chiesto da M1
del giro 1): con una porta per FPGA la lettura con N1 ogni 1.000 Vcycle costa il 45% della corsa su Rocket piccolo.
**Correzione:** scrivere "da 116 a 385 volte con una porta per FPGA, da 12 a 29 volte con una porta per core" e dire
quale delle due fa P3.

### B2 (BASSO) — P6 resta a 2,5 g anche se la porta dell'host è passata a P3, e P3 non cresce
`[INFORMATIONAL] (confidence: 8/10)` r. 68 (P3 "con la porta dell'host di base: caricamento, scrittura e lettura di
registri e memoria", 4 g, come prima della correzione) e r. 71 (P6 2,5 g, "la parte bassa perché la porta di base
nasce già in P3"). Ma la parte bassa di `CONTROLLO.md` §N1 (2,5 g, r. 201) contiene già la porta: r. 197 "Porta
dell'host sulle memorie e sui registri dei core, in RTL | 1-2 g". Senza la porta, N1 è 0,5 + 1 + (0-0,5) =
**1,5-2 g** (`conti2.py`, due modi). Così 1-2 g di lavoro sono passati da P6 a P3 senza cambiare le due stime. Il
totale non cambia molto, ma il piano controlla le stime "parte per parte" (r. 76, ±30% di `PIANO-v4.md` §5): con
la porta, P3 può finire fuori stima (4 g + 1-2 g = +25-50%) per un errore di conto, non di lavoro.
**Correzione:** P3 da 5 a 6 g e P6 1,5-2 g (o scrivere perché P3 non cresce); totale da rifare.

### B3 (BASSO) — "Uguali riga per riga": il modello veloce e il core producono le righe in ordine diverso
`[INFORMATIONAL] (confidence: 8/10)` r. 36-37: "Devono essere uguali riga per riga, ciclo compreso"; r. 44: "il banco
la confronta nello stesso processo, ciclo per ciclo, mentre la produce". Il modo veloce di `motore.cpp` esegue le
emissioni ciclo per ciclo e mette gli effetti in `pend` in ordine di emissione (r. 470-474: `for (int ciclo = 0; ...)
... for (size_t i = i0; i < i1; i++)`; r. 508-509: `case SEND: pend.push_back({e.dest_i, e.rd, VV[e.a], 0});`), mentre il
core li produce quando arrivano. Controesempio (L = 14, toro 4 × 1): core 0 emette `SEND` a core 3 (h = 3) al ciclo
0 e `ADD` al ciclo 1. Il modello li produce in questo ordine: `SEND` (visibile a 18), `ADD` (visibile a 15). Il core li
produce al contrario: `ADD` (scritto a 14), `SEND` (scritto a 17). Tutti e due giusti, ma "riga per riga" nell'ordine
di uscita dà una differenza. Lo stesso fra core diversi nello stesso ciclo. (Prior learning applied:
modello-cpp-veloce-scrive-subito, confidence 9/10, from 2026-12-21.)
**Correzione:** scrivere l'ordine della traccia: righe ordinate per (ciclo visibile, core, tipo, registro o
indirizzo), con il modello che tiene gli effetti calcolati fino al loro ciclo visibile (al più L + h cicli).

### B4 (BASSO) — La memoria dati per core (O8) è "retta come parametro", ma il banco del piano non la può provare
`[INFORMATIONAL] (confidence: 7/10)` r. 101-102: "la memoria dati per core è un parametro (O8: un core senza memoria
non ha la URAM)"; r. 110: "O8 nel compilatore e nell'ISA (W per core): il core lo regge come parametro". Ma r. 52-53:
"Il core è costruito con parametri fissi (R, Rn, L, W, NX, NY): il banco rifiuta un programma con parametri diversi
da quelli del core". Nell'ISA W è uno solo per la macchina (ISA §1 r. 46; il compilatore scrive `'W': W_core`, un solo
valore, `compila.py` r. 173), quindi un core costruito con alcuni core senza memoria rifiuta ogni programma, e
nessuna prova di P4, P5 o P7 nomina questa forma. Il piano dice che il core la regge, ma nessuna prova la vede
(regola del progetto: nessuna prova senza un errore che prenderebbe).
**Correzione:** o una prova diretta in P4 (programma senza `LLD`/`LST` nei core senza memoria, banco che confronta la
memoria solo dove c'è) con un guasto in P7, o scrivere in §5 che O8 nel core non è provato qui.

### Cose controllate che tornano (nessun rilievo)
- `calendario.py`: `pianifica` chiama `_calendario` (r. 173) prima di `_registri` (r. 177); `_registri` r. 268-270,
  `_alloca` r. 278-320. Nessun altro punto del compilatore chiama `_alloca` per assegnare i registri: `grep
  '_registri\|_alloca'` dà solo `calendario.py`. Il riparto (`compila._riparando`, r. 97-108) parte solo con
  `ErroreRegistri`; con i valori vivi misurati (PicoRV32 Pv 197 / Nv 32; Rocket a k 32 "registri per core max 426",
  `m-gen.txt` r. 52) non scatta.
- Il compilatore scrive `'isa': 1` (`compila.py` r. 173, `compila_fpga.py` r. 147) e il modello v1 rifiuta altro
  (`modello_rif.py` r. 59-60): il file di P2 deve scrivere `isa` = 2 e `Rn`; il piano lo dice in P1 ("`isa` = 2 e
  `Rn` nel file") e il banco rifiuta un `Rn` diverso, quindi un errore qui si vede subito.
- Banco N4: 4 copie da 2.048 × 17 per la pipeline e 4 da 256 × 17 in LUTRAM per la rete
  (`rf_diviso_rete256_lutram.v` r. 1-3), 4 porte di lettura: bastano a `LUT` (4 sorgenti).
- Numeri citati e trovati uguali: 799.992 letture (`BANCO-DIVISO.md` r. 80); 27 prove e 67 guasti (`ISA.md` r. 18);
  621.533 cicli e `ok` (`confronto-verilator-oggi.txt` r. 6-7); 26 istruzioni (`isa.csv`, 26 righe); 10,5 g e ±30%
  (`PIANO-v4.md` r. 371 e r. 157); N1 2,5-4 g (`CONTROLLO.md` r. 188); "3 giorni ... circa 2,5 ore"
  (`RISULTATO-parole-strette.md` r. 58); O7, O8 "sì di Mirco 18/12", O5 "no per ora" (`N4-MEMORIA.md` r. 41, 90-91).
- File e cartelle citati esistono: `installa.sh`, `installa-rocket.sh`, `verilator-veloce/`, `fase1/banco/`,
  `prova_pico_cpp.py`, `prova_rocket_cpp.py`, `test_fuzz.py`, `corsia.v`, `tb_corsia.sv`, `guasti_corsia.py`.
- `--all-specialists` esiste nella skill `review` (`review/SKILL.md` r. 124).
- Confini: scrive solo in `lab/rtl-fpga/fase3/` e `docs/rtl-fpga/fase3/` (cartella `lab/rtl-fpga/fase3` non c'è
  ancora); non tocca `n5-clock`, compilatore, modelli originali; non rifà il lavoro sul core (N4) né le parole
  strette; il modello C++ va alla v2 in una copia, come ha chiesto il coordinatore.

---

## Sezioni della skill

### Scope gate
Bersaglio nominato nella richiesta (un percorso): `PROGETTO-fase3.md`. Nessun menu.

### Preamble, brain, design doc, learnings
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `BRANCH: main` (lo script), ramo vero `claude/agenti`
  (`git branch --show-current`); i blocchi di benvenuto (`lake-intro`, `first-run-tip`) non li ho seguiti: nessun
  utente a cui mostrarli.
- Brain: non usato (giro 1: `brain unreachable`). Design doc: nessuno; l'offerta di `/office-hours` non l'ho fatta
  (piano già rivisto una volta; deciso da Claude, da rivedere).
- Learnings: 1 trovata (`modello-cpp-veloce-scrive-subito`), applicata in B3.
- Decisioni del ramo (`gstack-decision-search --scope branch --recent 50`): una, del giro 1 ("tempi del core
  verificati contro ISA v2; trucco di P2 valido; costo del confronto completo da ridurre"). Il piano non la
  contraddice.

### Step 0: Scope Challenge

**A. Cosa c'è già:** vedi "Cosa esiste già" sotto. **Cambi minimi:** il piano è già al minimo per la richiesta
(core + banco + copia v2 dei modelli + N1); P2 è uno strumento di prova e non tocca il compilatore. **Complessità:**
file nuovi proposti (STIMATO, nessuno esiste): core RTL (5-8 file Verilog), banco C++ (2-3), copia v2 dei modelli
(motore.cpp, veloce.py, esporta.py, corri.cpp, modello_rif.py, isa.py + prove, circa 12), file di P2 (1),
generatore (1), guasti (1-2): più di 8 file e più di 2 moduli nuovi. Il cancello di complessità scatta: la domanda di
struttura ("Original arrangement" contro "Smaller arrangement") l'ho risolta con la raccomandazione: **disposizione
originale** (non c'è una forma più piccola che tenga gli stessi impegni: la copia dei modelli è chiesta dal
coordinatore, il core e il banco sono la richiesta). Deciso da Claude, da rivedere. Nessun taglio proposto.
Registro della scelta: `feature answers: nessun taglio; structure: A (Original arrangement), deciso da Claude;
accepted scope: piano com'è; pending remedies: M1, B1-B4`.
**Ricerca:** nessuna: ogni scelta ha un precedente nel repo (banco N4, corsia, modelli della fase 2). **TODOS.md:**
non esiste nel repo. **Distribuzione:** niente da pubblicare; gli strumenti vengono da `installa.sh` e
`installa-rocket.sh` a versione fissa.

**Reality rows:**
- premise-table: 24 affermazioni del piano controllate (tabelle sopra); 2 false o vecchie (M1: PicoRV32 k 4 / 635
  "di oggi", Rocket k 32 / 1.531 "con il compilatore di oggi"), 1 sbagliata nel numero (B1); unverified=1 (Rocket di
  oggi: manca il FIRRTL).
- already-done: `git fetch origin claude/agenti` → nessun commit nuovo dopo `1b7ba910`; nessun commit su
  `lab/rtl-fpga/fase3` o `docs/rtl-fpga/fase3` oltre al piano; la cartella del codice non c'è.
- surface-check: `--all-specialists` (`review/SKILL.md` r. 124), Verilator 5.054, firtool-1.165.0,
  `installa-rocket.sh`, `verilator-veloce/`: tutti presenti.
- binding-decisions: decisione del giro 1 e regole del coordinatore (non rifare N4 e parole strette, non toccare
  `n5-clock`, copia v2 del modello C++): rispettate.
- numbers: rifatti totale (17,0), rapporti di lettura (B1), stima di N1 senza porta (B2), VCPL di PicoRV32 (M1).
- deferred-asks: nessuna richiesta collegata lasciata fuori (le cose fuori sono in §5 del piano con il motivo).
- pr-count: nessun PR (commit e push su `claude/agenti` dopo ogni parte, regola del progetto).

REALITY: premise-table finding unverified=1, 2 affermazioni vecchie (M1) e 1 numero sbagliato (B1) docs/rtl-fpga/fase3/PROGETTO-fase3.md:25
REALITY: already-done pass nessun commit nuovo su fase3 dopo 1b7ba910 docs/rtl-fpga/fase3/PROGETTO-fase3.md:30
REALITY: surface-check pass --all-specialists, Verilator 5.054, firtool-1.165.0, installa-rocket.sh presenti docs/rtl-fpga/fase3/PROGETTO-fase3.md:65
REALITY: binding-decisions pass regole del coordinatore e decisione del giro 1 rispettate docs/rtl-fpga/fase3/PROGETTO-fase3.md:7
REALITY: numbers finding VCPL di oggi (M1), rapporto 12,9-42,8 (B1), P6 2,5 g (B2) docs/rtl-fpga/fase3/PROGETTO-fase3.md:42
REALITY: deferred-asks pass le esclusioni sono in §5 con il motivo docs/rtl-fpga/fase3/PROGETTO-fase3.md:104
REALITY: pr-count pass nessun PR, push dopo ogni parte docs/rtl-fpga/fase3/PROGETTO-fase3.md:83

**C. Rilievi dello Scope Challenge:** M1 e B2 (numeri e stime); disposizione: "da correggere nel piano", decisa da
Claude, da rivedere. Risultato: **scope accepted as-is**.

### 1. Architettura
- Confini: core RTL (nuovo) ↔ banco N4 (usato com'è) ↔ banco Verilator C++ ↔ copia v2 del modello C++ nello stesso
  processo ↔ compilatore della fase 2 usato da fuori (P2). Il confine più fragile è proprio questo ultimo: il piano
  dipende da `calendario._registri` (privato) e dall'uscita del convertitore, che un altro thread cambia (M1).
- Flusso:
```
FNX-IR (converti.py, N5 lo cambia) ──> compilatore fase 2 + _registri a due parti (P2) ──> .fnxp (isa 2, Rn)
                                                                                         │
                     ┌───────────────────────── caricamento con la porta dell'host (P3) ─┤
                     v                                                                   v
           core RTL in Verilator ── traccia degli effetti ──> confronto <── traccia ── copia v2 modello C++
                     │                (ordine: B3)                ^                     (ciclo calcolato)
                     └── stato letto dal simulatore a ogni Vcycle ┘ + con N1 ai Vcycle 0, 1, 2, ogni 1.000, ultimo
```
- Un guasto realistico per strada: convertitore cambiato a metà lavoro → VCPL diverso (M1, non gestito); modello v2
  sbagliato → revisione prima dell'uso (gestito); Rocket troppo lento → meno cicli dichiarati (gestito); due parti
  che non bastano → k più alto (gestito); porta URAM occupata → selettore a motore fermo (gestito).
- **Traccia di un passaggio (handoff):** il passaggio è "effetto → riga della traccia"; due attori che contano sullo
  stesso risultato: core RTL e copia del modello; conseguenza di un disaccordo: differenza finta, con il rischio di
  "correggere" il core. Oggetto seguito: un `SEND` emesso al ciclo 0 da core 0 (`motore.cpp` r. 508-509). Nel modello
  esce subito, al ciclo 0, senza h; nella copia v2 prende il ciclo t + L + h + 1 calcolato (piano r. 47-49); nel core
  esce al ciclo t + L + h. Quello che sopravvive: valore, core, registro, ciclo visibile; quello che manca: l'ordine
  (B3).
- **Due forme (design-twice):** forma A (piano): banco C++ con Verilator e modello C++ nello stesso processo, un solo
  padrone del confronto. Forma B: banco SystemVerilog che chiama il modello C++ con DPI a ogni ciclo
  (`import "DPI-C" function void effetto(int ciclo, int core, ...)`, corpo `not implemented`). A nasconde di più dietro
  una superficie più piccola (una funzione "corri un Vcycle e confronta"), B mette un confine DPI per ogni effetto.
  Scelta: A. Bandierine: n. 8 (lista tenuta a mano): il decodificatore RTL e `isa.csv`; la copre il fatto che le
  prove codificano i programmi da `isa.csv` con `isa.py` (un cambio della tabella fa fallire le prove). N. 5 (padrone
  diviso): due modelli dell'ISA (v1 in fase 2, v2 in fase 3): è voluto (richiesta del coordinatore) e il piano dice
  che il compilatore v2 vero è un lavoro a parte (r. 109). Nessuna bandierina da rilievo.
- Rilievi: M1 (sopra). Disposizioni: da correggere (deciso da Claude, da rivedere).

### 2. Qualità del codice
- Riuso: banco N4 com'è, ALU da `corsia.v`, `test_fuzz.py` come base, modelli copiati: giusto, senza astrazioni nuove.
- Buchi di errori e casi limite: B3 (ordine della traccia), B4 (O8 senza prova). Nessun altro.
- Diagrammi dei file toccati: nessuno (il codice non c'è).
- Disposizioni: da correggere (deciso da Claude, da rivedere).

### 3. Prove
Strumento: Python (prove della fase 2 con `python3 test/...`), C++ e Verilator 5.054.
```
[+] P1 copia v2 dei modelli         [+] regola v2 (pipeline < 1.792, SEND ≥ 1.792) + guasti   [+] prove v1 riscritte
[+] P2 programmi v2                 [GAP M1] VCPL "di oggi" senza FNX-IR e k fissati
[+] P3-P4 core                      [+] prove dirette per istruzione   [+] fuzz v2 a L 6, 8, 14   [GAP B3] ordine
[+] P4 stato a ogni Vcycle          [+] lettura diretta   [+] N1 ai Vcycle 0, 1, 2, ogni 1.000, ultimo
[+] P5 chip veri                    [+] PicoRV32 fino a "ok"   [+] Rocket piccolo 24.000 Vcycle
[+] P6 N1                           [+] lettura, scrittura, fotografia, comando a motore in corsa
[+] P7 guasti                       [+] per istruzione, rete, tempi, memoria, porta   [GAP B4] O8 senza prova
```
Buchi: 3 (M1, B3, B4). Piano delle prove: è quello del piano; in più servono la prova "VCPL con `_registri`
originale = VCPL a due parti, stesso FNX-IR" (M1) e una prova O8 o la riga in §5 (B4). Non persistito altrove.

### 4. Prestazioni
Lettura con N1 ogni 1.000 Vcycle: 11,7% (PicoRV32) e 44,9% (Rocket piccolo) della corsa con una porta per FPGA
(`conti2.py`); B1. Lettura diretta a ogni Vcycle: 73.728 parole per Vcycle su PicoRV32, confronto in memoria, non
misurato (il core non c'è). Traccia: in memoria, nessun file (r. 44-45). Nessun altro rilievo.

### Voce esterna
Codex non è installato; la seconda opinione la fa a parte un'altra istanza di Claude con solo i file e la domanda.
Qui: unavailable.

### Decisioni finali
Tutte le correzioni proposte sono "da fare nel piano", deciso da Claude, da rivedere. Nessuna rientra nei casi 1-5
di "Autorizzazione" di `CLAUDE.md` (nessuna spesa, niente di irreversibile).

## Registro delle decisioni

| Id | Scelta | Raccomandazione | Stato |
| --- | --- | --- | --- |
| S1 | struttura del lavoro | disposizione originale | deciso da Claude, da rivedere |
| D1 (M1) | punto fisso dei numeri di P2/P5 | FNX-IR e k fissati, confronto VCPL nello stesso processo | deciso da Claude, da rivedere |
| D2 (B1) | numero della lettura con N1 | 116-385× (una porta), 12-29× (per core); dire quale | deciso da Claude, da rivedere |
| D3 (B2) | stime P3/P6 | P3 5-6 g, P6 1,5-2 g | deciso da Claude, da rivedere |
| D4 (B3) | ordine della traccia | (ciclo visibile, core, tipo, registro/indirizzo) | deciso da Claude, da rivedere |
| D5 (B4) | O8 nel core | prova in P4 + guasto in P7, o riga in §5 | deciso da Claude, da rivedere |

## Cosa NON è in scopo (considerato e lasciato fuori)
- Sintesi, shell F2, DMA, kit AWS (fase 3 a pagamento, §5 del piano).
- Regola `isa` = 3 e compilatore v2 vero (§5).
- Porta che legge i core in parallelo come lavoro in più: basta dire quale forma si fa (B1).

## Cosa esiste già (riuso)
Banco N4 (`rf_diviso_rete256_lutram.v`), ALU di `corsia.v` (r. 162-187), modelli e prove della fase 2, `test_fuzz.py`,
banchi di PicoRV32 e Rocket della fase 1 e 2, `installa.sh` e `installa-rocket.sh`, `verilator-veloce/`. Il piano li
usa tutti (§1).

## Modi di guasto
| Strada | Guasto | Il piano lo gestisce? | Buco critico? |
| --- | --- | --- | --- |
| P2 | convertitore cambiato da N5 → VCPL diverso | no (M1) | no |
| P1 | modello v2 sbagliato usato come riferimento | sì (revisione prima dell'uso) | no |
| P4 | righe in ordine diverso → differenze finte | no (B3) | no |
| P4 | programma a caso non valido dopo il Vcycle 0 | sì (il modo veloce controlla i dati, `motore.cpp` r. 7-10) | no |
| P5 | Verilator lento | sì (meno cicli, più thread) | no |
| P6 | URAM senza porta libera | sì (selettore a motore fermo) | no |
Buchi critici: 0.

## Lavoro in parallelo
P1-P2 (modelli e programmi) e P3 (RTL) toccano file diversi e si incontrano in P4: 2 corsie possibili, ma il piano
le fa in fila per la regola "revisione prima della parte dopo". Corsie: 2, 0 in parallelo / 9 in fila (scelta del
piano, non un rilievo).

## Compiti
- [ ] M1: fissare FNX-IR (sha256), commit del convertitore e k per PicoRV32 e Rocket piccolo; prova "VCPL uguale con
  e senza `_registri` a due parti" nello stesso processo; numeri di §1 con data e commit.
- [ ] B1: rapporto 116-385× / 12-29× e forma della porta.
- [ ] B2: stime di P3 e P6, totale.
- [ ] B3: ordine della traccia.
- [ ] B4: prova di O8 o riga in §5.

## Decisioni non risolte
Nessuna domanda rimasta aperta; le scelte D1-D5 e S1 sono "decise da Claude, da rivedere".

## Riepilogo
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe scritte (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=1 verdict=complete`), 1 premessa non verificata (Rocket di oggi)
- Architecture Review: 1 issue found (M1)
- Code Quality Review: 2 issues found (B3, B4)
- Test Review: diagramma fatto, 3 buchi (M1, B3, B4; gli stessi)
- Performance Review: 1 issue found (B1)
- NOT in scope: scritto
- What already exists: scritto
- TODOS.md updates: nessuno (il file non c'è)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (non installato; seconda opinione a parte)
- Parallelization: 2 corsie, 0 in parallelo / 9 in fila
- Lake Score: N/A (nessuna domanda con punteggio di completezza)
- B2 è un rilievo dello Scope Challenge (stime), contato a parte.

Conto dei rilievi del giro 2: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 4**. Esito: **PULITO** (zero critici e zero alti
provati). M1 e i bassi vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.

## Rilievi tolti (sotto la soglia di prova)
- La lista dei parametri controllati dal banco (r. 52) non ha P e F: un programma più lungo della memoria del
  programma si ferma comunque al caricamento; non è un errore serio.
- Riferimento a `corsia.v` r. 160-185 invece di 162-187: due righe di scarto.
- Revisioni dopo ogni parte (r. 81-83) non contate nella stima (P8 2,5 g): è un giudizio, non si prova.
- P5 con il banco di PicoRV32 in Python (`BancoPico`) dentro un banco C++: il piano B di P4 (Python con `ctypes`)
  lo copre; non provato che sia un problema.

## Appendice: prove e comandi
```
$ /home/claude/strumenti/venv/bin/python /tmp/rev-f3-eng2/vcpl_pico.py
sha256 FNX-IR 42c73f1085104117
operazioni FNX-IR 1991
k richiesto None -> k 8 vcpl 587 W 16384
k richiesto 4 -> k 4 vcpl 638 W 16384
$ /home/claude/strumenti/venv/bin/python /tmp/rev-f3-eng2/vcpl2.py      (compila_fpga con F = 1)
compila_fpga F=1: vcpl 638
k auto: 8 vcpl 587
$ git log --since=2026-12-17 --format='%h %ad' -- lab/rtl-fpga/fase1/fnxir lab/rtl-fpga/fase2/compilatore
  14 commit di N5 su fase1/fnxir/converti.py (18/12 14:19 ... 21/12 10:33); sul codice del compilatore l'ultimo è
  9407c5bf (17/12 19:17), poi solo prove (d033cf67, 924dc4a9)
$ python3 -I /tmp/rev-f3-eng2/conti2.py
pico k4: solo registri, una porta 12.9x | tutto lo stato, una porta 116.1x | tutto lo stato, una porta per core 29.0x
rocket k32: solo registri, una porta 42.8x | tutto lo stato, una porta 385.3x | tutto lo stato, una porta per core 12.0x
pico k4 (secondo modo): 116.1x ; con N1 ogni 1.000 Vcycle: 11.7% della corsa (una porta)
rocket k32 (secondo modo): 385.3x ; con N1 ogni 1.000 Vcycle: 44.9% della corsa (una porta)
N1 intero [2.5, 4.0] | senza la porta (nata in P3) [1.5, 2.0]
secondo modo, minimo senza porta: 1.5
17.0 17.0
$ awk ... → pico tutto una porta 116.1, rocket 385.3
$ find /home/claude/strumenti -maxdepth 4 -name '*.fir'      → vuoto (Rocket non rimisurato)
$ /home/claude/strumenti/inst/bin/verilator --version         → Verilator 5.054 2026-11-01 rev v5.054
$ firtool --version (con ambiente.sh)                          → CIRCT firtool-1.165.0
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (`/codex` in plan-eng-review) | Independent 2nd opinion | 2 | unavailable | codex non installato; seconda opinione fatta a parte da un'altra istanza di Claude |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN | 4 issues, 0 critical gaps (più B2 dello Scope Challenge) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); la seconda opinione esterna è un'altra
  istanza di Claude, fuori da questo rapporto.
- **VERDICT:** nessuna revisione CLEAR — eng review required (giro 2: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO; PULITO
  per la regola del progetto, ma il medio e i bassi sono aperti).

NO UNRESOLVED DECISIONS

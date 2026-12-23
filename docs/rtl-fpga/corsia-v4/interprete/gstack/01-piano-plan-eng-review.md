# Giro 1, gstack: `plan-eng-review` sul piano dell'interprete con la corsia (C3), 23/12/2026

**Cosa vendiamo e a chi** (`PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

| Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- |
| 0 | 1 | 5 | 2 | **NON PULITO** |

**In breve:** il piano è fattibile e le scelte reggono. Vanno corrette le prove: P1, P3 e P4, scritte così, non possono passare nemmeno con un interprete giusto. P2 quasi non prova i riporti, e la scelta 6 non ha nessuna prova.

**Come:** skill gstack 1.113.3.0 (`96a8f60`), tutte le sezioni. Saltati: telemetria, aggiornamenti, scritture fuori dal repo, web, voce esterna (la fa un altro revisore). Ai punti di scelta ho preso la raccomandazione: "deciso da Claude, da rivedere".
Le mie prove girano sul codice di oggi (commit `1928850c`); i programmi sono in `/tmp/c3-gstack-piano/`, non salvati nel repo. L'interprete v5 non esiste ancora: dove serve uso quello della v4, senza corsia e con le zone doppie a 0.

## Alto

### A1. P4: "rifiuta se e solo se" è falso anche con un codice giusto (`PIANO.md` r. 42 e r. 30)
Due cause, tutte e due provate.

**1. I due modi non controllano le stesse regole.** `corsia_isa.controlla` fa K1-K12. L'interprete, mentre gira, controlla anche le regole della v4: temporanei, copie uguali, fili del toro, indirizzi di memoria. Il contratto lo dice (§9: "Non fa quelli già scritti per la v4").
- Prova (`p4.py`): programmi di `genera_v4` con V = 1, accettati da `controlla`, rotti in un punto come dice P4. 1.315 programmi rotti: **288 (22 %) passano `controlla` ma l'interprete li ferma.**
- Motivi: 183 "legge un registro non scritto in questo Vcycle", 61 copia o lotto di stato diverso, 29 uscita diversa, 13 indirizzo fuori dalla memoria, 2 scontro su un filo del toro. Nessuno è una regola K4-K12.
- Mettendo davanti anche i controlli statici della v4 ne restano 203. La regola dei temporanei la v4 la guarda solo mentre gira.

**2. Una pausa può nascondere uno scontro.** Lo dice anche `ISA-v4.md` r. 191-193. P4 non dice di girare senza pause.
- Prova (`pausa.py`, toro 4 × 3): `SEND` dal core 0 all'11 al ciclo 0 e dall'11 a sé stesso al ciclo 5, arrivano insieme; un ingresso con scadenza 3. Il controllo statico risponde sempre K8. L'interprete trova lo scontro con ritardo 1, 2 e 5; con ritardo 20 e 60 fa 20 Vcycle senza vedere niente.

**Perché alto:** P4 regge la scelta 3. Se fallisce con un codice giusto, il piano B della 3 manda a correggere il contratto o `corsia_isa.py`, che sono giusti.

**Correzione:** P4 confronta **per numero di controllo**. L'interprete, in questa prova, segna ogni violazione con il suo K invece di fermarsi alla prima; si confronta solo se c'è almeno una violazione K4-K12. Quelle solo della v4 si contano a parte e si stampano. P4 gira a clock fermo (`a_clock_fermo` di `prove_v4.py`): provato, così lo scontro si vede con tutti e 5 i ritardi.

## Medi

### M1. P1: i 20 programmi di C1 non possono girare nell'interprete così come sono (`PIANO.md` r. 39)
C1 dava a `corsia.v` gli arrivi già pronti: i programmi dei core normali servivano solo per la codifica. Prova (`p1.py`):
- **20 su 20 rifiutati da K10.** 3.359 letture di riporto su 3.741 non vengono da una somma. C1 lo sapeva: `prove.py` r. 148 li controlla con `senza=(10,)`.
- **977 dei 1.920 valori iniziali hanno il riporto a 1** (`prova_corsia.py` r. 114). Nel file del programma il riporto iniziale è sempre 0 (contratto §7).
- **In tutti e 20 i programmi un core dovrebbe mandare due valori diversi dallo stesso registro:** 376 casi. `prove.py` r. 111 sceglie il registro `a` a caso, senza guardare il valore che arriva.

**Correzione:** scrivere in P1 le tre cose da adattare: K10 spento nei due modi solo qui (resta acceso in P2-P4), riporti iniziali messi a mano, un registro costante diverso per ogni `SEND` dei core normali. Verilator non va rilanciato: `corsia.v` non vede `a`.

### M2. P2: con i circuiti di `genera_v4` i riporti quasi non si provano (`PIANO.md` r. 20 e r. 40)
Il piano usa `genera_v4.py` "senza cambiarlo". I suoi circuiti prendono il riporto da un valore qualunque, e nell'ISA 5 K10 lo vieta. Prova (`k10.py`, `k10b.py`, 400 semi, V = 1):
- 506 istruzioni che leggono un riporto, solo **36** lo prendono da una somma;
- 373 programmi compilati, **154 rifiutati da K10**;
- dei 219 accettati solo **8** leggono un riporto, e in 7 il riporto vale 1 almeno una volta.

Buttando i rifiutati, P2 può dire "300 programmi, 0 differenze" con una decina di programmi che provano i riporti. `PIANO-v4.md`, voce C4, chiede invece valori che fanno nascere il riporto.

**Correzione:** `genera_v5.py` fa circuiti suoi, con catene vere (`ADD`/`SUB`, poi `ADDC`/`SUBB`, poi `GETC`), e riusa da fuori solo `Interprete`. P2 fallisce se non raggiunge dei minimi, come fa `prova_caso` nella v4. Proposta: almeno 100 programmi con una catena nella corsia, 50 con riporto 1, 50 con `XSEND` della corsia, 50 con stato nella corsia, 100 con `SEND` nei due versi.

### M3. La scelta 6 non ha nessuna prova (`PIANO.md` r. 33)
La scelta 6 promette i limiti di `carica4.py` per `isa` = 5, con il valore della corsia in coda a s + Lf. Nelle prove P1-P8 (r. 39-46) non compare. P8 toglie "ogni regola nuova dell'interprete": P1-P6 non guardano i limiti, quindi non vedrebbero il guasto.
- Conta davvero (`code.py`, con `_riempimento` di `carica4.py`, L 14, Lf 4): un core e la corsia mandano un `XSEND` per ciclo ciascuno, per 1.010 cicli. Contando s + L il picco è **508** e il programma è ammesso; contando s + Lf è **513** e va rifiutato (limite 512).

**Correzione:** una prova in più, "limiti": per ogni limite un programma che lo tocca (passa) e uno che lo supera di 1 (rifiutato), e il caso qui sopra. I guasti dei limiti entrano in P8.

### M4. P3: 6 degli 87 guasti non possono dare lo stesso numero dal caricamento vero (`PIANO.md` r. 41)
Prova (`p3.py`): ho fatto passare i guasti di programma da `scrivi_corsie`, `leggi_corsie` e `controlla`.
- **1 cambia numero:** sette posti (`prove.py` r. 290). C1 aspetta K1; dal file risponde prima K13 (`corsia_isa.py` r. 145).
- **1 non arriva a K1:** `isa` = 4 (`prove.py` r. 286). Per la r. 16 del piano quel programma va a `modello_v4.py`.
- **4 non passano da nessun file:** sono quelli del registro 21, che si legge dal circuito.

**Correzione:** scrivere "81 dei file più 4 del registro 21, chiamati a parte", con i due casi speciali: sette posti = K13; `isa` = 4 con la voce `corsie` = rifiutato con K1. Scrivere anche l'ordine: prima K13, poi K1-K12, poi i controlli della v4.

### M5. Scelte 1 e 2: il piano non elenca i punti da cambiare, e uno sbaglia in silenzio (`PIANO.md` r. 28-29)
"Funzionano già per nome" è vero per lettura, deposito e fotografia. Non lo è per il resto. Prova (`veleno.py`: corsia messa nel modello come core NX · NY con 4.096 registri):

| Punto di `modello_v4.py` | Cosa succede |
| --- | --- |
| `avvelena`, r. 860-862 | senza memoria dà `IndexError`. Corretto quello, avvelena 2.048 registri su 2.048 negli arrivi e **0 su 2.048 nei posti**, dove stanno i temporanei della corsia: P2 direbbe "veleno passato" senza provarlo |
| `_nome_posti`, r. 196 | rifiuta ogni registro da 2.048 in su |
| `strada`, r. 266 | verso il core NX · NY **non finisce mai** |
| `prog`, r. 162 e 498 | tiene una sola istruzione per ciclo: la corsia ne ha 8 |
| `_leggi`, r. 85 e 154; `_statico`, r. 220-221 | `isa` = 4 fisso, parole da 64 bit, `SEND` verso la corsia rifiutato |

**Correzione:** mettere questa tabella nel piano e dire come si entra: sottoclassi, o testo cambiato in memoria con il controllo "trovato una volta sola", come in `guasti_v4.py`. In P2, un controllo che il veleno tocchi tutti i 16 banchi.

## Bassi

### B1. P7: non è detto da dove viene il programma grande (`PIANO.md` r. 45 e r. 13)
Il generatore è dichiarato per "poche decine di operazioni", il Rocket piccolo ne ha 14.252 (`contratti/ISA.md` r. 27) e C2 non c'è ancora.
- Si può fare lo stesso (`p7.py`): `genera_v4` su un circuito finto da 14.252 nodi, 64 core, compila in 33 s e dà 22.470 istruzioni; l'interprete v4 fa un Vcycle in 0,64 s. Quindi 200 cicli in circa 2 minuti (STIMATO), molto sotto i 30.
- **Correzione:** scrivere "circuito finto da circa 14.000 operazioni fatto da `genera_v5`".

### B2. P4 non dimostra che i due modi "sono giusti tutti e due" (`PIANO.md` r. 30)
Dimostra che sono d'accordo. Il collegamento fra corsia e core non è nel Verilog, e i ritardi t + 19 e t + 9 "sono una regola, non una misura" (`CORSIA-v4.md` r. 22). Se la regola fosse letta male in tutti e due, P4 passerebbe.
- **Correzione:** "sono d'accordo fra loro; il confronto con il circuito lo fa C7". Aggiungere due casi fatti a mano con i cicli del §5: lettura a t + 19 e t + 9 accettata, un ciclo prima rifiutata.

## Cosa ho controllato ed è giusto
- `modello_v4.py` ha 866 righe; 87 guasti, 26.196 scritture e 0 differenze ci sono in `risultati.txt`; la somma delle ore fa 3,2.
- Scelte 4, 5 e 7: coerenti con i §5 e §6 del contratto. Python basta per 200 cicli (B1).
- Tempi: 20 circuiti per 2 voli qui in 5,8 s, contro i 3,4 s del piano. P2 resta nell'ordine del minuto.
- Nessun interprete per `isa` = 5 nel repo: non si rifà niente di già fatto.

## Uscite della skill
**Portata:** accettata com'è (4 programmi nuovi, sotto la soglia di 8 file). **Fuori:** C2, C5, C7, V = 2, modello C++: rimandati dal piano, giusto così.

**Due forme (scelta 1):** estendere da fuori, oppure copiare le 866 righe. Raccomando la prima, con la tabella di M5: una sola fonte per lotti, pause e host.

```
json + fnxp.bin + fnxc.bin
   -> leggi_corsie (K13) -> controlla (K1-K12) -> controlli v4 -> limiti carica4
        [P3: M4]              [P3, P4: A1]         [prove v4]      [NESSUNA PROVA: M3]
   -> interprete: core normali + corsia (8 posti) -> pausa -> lotti -> host
        [P1: M1]   [P2: M2]                        [P5]            [P2, P6; veleno: M5]
```

**Copertura:** 9 strade; 4 coperte bene (controlli v4, pausa, nomi, lotti e host), 4 con la prova da correggere (M1, M2, M4, A1), 1 senza prova (M3).

| Se va storto | Chi se ne accorge oggi | In silenzio? |
| --- | --- | --- |
| riporto sbagliato nella corsia | P2, forse: pochi casi (M2) | in parte |
| coda contata a s + L | nessuno (M3) | sì: un programma troppo grande passa e si vede solo in C7 |
| temporaneo della corsia vivo fra due Vcycle | l'interprete mentre gira; il veleno no (M5) | no |
| due arrivi insieme | P4 e P5 | no, dopo A1 |

**In parallelo:** no, un modulo solo, si fa in fila. **TODOS.md:** nessuno.

**Lavori, prima di scrivere codice** (circa 20 minuti in tutto, STIMATO; decisi da Claude, da rivedere):
- [ ] T1 (P1) riscrivere P4: confronto per numero, a clock fermo (A1)
- [ ] T2 (P1) riscrivere P1 con i tre adattamenti (M1)
- [ ] T3 (P1) circuiti con catene vere e minimi in P2 (M2)
- [ ] T4 (P1) prova dei limiti e suoi guasti in P8 (M3)
- [ ] T5 (P2) P3: 81 + 4, due casi speciali, ordine dei controlli (M4)
- [ ] T6 (P2) tabella dei punti da cambiare e veleno su 16 banchi (M5)
- [ ] T7 (P3) frasi di P7 e della scelta 3 (B1, B2)

**Righe di realtà**
- REALITY: premise-table finding "sono giusti tutti e due" non è dimostrato, unverified=1 docs/rtl-fpga/corsia-v4/interprete/PIANO.md:30
- REALITY: already-done pass nessun interprete isa 5 nel repo, isa 4 fisso lab/rtl-fpga/isa-v4/modello_v4.py:85
- REALITY: surface-check finding il modello v4 non accetta registri oltre R lab/rtl-fpga/isa-v4/modello_v4.py:196
- REALITY: binding-decisions pass 8 posti, Lf 4, catene intere, solo C3 docs/rtl-fpga/corsia-v4/CORSIA-v4.md:30
- REALITY: numbers finding 81 guasti e non 87 danno lo stesso numero dai file docs/rtl-fpga/corsia-v4/prova/prove.py:290
- REALITY: deferred-asks pass X, host e tabelle restano a C7 docs/rtl-fpga/corsia-v4/interprete/PIANO.md:33
- REALITY: pr-count pass nessuna PR, un lavoro solo docs/rtl-fpga/corsia-v4/interprete/PIANO.md:14

**Riepilogo:** architettura 1 (M5); qualità del codice 0; prove 7 (A1, M1-M4, B1, B2); velocità 0. Buchi critici 0: la coda sbagliata (M3) è in silenzio qui, ma il programma non esce prima di C7. Registro delle revisioni di gstack: non scritto (sta fuori dal repo).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Portata e strategia | 0 | — | — |
| Outside Review | altro revisore | Secondo parere | 0 | skipped | la fa un altro revisore |
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN (non salvato nel registro) | 0 critici, 1 alto, 5 medi, 2 bassi |
| Design Review | `/plan-design-review` | Interfaccia | 0 | — | — |
| DX Review | `/plan-devex-review` | Chi sviluppa | 0 | — | — |

- **OUTSIDE COVERAGE:** saltata qui, per richiesta.
- **VERDICT:** NON PULITO, serve un altro giro dopo le correzioni (eng review required).

NO UNRESOLVED DECISIONS

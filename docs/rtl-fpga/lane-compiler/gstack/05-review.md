Esito: PULITO. 0 / 0 / 1 / 4

# gstack review completa, giro 3 del codice, su `lab/rtl-fpga/lane-compiler/` (24/12/2026)

Voti: critici / alti / medi / bassi. "Pulito" secondo la regola del progetto: zero critici e zero alti. Il medio va corretto o motivato, e la correzione va riletta.
Skill `review` con tutti gli specialisti, applicati da me uno dopo l'altro (compito: nessun altro agente). Gli script di gstack non sono stati usati: niente telemetria, niente registro, niente `gstack-gate-diff`.
Prove mie in `/tmp/rv3a/`. MISURATO = programma eseguito; LETTO = solo file e riga.

**Risposta alla domanda**
- **Scrive un programma che calcola una cosa diversa dal chip?** Non ho trovato nessun caso.
- **Dice giusto un programma sbagliato?** Non ho trovato nessun caso, con i due controlli insieme.
- **Rifiuta un chip che potrebbe compilare?** **Sì, ancora in un caso** (rilievo 1): il ripiego nuovo guarda i registri e la lunghezza, non i limiti del core costruito.

## Cosa ho verificato (MISURATO, salvo dove è scritto LETTO)
- **Letti:** tutte le differenze dal giro 2 e tutto il codice; piano, bozza, i due rapporti del giro 2, `carica4.py` fino alla raccolta. Di `tests.py` ho letto quasi tutto. CORSIA-v4 non l'ho riletto; di ISA-v4 solo le righe sul VCPL.
- **`tests.py`:** 36 su 36. **`sources.py check`:** 71 file uguali. `git status`: di nuovo ci sono solo le due cartelle, HEAD 3e218e8e.
- **P1** 40 circuiti, **P2** 120, **P5** 40, tutti da 920.000: 0 falliti.
- **Chip a caso di altri due generatori** (`fuzz3.py`, semi 50.000-50.149, con e senza corsia): 300 programmi, 0 diversi, 0 rifiutati. Il ripiego nuovo qui non scatta mai: lo provano i casi scelti qui sotto.
- **Programmi rovinati** (`spoil3.py`): 57 programmi, 2.200 guasti, 391 accettati ed eseguiti, 0 sbagliati.
- **I due chip ricompilati con il codice di adesso** (`recompile3.py`; Rocket solo con il seme 3): gli stessi tre file di `/tmp/work`, byte per byte. Quindi le uscite di P7 riguardano ancora il programma di oggi.
- **`equal_changes.txt`, `schedule.cpp`:** i 39 cambi dichiarati uguali contro l'originale su 2.283 grafi (291 bloccati): nessuna differenza. I motivi delle altre voci li ho letti: nessuno falso.
- **P4 in corso** (solo letta): i 405 cambi del C++ sono finiti, 0 sfuggiti; i 20 guasti a mano risultano visti (ma vedi il rilievo 3).
- **Bozza, tabella del §1:** VCPL, semi e istruzioni uguali ai rapporti in `/tmp/work`; cicli, registri, bit e riporti uguali a `/tmp/p7-*.txt`.
- **Tempo per dire di no:** Rocket, se non sta nessun calendario: 40 calendari, 46 secondi. Accettabile.

## Cosa NON ho verificato
- P7 e P8 non li ho rifatti; P3 e P6 dell'autore non li ho rilanciati.
- P4 sui file Python: la corsa era a 95 cambi quando ho guardato. Non do un giudizio sul suo esito.
- I numeri fra @ nella bozza. Più di una FPGA, lr10, sintesi, circuito vero.

## Rilievi del giro 2, uno per uno
| Rilievo | Stato |
| --- | --- |
| `04` 1, `04b` B3: motivi falsi in `equal_changes.txt` | **Risolto.** Le voci sono tolte; `ready_at(n, 1)` ora è visto da P1 (`/tmp/m7.jsonl`); `quick()` pretende che il guasto di P5 succeda |
| `04` 2, `04b` B5: C++ mai cambiato, processi uccisi contati come visti | **Risolto.** 405 cambi. Restano fuori `&=` (r. 171) e `issued.clear()` (r. 110): provati a mano, visti (`hand.py`). Un processo ucciso si rifà. La scadenza degli ingressi ora la guarda P2 |
| `04` 3: catena critica non confrontata | **Risolto.** Righe 172, 207 e 210: tutti i cambi visti |
| `04` 4, `04b` B4: 1.272 e 1.226, e "si ferma" | **Risolto** nel testo |
| `04` 5: calendario con più FPGA | **Risolto** nel testo |
| `04` 6: `prova_corsia.py` in `sources.txt` | **Risolto** |
| `04` 7: una libreria per ogni cambio | **Risolto.** 0 file nuovi nella cartella comune da quando è partita la corsa |
| `04b` M1: seme buttato quando i registri non bastano | **A metà.** I due chip della prova ora si compilano: `copies.fnx` 11.065 cicli, `net.fnx` 2.007. Manca lo stesso ripiego per i limiti del core costruito: rilievo 1 |
| `04b` B1: una catena lunga riempie due posti | **A metà.** `long.fnx` ora si compila, ma più lento, e il limite non è scritto: rilievo 4 |
| `04b` B2: attesa oltre 65.535 cicli | **Risolto.** `168157 cycles, more than the 65535 of a program`, uscita 1 |

## Rilievi nuovi

### 1. MEDIO. Se il programma non entra nel core costruito, il seme si butta senza provare gli altri calendari (MISURATO)
- **Dove:** `compile_lane.py` r. 129-139 e r. 147-152. Il ripiego (`from_best`) prova solo `finish`: registri, banchi e parole. I limiti del core (`modello_v5.Limiti`) si guardano dopo, in `check`, su un calendario solo per seme. Se dicono di no il seme è perso.
- **Perché conta:** uno di quei limiti dipende dal VCPL. La raccolta delle uscite deve stare in un Vcycle. La corsia accorcia il Vcycle, quindi è proprio la corsia a far uscire dal limite.
- **Prova** (`lim.py 200 20 2 2`, poi la riga di comando su `/tmp/rv3a/lim.fnx`): 200 registri e 200 uscite da 16 bit, 400 istruzioni, `--torus 2x2 --seeds 1 2 3`.
  - Con la corsia: `no seed fits: seed 1: too big for the core we built: FPGA 0: 154 passi di raccolta in un periodo di 147 cicli`, e così gli altri due semi. Uscita 1.
  - Con `--no-lane`: uscita 0, VCPL 214.
  - Con il ripiego fino in fondo (`limfix.py`, seme 1): 147, 125 e 122 cicli non entrano, **133 cicli con 197 istruzioni nella corsia entra**, ed è uguale all'interprete.
- **Effetto:** un chip buono rifiutato con le opzioni normali. Se passa solo un altro seme, esce un programma più lungo del possibile. Mai un programma sbagliato. PicoRV32 e Rocket piccolo non ci arrivano.
- **Correzione:** nel ciclo di r. 129, dopo `finish`, chiamare anche `check` e trattare il suo `CompileError` come "non sta". Costa un controllo per seme invece di uno in tutto. Se è troppo, basta `Limiti` nel ciclo. Aggiungere questo chip a `tests.py`, e il caso in `RULES`: oggi `test_too_big_for_the_built_core` usa un controllo finto che passa al seme dopo.

### 2. BASSO. "`--no-lane` con la stessa priorità corretta" è una regola del piano che nessuna prova guarda (MISURATO)
- **Dove:** `search.py` r. 66; piano §3 punto 8; `mutations.py` r. 4 ("one hand-made fault for each rule of the plan").
- **Prova** (`byhand.py`): `self.o.rounds` → `self.o.step_rounds` in `without_lane` passa tutto `quick()`: **sfugge**. Non è un cambio uguale: su 1.448 circuiti a caso il VCPL senza corsia cambia in 13 (seme 7: 338 e 342, `r2.py`). P4 non lo dirà mai, perché non è in `RULES` e la riga non ha niente che si cambi in automatico.
- **Effetto oggi:** nessuno. Sui due chip 0, 2 o 10 correzioni danno gli stessi 708 e 1.226 (`rounds.py`). Ma è il numero con cui si misura il guadagno della corsia.
- **Correzione:** un test che `without_lane` usi `rounds` (per esempio il seme 7), e una riga in `RULES`. Oppure scrivere in `mutations.py` quali regole del §3 hanno il caso a mano e quali no.

### 3. BASSO. Il guasto a mano "chi legge nel ciclo di una riscrittura vede il valore vecchio" conta come visto solo perché il C non si compila (MISURATO)
- **Dove:** `mutations.py` r. 148. `writes + reads` mette le scritture prima delle variabili che usano.
- **Prova** (`rule9.py`): `error: 't0' undeclared`; in `/tmp/m7.jsonl` è "visto" con `CalledProcessError` di `gcc`. Quindi quel caso non prova la regola. La regola però è coperta: con un guasto che si compila, letture e scritture alternate, `p6_by_hand` dice `12 instead of 7`.
- **Stesso difetto:** altri due "visti" sono errori del compilatore C++ (`schedule.cpp` r. 71 e 95).
- **Correzione:** usare un guasto che si compila sempre: a r. 102 `self.program[i][0] == t and not reads`, cioè un'istruzione alla volta (`rule9b.py`: visto, con valori sbagliati). E contare a parte i cambi che non si compilano.

### 4. BASSO. Una catena lunga usa ancora solo due posti della corsia, e il limite non è scritto (MISURATO)
- **Dove:** `schedule.cpp` r. 130: il posto si sceglie solo dai registri vivi. È il rilievo B1 del giro 2: né corretto né dichiarato, mentre il piano (§7, riga 4) dice "corretti tutti".
- **Prova:** `long.fnx`, 5.000 istruzioni in fila, `--torus 2x1`: `a program of 5000 words, more than the 4096 of a core`, poi il ripiego dà 32.561 cicli. Con i posti a turno il giro 2 aveva misurato 20.047 cicli, tutti e 5.000 nella corsia.
- **Correzione:** una riga fra i limiti in `RISULTATI.md`, oppure a parità di registri vivi il posto con meno parole (cambia anche il riferimento di P1).

### 5. BASSO. "Con la corsia più lungo solo su circuiti minuscoli" e "vince il programma più corto che sta" non sono veri (MISURATO)
- **Dove:** piano §3 punto 8; `compile_lane.py` r. 6.
- **Prova** (`lim.py 400 30 4 4`): 400 registri, 800 istruzioni, 16 core. Con la corsia il compilatore scrive 139 cicli, e quello senza corsia, già pronto e buono, ne ha 114. Con 300 registri: 117 e 90. L'avviso nel rapporto c'è.
- **Correzione:** scrivere "su chip con catene corte e molte uscite", e a r. 6 "the shortest program with the lane". Oppure tenere quello senza corsia quando è più corto: è una scelta, perché cambia il piano.

**Consigli, non contati:** nessuno.

## Piano contro codice
| Punto | Stato |
| --- | --- |
| §3 passi 0-9 | FATTO; passo 6 con il limite del rilievo 1 |
| P1, P2, P3, P5, P6 | FATTO nel codice; numeri finali non ancora scritti |
| P4 | A METÀ: corsa in corso, rilievi 2 e 3 |
| P7, P8 | FATTO nel codice; non rifatti qui |
| Fuori dal piano | niente |

## Specialisti
| Specialista | Esito |
| --- | --- |
| api-contract | rilievo 1 (rifiuto con uscita 1 di un chip valido); formato e codici di uscita come scritto |
| cross-cutting | nessun danno che non si annulla, niente rete, niente spese |
| data-migration | non applicabile |
| maintainability | rilievi 4 e 5 (testi) |
| performance | nessun rilievo: 40 calendari al massimo visti, 46 s sul Rocket |
| reliability | rilievo 1 |
| security | nessun rilievo: niente `shell=True`, niente segreti; cartella delle librerie controllata |
| simplification | nessun rilievo |
| state-machines | non applicabile |
| targeted | "gate": rilievo 3. Soldi, accessi, segreti: niente |
| testing | rilievi 1 e 2 (manca il test) |
| testing-reliability | rilievo 3: un guasto che non si compila non prova niente |

## Pre-Landing Review
PR type: application

Pre-Landing Review: 5 issues (0 critical, 5 informational)

- [INFORMATIONAL] (10/10) `compile_lane.py:129` - il ripiego non guarda i limiti del core costruito
- [INFORMATIONAL] (10/10) `search.py:66` - le correzioni di `--no-lane` non le guarda nessuna prova
- [INFORMATIONAL] (10/10) `mutations.py:148` - il guasto della regola 9 non si compila
- [INFORMATIONAL] (9/10) `schedule.cpp:130` - due posti soli per una catena lunga, limite non scritto
- [INFORMATIONAL] (9/10) `compile_lane.py:6`, `PIANO.md` §3 punto 8 - "minuscoli" e "the shortest" non veri

**AUTO-FIXED:** niente, revisione in sola lettura.
**NEEDS INPUT:** niente di bloccante.
**Gate edits:** `gstack-gate-diff` non usato, letto a mano. Le voci nuove di `equal_changes.txt` reggono (39 cambi su 2.283 grafi).
**Voce esterna:** non lanciata da qui (compito: nessun altro agente).
**VERDICT:** pulito, zero critici e zero alti. Prima di chiudere: il ripiego anche per i limiti del core costruito, con il suo test, e i due casi di P4.

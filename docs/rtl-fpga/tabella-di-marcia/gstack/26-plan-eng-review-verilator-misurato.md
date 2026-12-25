# 26. plan-eng-review: tabella di marcia con Verilator misurato (25/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 4 medi, 2 bassi. I numeri principali sono giusti: 19,96 e 109,8 kHz, 3,2-3,4 volte. I 9 lavori chiamati chiusi lo sono, con l'ultimo giro pulito. I medi sono conti di clock ancora sbagliati o rimasti sui 9,27 kHz. Nessuno cambia la conclusione "oggi sulla carta il 5,5× non c'è": la rendono più netta.

## Cosa ha verificato / cosa NON ha verificato
- **Rifatto:** `clock55.py` e `.awk`, `uvm55.py` e `.awk`, `speed_synthesis.py`, `supply.py`: uscite uguali ai file salvati. In una copia fuori dal ramo: `compare_speed.sh` (46 righe uguali) e `compare_c8a.sh` (82 uguali), quindi la riga di avviso nuova non rompe niente. Poi gli stessi numeri con un programma mio, senza riusare i loro.
- **Letto:** tutto il `git diff`, i documenti cambiati (di `PIANO-v4.md` le sezioni 1-2 e le righe su clock, soglie e kHz), `RISULTATI-MISURA.md`, i documenti di chiusura dei 9 lavori, i log GitHub di Ara e MemPool (corsa 51754433742).
- **NON verificato:** l'articolo di Parendi; le durate; clock e taglia veri. Le prove dei 9 lavori non sono state rifatte: ho letto stato e tabelle delle revisioni.
- **Skill:** `plan-eng-review` 1.114.1.0 (225af30), tutte le sezioni di revisione. Non fatti: avvio, telemetria, registro, memoria e file ausiliari (gstack non è in `~/.claude`, e qui si può scrivere un file solo); domande e voce esterna, vietate dall'incarico. **Il revisore esterno va lanciato a parte.**

## Rilievi

### 1. MEDIO (10/10): `PIANO-v4.md` r. 59 e avviso r. 5: 282-297 MHz è sbagliato, sono 374-397
[INFORMATIONAL] Testo: "il circuito regge almeno 282-297 MHz [...] con 266 core e questi programmi il 3× non c'è". E r. 5: "i clock che servono si moltiplicano per 2,15".

**Prova.** 282-297 è 131-138 × 2,153. Ma 131-138 viene da `lr10_vero.py`, caso pesante, dove il trasporto dura **6,38 µs fissi**: non si accorcia alzando il clock, quindi non si può moltiplicare. Clock = (cicli + scambio dentro la macchina) / (tempo ammesso − 6,38):

| Caso pesante, divisione peggiore | Con 9,27 (tempo 35,96 µs) | Con 19,96 (tempo 16,70 µs) |
| --- | --- | --- |
| strada A, (3.164 + 697) | 131 | **374** |
| v4, invii alla fine, programma × 1,024 | 133 | **382** |
| v4, invii alla fine, programma × 1,07 | 138 | **397** |

Lo dice anche `clock55.txt` di questo stesso diff: i programmi vecchi passano da 165 a 772 MHz, cioè × 4,7, non × 2,15.
Inoltre "il 3× non c'è" contraddice la r. 52, che a 250 MHz dà "da 2,3 a 4,0 volte": nel caso migliore (trasporto leggero, ultimo invio al 40%) bastano 188-194 MHz.

**Testo proposto, r. 59:** "il circuito regge almeno 374-397 MHz nel caso pesante (STIMATO; erano 131-138 con i 9,27 kHz). Il motore non passa i 250: lì il 3× non c'è. C'è solo con lo scambio leggero e gli invii presto (188-194 MHz)".
**R. 5:** "i clock che servono salgono di almeno 2,15 volte, di più dove conta il tempo dello scambio: vanno rifatti".

### 2. MEDIO (10/10): `clock55.py`, `clock55.txt`, `TABELLA-DI-MARCIA.md` r. 96-99: sopra i 250 MHz i clock sono troppo bassi, e il programma dice il contrario
[INFORMATIONAL] `clock55.py`: "at a lower clock the transport takes fewer cycles, so period / time is a safe (high) clock", e stampa "5.5x needs **at most** 429 MHz".

**Prova.** Era vero quando i clock stavano sotto 250. Adesso stanno tutti sopra, dove lo stesso trasporto costa **più** cicli: il numero è un minimo, non un massimo. Con il trasporto in µs (2,74 e 6,38) e gli ultimi invii del log (2.517; 1.168 e 940), stessi programmi, tempo ammesso 9,109 µs:

| Programma | Scritto | Rifatto |
| --- | --- | --- |
| manda i dati prima | 282-381 MHz | **circa 294-628** |
| manda i dati alla fine | 429-566 MHz | **506-1.246** |

`clock55.awk` non se ne accorge perché usa la stessa ipotesi. `RISULTATI-MISURA.md` §4 lo dice giusto: "almeno 408-426 MHz" e "sopra i 250 ne servono di più". La r. 99 della tabella ha perso l'"almeno".

**Correzione:** calcolare il trasporto in µs, oppure scrivere "at least" in `clock55.py` e "almeno" nelle r. 96, 97 e 99, con il motivo. La colonna a 140 MHz va bene: lì il conto è prudente.

### 3. MEDIO (10/10): `PIANO-v4.md` r. 62-65: "è raggiunto" vale ancora solo con i 9,27 kHz
[INFORMATIONAL] Testo: "il margine [...] 2,34-2,70 a 266 core [...] Lì il traguardo è 1, non 3: **è raggiunto**".

**Prova.** Margine = (tempo ammesso per il 3× − trasporto) × 250 / VCPL. Con 9,27: (35,96 − 6,38) × 250 / 3.164 = 2,34 e (35,96 − 2,74) × 250 / 3.074 = 2,70, i numeri scritti. Con 19,96: **0,82 e 1,14**. Nel caso pesante non è raggiunto. Dividere per 2,15, come dice l'avviso, darebbe 1,09: sembrerebbe ancora raggiunto.

**Testo proposto:** "con i 9,27 kHz era 2,34-2,70 a 266 core; con i 19,96 misurati è 0,82-1,14: raggiunto solo con lo scambio leggero". Il 2,84-3,19 a 320 core va rifatto allo stesso modo.

### 4. MEDIO (9/10): `PIANO-v4.md` r. 478: il cancello delle 30 sintesi è ancora a 140 MHz, calcolato sui 9,27
[INFORMATIONAL] Testo: "partono solo se lr10 ci sta e il clock del passo 4 basta: **140 MHz** con i numeri di oggi [...] (VCPL + 707) / 29,6 MHz".

**Prova.** 29,6 = 35,96 − 6,38, dove 35,96 µs è il tempo per il 3× dei 9,27 kHz. Con 19,96 il divisore è **10,3**. Con la regola scritta, i 229,9 MHz della sintesi di prova passerebbero il cancello di una spesa da 299 €, a 3,0-3,1 volte Verilator. Non è ALTO perché `TABELLA-DI-MARCIA.md` r. 28 dice che le sintesi non partono, e il sì ai soldi resta di Mirco. Però il cancello a 5,5× è ancora una **proposta** (r. 101), quindi la regola in vigore è quella vecchia.

**Correzione:** sulla r. 478: "140 MHz valeva con i 9,27 kHz e non vale più; con 19,96 il divisore è 10,3. Finché non c'è la strada nuova le 30 sintesi non partono".

### 5. BASSO (10/10): `TABELLA-DI-MARCIA.md` e `SINTESI.md`: lavori chiusi scritti ancora come aperti
[INFORMATIONAL] La r. 47 della tabella chiude A1, A2, E3, EG, U1, U2, LF e la r. 46 chiude V1, ma:
- r. 43: "mancano ancora l'orologio più lento nei file veri (29/12), la misura di Verilator (29/12, **se la lanci entro il 27**)". La r. 46 dice "Non va rilanciata";
- r. 40: i guasti di lr10 (LF) sono "Partiti";
- r. 23, tappa 1: "Chiudere i 3 lavori aperti: compilatore, traduttore, UVM fino a G4"; r. 66: G1-G4 e r. 67: P0 e P1, fine 01/01. Stessa cosa in `SINTESI.md` r. 20, contro la sua r. 5.

**Correzione:** nelle r. 40 e 43 "superato, vedi l'aggiornamento di mezzogiorno"; nella tappa 1 e nelle r. 66-67 segnare che cosa è chiuso il 25/12. Resta aperto il traduttore; del compilatore resta A3, che la tabella mette nella tappa 3.

### 6. BASSO (9/10): `TABELLA-DI-MARCIA.md` r. 3 e 18: due frasi sulle date
[INFORMATIONAL]
- r. 18: "Così l'**11 febbraio regge** (STIMATO)", senza "sospesa", mentre la r. 3 dice che quelle date non valgono;
- r. 3 sospende "le altre date **dopo il cancello**"; `SINTESI.md` r. 16 e la r. 196 dicono **tutte**. Non si capisce se 05/01 (cancello) e 06/01 (primi 25 chip) valgono.

**Correzione:** r. 18 "così reggeva l'11 febbraio, oggi sospeso"; r. 3 "tutte le date".

## Numeri controllati
| Numero | Rifatto | Esito |
| --- | --- | --- |
| 5,5 × 19,96; 19,96 / 9,27 | 109,78 kHz; 2,153 | giusto |
| cicli ammessi a 250 MHz | 2.277 | giusto |
| 210, 229,9 e 250 MHz | 2,71-2,83; 2,97-3,10; 3,22-3,37 | giusto |
| scambio gratis, 250 MHz | 4,09-4,27 | giusto |
| 408-426 MHz | 408,1-426,4 a cicli fissi | giusto come minimo (rilievo 2) |
| 3 × 19,96 | 59,9 kHz | giusto |
| 2,3-4,0× | 4,9 e 8,6 / 2,153 = 2,28 e 3,99 | giusto, il clock è lo stesso |
| **282-297 MHz** | 374-397 | **sbagliato** (rilievo 1) |
| **282-381 e 429-566 MHz** | 294-628 e 506-1.246 | **troppo bassi** (rilievo 2) |
| banco massimo per il 4× | 8,9% e 26,7% | 9-27% giusto |
| motore per il 4×, banco 20% e 50% | 4,92-6,53; 16,0-79,4 | giusto |
| motore per il 5,5× con UVM, banco 20% | 7,65-12,38 | giusto |
| tabella UVM (3×, 5,5×, 7,8×) | due modi uguali | giusto |
| trasporto a 250 MHz | 2,3 µs | giusto |
| chip grandi | 13 misurati + 2 = 15; + 6 = 21; 32 − 21 = 11 | giusto |
| nomi del piano | 9 + 2 + 6 + 14 = 31; con RedMulE 15 da misurare | giusto |
| Ara, MemPool | 1.235.379 celle; 2.374.759 celle e 3,44E+07 bit | uguali ai log GitHub; Caliptra gira ancora |
| Verilator, spesa | 3,63-5,67 €; totali 2.204 e 4.618 € lasciati con 19 €, e lo dicono | coerente |

## I lavori chiamati chiusi
| Lavoro | Documento | Ultimo giro | Chiuso? |
| --- | --- | --- | --- |
| A1 | `compilatore-v4/RISULTATI-compilatore-v4.md` | 19 e 20, gstack ed esterno puliti | sì |
| A2 | `compilatore-v4/RISULTATI-lotti-invii.md` | 3 e 4, puliti tutti e due | sì |
| GA | `memory-images/INNESTO-A.md`, `gstack/05` | 4: 0 / 0 / 0 / 2 pulito (esterno) | sì |
| E3, EG | `cl-v4-clock/RISULTATI.md` | innesto 3 pulito per tutti e due; 4 pulito (esterno) | sì |
| U1 | `g1-g2/CONSEGNA-chiusura.md` | 47: 0 / 0 / 0 / 1 pulito | sì |
| U2 | `g3-g4/RISULTATI-g3.md`, `RISULTATI-g4.md` | G3 giro 4 e prova a caso, G4 giro 8: puliti tutti e due | sì |
| LF | `unseen-faults/RISULTATI.md` | 5 pulito per tutti e due; 6 pulito (esterno) | sì |
| V1 | `verilator-lr10/RISULTATI-MISURA.md` | 2 pulito per tutti e due; rilettura pulita (`gstack/40`) | sì |

## Le sezioni della skill
- **Perimetro (Step 0):** 18 file, nessun modulo nuovo. Sopra la soglia degli 8, ma sono testi e uscite dello stesso numero: meno file lascerebbero documenti in disaccordo. Accettato com'è (deciso da Claude, da rivedere). Le decisioni di Mirco (5,5×, 4 mesi, 4× e 5× VCS) sono intatte.
- **1. Architettura:** nessun modulo nuovo, quindi niente confronto fra due forme. La velocità di Verilator è scritta a mano in 5 programmi (`clock55`, `uvm55` nei due modi e `speed_synthesis.py`) più i documenti: è la causa dei rilievi 3 e 4. Rilievi 1, 3, 4.
```
Verilator 19,96 ─┬→ clock55 ─→ clock per il 5,5× ── rilievo 2
                 ├→ uvm55 ──→ 9-27 %, 4,92-6,53 ── giusti
                 ├→ × 2,15 a mano ─→ 282-297 MHz ─ rilievo 1
                 └→ non arrivato ─→ margini, cancello a 140 MHz ─ rilievi 3 e 4
```
- **2. Qualità del codice:** rilievo 2. `speed_synthesis.py` lasciato com'era, con l'avviso, è giusto: `read_c8a` ne legge i cicli, che non dipendono da Verilator.
- **3. Prove:** i due modi di `clock55` condividono l'ipotesi sbagliata, quindi il loro accordo non la prova. Manca un controllo sopra i 250 MHz. Le altre coppie sono indipendenti.
- **4. Prestazioni:** niente da dire: programmi da pochi secondi.
- **Modi di guasto:** un cancello che si apre con la soglia vecchia (rilievo 4) sarebbe silenzioso, ma lo fermano la r. 28 della tabella e il sì di Mirco. Nessun buco critico.
- **Che cosa c'è già:** `RISULTATI-MISURA.md` §4 ha la frase giusta sui clock sopra i 250: basta riusarla.
- **Fuori:** la strada nuova per il 5,5×, le date nuove, `works.csv`, il conto di `uvm-packets` (già segnato "va rifatto").
- **In parallelo:** no, correzioni in fila sugli stessi file.

REALITY: premise-table pass 0 premesse senza fonte, 2 sbagliate (rilievi 1 e 3) PIANO-v4.md:59
REALITY: already-done pass nessun commit nuovo su origin/claude/agenti in locale (senza fetch) TABELLA-DI-MARCIA.md:45
REALITY: surface-check pass i comandi del README girano README.md:9
REALITY: binding-decisions pass 5,5×, 4 mesi, 4× e 5× VCS intatti TABELLA-DI-MARCIA.md:5
REALITY: numbers finding rilievi 1, 2, 3 PIANO-v4.md:59
REALITY: deferred-asks pass nessuna issue collegata TABELLA-DI-MARCIA.md:48
REALITY: pr-count pass nessuna pull request TABELLA-DI-MARCIA.md:180

(Righe scritte a mano: il controllo `gstack-plan-reality check` non è stato lanciato.)

## Implementation Tasks
- [ ] **T1 (P2, persona ~1h / CC ~5min)** `PIANO-v4.md` r. 5, 59, 62-65, 478: rilievi 1, 3, 4. Verifica: le formule qui sopra.
- [ ] **T2 (P2, persona ~1h / CC ~5min)** `clock55.py`, `.awk`, i due `.txt`, tabella r. 96-99: rilievo 2. Verifica: con 9,27 kHz e clock sotto 250 il conto nuovo non supera quello vecchio.
- [ ] **T3 (P3, persona ~20min / CC ~3min)** `TABELLA-DI-MARCIA.md` r. 3, 18, 23, 40, 43, 66, 67 e `SINTESI.md` r. 20: rilievi 5 e 6.

Decisioni aperte in questa revisione: nessuna. Rilievi soppressi: nessuno.

## GSTACK REVIEW REPORT
| Revisione | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- |
| plan-eng-review, giro 19 | 0 | 0 | 4 | 2 | **PULITO** |
| Revisore esterno | – | – | – | – | da lanciare a parte |

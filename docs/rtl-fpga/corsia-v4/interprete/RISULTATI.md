# Risultati di C3: la corsia nell'interprete, 23/12/2026

**In breve:** l'interprete esegue programmi `isa` = 5, con core normali e corsia insieme, e fa tutti e 13 i controlli del contratto. Tutte le prove del piano passano. C2 e C5a lo possono usare.
Codice: `lab/rtl-fpga/corsia-v4/`. Piano: `PIANO.md`. Uscite: `lab/rtl-fpga/corsia-v4/risultati/`. Costo 0 €.

## Cosa ha verificato / cosa NON ha verificato
**MISURATO** (contenitore di Claude, Python 3, semi fissi):
| Prova | Risultato |
| --- | --- |
| P1 | i 20 programmi già confrontati con `corsia.v`: 26.196 scritture, 2.638 invii, 16.013 arrivi, **0 differenze** |
| P2 | 400 circuiti a caso, 9.171 Vcycle: stato, memorie e uscite uguali all'interprete RTL. 286 programmi con catene di riporto nella corsia, 139 con un riporto a 1 (su 200 guardati), 200 con registri riusati appena liberi |
| P3 | gli 87 guasti di C1 presi ognuno dal suo controllo, più 60 che si vedono solo sul documento o sul registro 21 |
| P4 | 13.000 programmi, 12.500 rotti in un punto: controllo prima di partire e controllo mentre gira **sempre d'accordo**. K8, che C1 non aveva provato fino in fondo, è scattato 3.403 volte |
| P5 | pausa del §6: 0 scontri su 8 tori e latenze; con un ciclo in meno 120. 4.484 pause della fermata, 0 scontri |
| P6 | stato, copie, uscite e pacchi nella corsia fino al registro 4.095 |
| P7 | circuito finto da 14.252 operazioni, 324 core, 20 Vcycle in una corsa: 2,8 s per Vcycle, 303 MB (Intel Xeon 2,60 GHz, un core). Quindi 200 cicli in 9,2 minuti (**STIMATO**, calcolato dai 20; la stessa prova ha dato fra 2,3 e 3,9 s secondo quanto era carica la macchina). Il limite era 30 |
| P8 | 101 regole tolte o sbagliate una alla volta: **101 viste**. In più 260 cambi fatti in automatico, uno per ogni confronto, numero, segno, condizione e chiamata: 244 visti, 2 fermati perché riempiono la memoria, 14 non cambiano nessuna risposta e il perché è scritto (`cambi_automatici.py`). **0 sfuggiti** |
| P9 | 60 `XSEND` di fila dalla corsia: 15 valori in coda, anche con la corsia sulla FPGA 1. Contando s + L ne sarebbero sembrati 5 |

**NON verificato:**
- che il circuito vero faccia lo stesso nel collegamento fra corsia e core (t + 19 e t + 9): nel Verilog quel pezzo non c'è ancora. Si confronta in C7, e questo interprete è il termine di paragone;
- un programma fatto dal compilatore vero: è C2. Qui i programmi li fa un generatore di prova;
- la pausa minima in `core-v4/banco4.cpp`: passata a C7, scritto nel contratto;
- V = 2: il contratto non lo permette con la corsia.

## Per chi lo usa
- **C2** può controllare un programma senza circuito: `Programma` dice quale regola è rotta, `Limiti` se il programma sta nel core.
- **C7:** l'ordine dei controlli è K13, K1-K12, regole della v4, limiti. I limiti dicono se il programma entra; il conto di X e le tabelle per il circuito restano a C7.
- I file di fuori sono letti com'erano al commit `1928850c`. Le prove stampano la loro impronta: se cambia, vanno rilanciate.

## Revisioni
| Giro | Cosa | gstack (critici / alti / medi / bassi) | Revisore esterno |
| --- | --- | --- | --- |
| 1 | piano | 0 / 1 / 5 / 2, non pulito (`gstack/01`) | 0 / 1 / 3 / 2, non pulito (`gstack/02`) |
| 2 | piano, codice, prove | 0 / 0 / 2 / 6, pulito (`gstack/03`) | 0 / 0 / 2 / 3, pulito (`gstack/04`) |
| 3 | piano, codice, prove | 0 / 0 / 0 / 3, pulito (`gstack/05`) | 0 / 0 / 0 / 3, pulito (`gstack/06`), un revisore nuovo |

Al giro 3 tutti e due i pareri erano puliti con soli bassi: corretti, rifatte tutte le prove automatiche sul codice finale, chiuso senza un altro giro (regola del 22/12).

## Tempo
Stimato dal piano 2 g (circa 4,4 ore), stimato qui 3,2 ore. **MISURATO: circa 3,7 ore**, dalle 10:16 alle 13:56 UTC del 23/12. In più rispetto alla stima: i cambi automatici, che non erano previsti. Dentro il doppio e la metà: il codice non va rifatto da capo.

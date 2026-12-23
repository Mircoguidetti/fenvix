# Revisore esterno, giro 5 (23/12/2026)

**Esito: NON PULITO.** 0 critici / 0 alti / 4 medi / 3 bassi.
La risposta di fondo regge: col trasporto lento il periodo scende di circa il 3-4 % e i 24 calendari nuovi stanno nei limiti. Sono sbagliate o troppo forti alcune conclusioni intorno.

## Controllato e giusto
- Tabelle, medie (4.683 / 4.649 / 4.483 e 4.229 / 4.183 / 4.073) e limiti (235, 1.120, 250, 3.331) rifatti dai file: uguali.
- **RTL sulle divisioni di confronto (il documento non l'aveva provato):** oggi a1 seme 2 lento 4.473, cieca a2 seme 3 lento 4.521. Tutti e due uguali al calendario, 0 e 7-14 pause.
- **Il 4.441 di a0** (calendario 4.360) rifatto con corse di 12 e 36 cicli invece di 6 e 12: ancora 4.441.
- `limite.py` col seme 2 di a0: 4.257 (il documento dà 4.255 per la scelta dei semi).

## Rilievi
1. **MEDIO. Un "migliore di 4" di oggi non sta nel core v4.** Oggi a2 seme 2, cioè 4.651 (lento) e 4.036 (veloce), usa 331 registri di rete su 256.
   Prova: `periodo-s2.txt` di oggi-a2 dice "FPGA 3: NON STA"; `controlla.py` sui due calendari dà `NON STA: {'rete': (331, 256)}` e "CONTROLLO: 1 ERRORI". Il documento non lo dice (§1, §3) e consiglia i 3 semi con "nessun rischio".
   Correzione: scartare i calendari fuori limite in `confronto.py` e `conto.awk`. Oggi a2 diventa 4.679 (lento) e 4.038 (veloce): i semi in a2 lento valgono 0 %, non 0,6 %; la nuova contro oggi in a2 lento fa −5,1 %, non −4,5 %. Nella decisione 1:
   "il periodo più corto **fra quelli che stanno nei limiti**", e togliere "nessun rischio". Rifare anche media e mediana dei semi, o dire che contengono quel caso.
2. **MEDIO. "La cosa che rende di più è gratis e non è questa divisione" è falso col trasporto lento.** Contro ieri, con un seme solo, la divisione nuova dà −4,8 / −5,5 / −3,7 % (media −4,7 %); i semi da soli −0,9 / −4,7 / −0,6 % (media −2,1 %). Col veloce
   sono quasi pari: −6,3 % la divisione, −6,9 % i semi.
   Correzione: "col lento rende di più la divisione, col veloce sono pari; i semi costano meno".
3. **MEDIO. L'esito della regola non è scritto.** Il §3 dice solo "né vale né vale in parte". Nel piano §4 restano due uscite: "Basta cambiare seme" (l'idea si toglie) e "Non vale" (il rimedio si toglie dalla lista). La nuova batte anche la cieca, quindi
   esce **"Non vale"**. Il documento invece la tiene "pronta" se AWS è lento, senza dire che va contro la regola scritta prima.
   Correzione: scrivere "Esito della regola: Non vale" e presentare il tenerla pronta come una deroga, da decidere con Mirco.
4. **MEDIO. "Per scendere sotto 4.250 servono altre due cose" e "non cercare altre divisioni, resta al più il 4 %" non seguono dai dati.** `limite.py` vale solo per la divisione che gli si dà. Altre divisioni hanno un limite più basso: quella di oggi
   4.173 / 4.174 / 4.177 (`quota-scambio/risultati/limite-a*.txt`, X 2.666), la cieca 4.230 (a0 seme 3) e 4.193 (a2 seme 3), X 2.675 (rifatti da me).
   Correzione: "con **questa** divisione resta al più il 4 %; per le altre il limite non è noto". Fermarsi può essere giusto, ma come scelta di costo, non come limite provato.
5. **BASSO. I guadagni della decisione 1 sono del migliore di 4, non dei 3 semi.** Con i soli 3 semi: 0 / 4,7 / 0,6 % (lento) e 0 / 11,8 / 6,7 % (veloce), non 0,9 / 4,7 / 0,6 e 0 / 13,9 / 6,7. Il costo scritto (2 minuti per FPGA) non conta i 4 calendari
   da calcolare (`periodo-*.txt`: di solito 1-3 minuti ognuno, coi due trasporti). Correzione: dire "3 semi più la scelta per FPGA" e aggiungere quel tempo.
6. **BASSO. "Lì vale circa il 4 %" viene dopo i semi, dove il guadagno è meno.** A parità di 4 tentativi la media è −3,3 % (lento) e −2,4 % (veloce), da `confronto.txt`; il 4 % è la media dei semi singoli. Correzione: scrivere 3,3 % (circa 3,5 % senza il calendario
   del rilievo 1).
7. **BASSO. "Col veloce cambia segno da una compilazione all'altra" vale per una misura sola.** Solo la scelta per FPGA sale (+2,1 % in a1). La media dei semi scende sempre (−2,8 / −7,4 / −0,7 %) e il migliore di 4 pure (−5,1 / −0,9 / −1,0 %).
   Correzione: "piccolo in due compilazioni su tre, e in a1 una misura peggiora".

## Non fatto
RTL sugli altri calendari di confronto (su 64 ne sono provati 3: due da me, uno dal documento); divisioni fra le FPGA e compilazioni non rifatte.
Script in `/tmp/rev5b`.

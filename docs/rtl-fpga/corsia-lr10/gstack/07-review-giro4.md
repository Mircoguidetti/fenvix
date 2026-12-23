# 07 — `review` completa (`--all-specialists`), giro 4, sul codice e sul cambio di metodo (23/12/2026)

**Come è stata eseguita:** letti `SKILL.md`, preambolo, flusso completo, `checklist.md`, Review Army, edge-case, codice in comune e le liste degli specialisti. Base e9cbbb31, bersaglio a14af8fb. In questa sessione non si possono lanciare agenti:
**tutti gli specialisti li ho fatti io in fila** (prove, manutenzione, sicurezza, prestazioni, dati, contratti, semplificazione, macchine a stati, incrociato, edge-case); grafica e migrazioni non si applicano. Codex non installato; revisore esterno a parte, non lanciato.
Non fatti: aggiornamento di gstack e telemetria (li decide Mirco), registro delle revisioni di gstack, ricerca sul web, bot della PR (non c'è una PR). Gate: 2 righe `noqa` lette, giustificate. Scelte: "deciso da Claude, da rivedere". Prove in `/tmp/rev7`.

## Confermati (MISURATO oggi)
1. **`corsia.cpp` ha le regole dei tre programmi.** Letto riga per riga contro `calendario.py`, `calendario_corsia.py`, `calendario_vincolato.py`. Il binario in uso è uguale al sorgente (ricompilato, `cmp`). `prove.py` rifatto sulla FPGA 5: 413.523 nodi uguali, limite 1.725 e 1.725.
   Una corsa corta con controlli di memoria e di numeri (`-fsanitize=address,undefined`): nessun errore.
2. **La ricerca dà calendari validi.** Simulatore del revisore esterno del giro 3 (`/tmp/est3/sim.py`, riletto; registri assegnati, valori a caso, riporti, memorie) sui calendari nuovi: FPGA 2 e 0 a 315 core (la 0 ha un banco pieno, 256), FPGA 6 a 420, FPGA 5 a 331 senza corsia: **0 errori in tutti e 4**.
3. **`ricontrolla.py` li controlla tutti:** `tutte.py` scrive il JSON solo dopo zero errori. 12 guasti miei, diversi dai suoi (arrivi un ciclo prima, copia mancante, `GETC` spostata, `LST` scambiate, `LLD` insieme alla `LST`...): 12 su 12 fermati (uno con un'eccezione, `KeyError`, non con una voce).
4. **Stessa ricerca a 315 e 420:** nei 16 JSON del seme 1 stessi C 16, 3 giri, pazienza 40; 105-152 passi, il tetto di 400 non è mai toccato. Altri 40 giri sull'insieme migliore (FPGA 0 e 6, 315 e 420) non tolgono un ciclo.
5. **Il motore senza corsia non è svantaggiato in modo da cambiare la risposta (seme 1).** Con 60 giri e la priorità su 4 o 16 catene insieme la FPGA 6 scende da 2.549 a 2.525, la FPGA 5 non scende sotto 2.549: la macchina resta 2.549. Con questa divisione non può andare sotto 2.441 (`limite` della FPGA 6).
   Anche contro 2.441 la corsia a 315 (2.194) va **1,086** volte (t_x 2,74), sopra il 5%. Misurato: 331 → 315 **1,123**; 315 → 420 **1,100**.
6. **Conti:** `conti.py` e `conti.sh` danno le stesse righe sui risultati veri e sulle 72 corse finte. Formule di velocità, margine (3,23 e 2,88 a 2.570: tornano con O8), incroci e LUT rifatte: giuste.
7. **Il metodo è stato fissato prima dei numeri che contano:** dalle date dei file, al lancio (03:43 UTC) c'erano solo i numeri delle FPGA 5 e 6 a 315, seme 1 (più una corsa della FPGA 0 interrotta). Il 1.566 di C 4, più basso, è stato scartato per usare la stessa ricerca ovunque: è a sfavore della corsia.

## Da correggere
1. **MEDIO (10/10) — `tutte.py` r. 75 ed `esegui.sh` r. 3 e 21: due divisioni a 420 core insieme non stanno in memoria.** *Prova:* alle 04:20 UTC il sistema ha ucciso una divisione (`dmesg`: pid 4767, 6,4 GB; l'altra aveva 6,0 GB). Il mio ricontrollo, 0,74 GB in quel momento, ha
   contribuito; ma `tutte.py` ne lancia di uguali insieme alle divisioni. Manca `p1-k420-N4-s2.bin`: **la corsa `1:420:4:2` è persa e va rilanciata** (nessun numero è sbagliato). Il commento dice "9 GB", e il piano chiede "a 420 una alla volta".
   *Correzione:* `--divisioni` con `default=1`; in `esegui.sh` r. 3 "fino a 9 GB con una divisione alla volta"; alla fine rilanciare lo stesso comando (rifà solo quelle che mancano).
2. **MEDIO (10/10) — `PIANO.md`, "La regola per decidere resta quella, con le stesse soglie": il punto 4 è cambiato.** *Prova:* `git diff e9cbbb31 a14af8fb`: prima "si rifà con `--migliora-affina 10`, e si riporta accanto", ora "entra nella regola il numero più basso trovato con la ricerca". È cambiato dopo aver visto le FPGA 5 e 6. Non trucca
   niente (vale uguale per tutti, prima di ogni numero a 420), ma va detto.
   *Correzione:* "Le soglie e i punti 1-3 restano quelli. **Il punto 4 è cambiato** dopo aver visto le FPGA 5 e 6 a 315 core, seme 1 (rilievo M1 del giro 3): prima il numero rifatto si riportava accanto, ora decide il numero della ricerca lunga." In "Come" punti 2, 3 e 5 e in "Tempo": "(superato: vedi 'Cosa è cambiato')".
3. **BASSO (10/10) — `PIANO.md`: "30 giri: di più non serve, il numero smette di scendere subito" non è vero.** *Prova:* FPGA 5: il migliore arriva al giro 23; FPGA 6: 2.549 al giro 14 e 2.540 al giro 49 (250 giri). Anche "un tempo triplo" per C 4: 1,7 volte sulla 5 e 2,8 sulla 6, dove la pazienza era 60 e non 40.
   *Correzione:* "con 250 giri la FPGA 5, che comanda, resta a 2.549 e la 6 scende da 2.549 a 2.540: la macchina non cambia"; "in 1,7-2,8 volte il tempo". In `conti.py` (e in `conti.sh`), dopo le velocità, il caso peggiore per la corsia; provato, dà `prudente 331 315 1 2441 1.113 1.086 1.065`:
   ```python
   for s in SEMI:
       v = [d.get((331, False, s, p), {}).get('limite') for p in range(8)]
       if None not in v and (315, True, s) in macchina:
           print('prudente', 331, 315, s, max(v), *(f'{velocita(max(v), macchina[(315, True, s)], t):.3f}' for t in TX))
   ```
4. **BASSO (10/10) — `ricontrolla.py` r. 256: `--guasti` si rompe su alcuni calendari finali.** *Prova:* `p5-k420-N4-s1.cal`: `KeyError: 613` a r. 177 (il SEND scelto parte dalla corsia, e il guasto `rete` ci mette un nodo senza posto). Su `p6-k315`, quello di `esegui.sh`, arriva in fondo.
   *Correzione, provata (15 guasti presi su 15 su tutti e due):* `invio = primo(lambda z: z[0] == 'invio' and z[1] < base and z[2] < base and z[5] > 500)`.
5. **BASSO (10/10) — `prove.py` r. 40 scrive il calendario di prova con il nome di quello finale.** *Prova:* dopo `prove.py`, `p5-k315-N4-s1.cal` ha VCPL 2.027; il JSON finale dice 1.578. Con i JSON già in `risultati/` `tutte.py` non lo rifà, e il passo 3 di `esegui.sh` prova i guasti sul calendario sbagliato.
   *Correzione:* in `esegui.sh` r. 12 e 13 usare `"$T/prova"` al posto di `"$T/bin"`; al passo 3: `C="$T/bin/p6-k315-N4-s1.cal"; [ -e "$C" ] || C="$T/prova/p6-k315-N4-s1.cal"`.
6. **BASSO (9/10) — LUT: "i core veri" sono diversi in ogni FPGA.** *Prova:* a 315 core mandano al più 137 e ricevono 270 in una FPGA, ma messe insieme le 8 (seme 1) sono 319 e 323 posizioni su 324. Con un circuito solo per tutte, gli incroci servono a tutti i core: restano **309** core e non 314; a 420, 2.372 LUT per core e non 2.453
   (logica −37%, non −33%). In più 2 FPGA hanno 3-4 `XSEND` nella corsia, la cui coda non è contata. Il verdetto non cambia. *Correzione:* in `conti.py` e `conti.sh` una seconda riga `lut` con `incroci(k, k)`; nei risultati scrivere tutti e due i numeri e la coda non contata.
7. **BASSO (10/10) — `ricontrolla.py` prende Lf, salto e posti dal file che controlla.** *Prova:* un calendario fatto con `--Lf 2` passa con 0 errori (VCPL 2.172). Oggi `tutte.py` non passa mai quelle opzioni. *Correzione:* in `tutte.py`, dopo r. 51: `if (m['Lf'], m['salto'], m['nf']) != (4, 4, 8): raise RuntimeError(f'{t}: forma della corsia {m}')`.

## Aperti (non sono errori provati)
- Semi 2 e 3 non finiti: il verdetto della regola non c'è ancora. Per la domanda 2 conta quanto manca al calendario: se a 315 si arrivasse al `limite` (2.059) contro il 1.933 misurato a 420, il guadagno sarebbe 1,048, appena sotto il 5%. Va scritto accanto al risultato.
- A 315 core il banco più pieno arriva a 256 su 256 in 6 FPGA su 8 (a 420 al più 216): lì la corsia è al limite dei registri, e parte del guadagno dei 420 core può venire da questo. Non misurato con banchi più grandi.
- "315 core" sono 315 su un toro da 18 × 18 = 324 posti, e "331" su 342; i posti vuoti cambiano da FPGA a FPGA. Viene da O8, è uguale per le due forme e non è di questo codice, ma un circuito solo dovrebbe riempirli.
- C 32 a 420 core: la prova non è finita nei 3 minuti, nessun numero.

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 5 BASSO.**

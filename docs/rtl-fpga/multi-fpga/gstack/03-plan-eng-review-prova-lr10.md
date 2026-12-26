# plan-eng-review: la prova su lr10 con più divisioni, con e senza corsia (25/12/2026)

gstack, skill `plan-eng-review`, seguita a mano (gli script non sono installati). Modo: HOLD SCOPE. Scelte "decise da Claude, da rivedere".
Oggetto: la prova del `../PIANO.md` §5, più la domanda del coordinatore: **la divisione nuova dell'altro account (`../../speed-ideas/IDEE.md`, 2.890 → 2.622) si somma ai ritardi permessi e alla corsia? Conviene provarla?**

## Che cosa so prima di partire
- È lo stesso chip e lo stesso formato: `split-words.json.xz` ha la stessa impronta del FNX-IR della nostra divisione (VERIFICATO). Si passa a `compile_multi.py --partition` così com'è.
- **I due guadagni non si sommano sulla carta.** 2.890 → 2.622 viene quasi tutto dall'ultimo dato, che parte al 698 invece che al 966. I ritardi permessi nascondono già quello scambio: con la divisione di serie il nostro programma vero fa 2.318 cicli, prendendo per ogni FPGA il migliore di 3 semi, e 2.315 sono solo calcolo (MISURATO; con il solo seme 1 sono 2.615). Quindi può aiutare solo quanto accorcia il **calcolo**: nei loro numeri 2.322 → 2.266 con tre tentativi, il 2,4 %, "una differenza che non si distingue dal caso" (parole loro).
- Con la corsia non si sa: né loro né noi l'abbiamo misurato.

**Risposta di gstack: conviene provarla**, perché è gratis, usa file che ci sono già e la domanda si decide con un numero. Non è un motivo per fermare il resto.

## Step 0: che cosa si prova
- 4 divisioni fra le FPGA: `ops-1` (quella di serie), `words-1` (la loro da 2.622), `ops-2`, `words-2`.
- Per ognuna 3 semi, lo stesso su tutte le FPGA. Per ogni seme: 306 core con la corsia, e 324 e 330 senza.
- 24 lavori, 36 programmi veri, ognuno controllato e confrontato con il chip per 30 cicli da stati a caso. 5 stadi, X = 1.919.
- **Non si prova adesso:** più di 4 divisioni, altri pesi, X al limite prudente (si fa nel container sul programma migliore).

## Regole scritte prima di misurare
1. **Corsia (C5b, già scritta nel piano, qui non cambia):** sulla divisione `ops-1`, la corsia passa se batte il migliore fra 324 e 330 di almeno il 5 % come mediana dei 3 semi, e in tutti e tre. Le altre divisioni si scrivono accanto, non servono a passare.
2. **Divisione nuova** (*corretta alle 23:59 del 25/12, prima di vedere un solo risultato, dopo il terzo revisore esterno*): la migliore delle 4 si sceglie sui semi 1-3 con la corsia, poi si rifà con **semi nuovi, 4, 5 e 6**, insieme a `ops-1`. Passa se lì batte `ops-1` di almeno il 3 % come mediana. La regola di prima (il 3 % sugli stessi 3 semi con cui si sceglie) sarebbe passata per caso circa una volta su due (44-52 %, conto del revisore sui semi senza corsia). Sotto, si scrive "non si distingue dal caso" e si tiene comunque la più corta: costa solo tempo di compilazione.
3. Il numero da dire a Mirco è quello di un programma intero, mai la somma di due percentuali.

## Architecture
```
Verilog pubblico -> FNX-IR (impronta 219896a3) -> divisione fra le FPGA (seme, peso) -> compile_multi -> controlli -> run_chip, 30 cicli -> una riga RESULT
```
- **[P2] Dove gira:** GitHub, macchine gratis (regola 4). Nel container sarebbero circa 5 ore occupando tutto (STIMATO), lì circa 3 (STIMATO). Al massimo 14 macchine insieme su 20: due altri lavori sono in corso.
- **[P2] Il Verilog del chip non ha licenza:** ogni macchina se lo scarica, fuori escono solo numeri e impronte. Nessun file allegato.
- **[P3] Memoria:** 5,3 GB per divisione con la corsia, tre insieme su 16 GB: c'è lo scambio su disco, come in `lr10-all-cores`.

## Tests
- La divisione rifatta lì si confronta con quelle che abbiamo: `ops 1` deve avere impronta `bac4efd5…`, `words 1` `bfb3fb4a…`. Se no, i numeri valgono per un'altra divisione e si scrive.
- `ops-1` senza corsia, 324 core, seme 1 deve ridare 2.615 cicli: è il programma già fatto nel container.

## Failure modes
| Che cosa | Che cosa succede |
| --- | --- |
| manca memoria o tempo (350 minuti) | il lavoro fallisce da solo, gli altri continuano; la riga manca e si scrive |
| un programma diverso dal chip | `run_chip.py` esce con errore, il lavoro è rosso |
| il codice cambia mentre girano | ogni macchina usa il commit con cui è partita |

0 critici, 0 alti, 2 medi, già nel disegno. Il codice del compilatore aspetta ancora il terzo revisore esterno: se trova un errore che tocca i cicli, la prova si rifà.

## Aggiunta del 26/12, 01:10: il secondo giro (stessa skill, stesso modo)
**Perché.** Il primo giro usa il compilatore del commit `bd0f438fd`, con un solo limite di ritardo per tutte le FPGA. Lì lo scambio frena la divisione nuova: `words-1` seme 3 fa 2.199 cicli con 2.059 di calcolo. Con un limite per ogni FPGA (`PIANO.md` §3.4) lo stesso programma fa **2.073** (MISURATO nel container). Un confronto fra divisioni fatto con il compilatore vecchio misurerebbe il freno, non le divisioni.
**Che cosa so già, e lo scrivo perché pesa sulla scelta:** i numeri del primo giro sui semi 1-3 (`ops-1`: passa la regola 1 con +13,9%; mediane con la corsia: `ops-1` 2.186, `words-1` 2.199) e questo 2.073. I semi 4, 5 e 6 non li ha visti nessuno.
**Decisione (di Claude, da rivedere):** si rifà tutto con il compilatore nuovo, con le **stesse regole 1 e 2 e le stesse soglie**. 24 lavori, 0 €: semi 1-3 con la corsia per le 4 divisioni; semi 1-3 senza corsia per `ops-1` e `words-1`; semi 4-6 con la corsia per `ops-1` e `words-1`, già adesso per non aspettare un terzo giro. Se la migliore sui semi 1-3 fosse `ops-2` o `words-2`, i suoi semi 4-6 si fanno dopo. I due giri non si mescolano nella stessa tabella: `github/table.py` scrive il compilatore di ogni riga e avverte se sono più di uno.

**Aggiornato alle 02:10 del 26/12, prima che partisse un solo lavoro:** il secondo giro era in coda con il limite per ogni FPGA. L'ho annullato (era mio e fermo) perché nel frattempo il compilatore sceglie le scadenze in un modo migliore (`PIANO.md` §3.4): `words-1` seme 3 fa 2.069 cicli. Restano gli stessi 24 lavori, le stesse regole e le stesse soglie. Due cose in più, decise ora:
- `--levels 3`: pochi lotti, perché ogni lotto allunga lo scambio che il circuito può fare. Costa qualche ciclo (MISURATO: 2.072 contro 2.069).
- ogni programma si fa due volte: con lo scambio previsto (1.919 cicli) e con uno di 2.700, sopra il limite prudente di questi programmi (2.636 su `words-1` seme 3). **Le regole 1 e 2 si leggono con 1.919**, come era scritto; la tabella con 2.700 dice se il risultato regge anche nel caso peggiore, e si scrive accanto qualunque cosa dica.

**Aggiunto alle 03:00 del 26/12 (quinto revisore):** quando ho lanciato il secondo giro il primo era già finito, e la sua scelta con la regola 2 era **`words-2`** (mediana 2.163 con la corsia; `ops-1` 2.186, `words-1` 2.199, `ops-2` 2.217). Non l'avevo scritto. Quindi è possibile che i semi 4-6 già lanciati per `words-1` non siano quelli della divisione scelta: in quel caso si lanciano quelli della scelta, e quelli di `words-1` restano solo come numeri in più. La tabella adesso non sceglie se manca una delle 4 divisioni.
Il limite prudente di 2.636 è misurato su un programma solo: la tabella scrive accanto a ogni programma il suo limite, e "MORE THAN ASKED FOR" se supera lo scambio usato.

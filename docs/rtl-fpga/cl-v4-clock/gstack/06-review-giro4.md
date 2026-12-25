# E3, revisione giro 4: skill gstack `review`, completa (25/12/2026)

Guardato 9d51b3f5..HEAD (d94d83c4), solo `lab/rtl-fpga/cl-v4-clock/` e `docs/rtl-fpga/cl-v4-clock/`. Prove fatte nella copia `/tmp/rev06a`; il repo della copia non è cambiato.

**Esito: pulito. 0 critici, 0 alti, 2 medi, 1 basso.** I tre rilievi sono frasi e una regola di prova da correggere. Nel circuito non ho trovato righe perse, doppie o blocchi.

## Cosa ha verificato / cosa NON ha verificato
**MISURATO qui:**
- `run_tests.py --quick`: `control`, `crossing`, `constraints`, `lint`, tutti passano. Il passaggio da solo anche con 3 semi nuovi (101-103), 4 milioni di cicli l'uno: 0 errori.
- `shell reset` 0, 5, ... 35 (i casi con il clock perso) a caso, 250 e 187,5 MHz: 24 su 24. Prima 5 fallivano.
- Due banchi miei sulla sola macchina a stati:
  - eventi a caso (clock perso, clock fermo con `locked` alto prima dell'apertura, reset da 1 a 40 cicli, ingresso che torna tardi, generatore lento): 150.000 corse, 104.624 clock persi, 170.182 reset, 0 errori;
  - due reset vicini, ogni distanza da 0 a 199 cicli: 144.000 casi, 0 errori.
- 17 guasti della loro lista (13-17, 19-29, 36): tutti come devono, compresi i 2 che non si devono vedere.
- 12 modifiche mie al circuito e 3 al controllo dei vincoli (sotto).
- `crossings.py` e `space.py` rifatti: uguali a `results/`.

**Verificato leggendo:** circuito, banchi, documenti, script del kit AWS, e su GitHub lo stato delle corse (sola lettura).

**NON verificato:**
- Vivado, MMCM e scheda veri;
- i 271 programmi interi, `clock lost` senza guasti oltre ai semi usati da `run_faults.py`, `same`, `headers`, `bridge`, `start`, `reset`: sono nella corsa su GitHub in corso, non li ho rifatti;
- gli altri guasti della lista, e quindi le altre 5 voci di `SAME`: non sono cambiate in questo giro, le ho solo lette;
- il clock che si ferma con `locked` alto a code aperte: dichiarato non coperto.

## I rilievi del giro 3
| Rilievo | Risolto? | Come l'ho controllato |
| --- | --- | --- |
| 05b n. 1 (alto) e 05 n. 1, seme 5: clock perso vicino al reset | **Sì**, tranne gli ultimi 1-4 cicli (rilievo 1) | il seme 5 passa. La prova nuova sul circuito vecchio dà 8.038 casi sbagliati, su quello nuovo 0 |
| 05 n. 1 (alto) e 05b n. 2, `mem.on` troppo presto | **Sì** | i 4 semi rossi passano |
| 05 n. 2 e 05b n. 3, lista di `INNESTO.md` §4 | **Sì** | ci sono `reset_bench.cpp`, bit 4, `prova_design.py` riga 87. Guasti di E2 confrontati con i file nuovi: non si applicano proprio il 99 (testo 2 volte) e il 153 (0 volte) |
| 05 n. 3, `--check` senza nomi | **Sì** | cambiato `fnx4_core.sv` in una copia: scrive `core-v4/rtl/fnx4_core.sv`, uscita 1 |
| 05 n. 4, `make_clock.py` | **Sì** | scritto in §1 |
| 05 n. 5 e 05b n. 4, nomi dei vincoli | **Sì** | uguale allo script del kit, righe 91-94 |
| 05 n. 6, tre righe del controllo non provate | **Sì** | tolta una alla volta: ogni volta `NOT PASSED: 49 cases` |
| 05 n. 7, nome della colonna | **Sì** | "la richiesta più lunga" |
| 05b n. 5, stima vecchia nel piano | **Sì** | 6,1 e 6,7 µs, come `RISULTATI.md` §2 |

## Rilievi

### 1. MEDIO: negli ultimi 1-4 cicli prima dell'apertura un clock perso resta "perso", e la prova nuova lo lascia passare senza dirlo
**Dove:** `bench/control_sweep.cpp:58` (e la regola alle righe 5 e 7); `PIANO.md:65`; `RISULTATI.md:29` (prova 4b).

**Che cosa è scritto.**
- Piano: "Se si perde prima che le code si aprano [...] si ricomincia da capo, finché parte".
- Testa della prova: "`lost` is said **if and only if** the queues were open [...] when the clock went away".
- `RISULTATI.md`: "**0 sbagliati**".

**Che cosa succede.** `locked` arriva dopo 3-4 registri. Se cade in quei cicli, la macchina a stati apre le code, poi vede la perdita e va in `LOST`, da cui esce solo con un reset della shell. La riga 58 accetta sempre questo caso: `&& !(was_lost && opened)`.

**Prova.** Stessa prova con una riga in più che stampa i casi accettati:
```
EXEMPT length 1 at 90 (89 after the reset) stop 300 pc 4000: open at the loss 0, first open 242, loss 241, end open 0
```
158 casi su 15.816. Il clock si perde 1, 2, 3 o 4 cicli prima dell'apertura (46, 47, 49, 16 casi). Tolta l'eccezione dalla riga 58:
```
control_sweep part 0 of 1: 15816 cases, ... wrong 148
```
(148 e non 158 perché i ritardi a caso cambiano con il modo di lanciarla.) Il mio banco a caso trova lo stesso: 449 volte su 41.460 "perso".

**Danno:** piccolo nel circuito. La finestra è di 4-16 ns, 0x34 dice "perso", l'host non è ingannato, e un nanosecondo dopo l'apertura sarebbe giusto così. Ma la regola scritta è falsa in quei casi e la tabella dice 0. È lo stesso tipo di difetto dei due alti di prima.
**Correzione:** non serve cambiare il circuito. Scrivere nel piano, nella prova e in `RISULTATI.md` che la perdita conta da quando il lato 250 la **vede**, 3-4 cicli dopo. Nella prova accettare il caso solo entro 4 cicli dall'apertura, e stampare quanti sono.

### 2. MEDIO: `RISULTATI.md` dà come "IN CORSO" una corsa annullata, già fallita e fatta sul circuito vecchio
**Dove:** `RISULTATI.md:23-25, 28, 33`, cinque righe con "corsa 51708785134".
**Prova** (`gh run list` e `gh run view`, sola lettura):
```
completed   cancelled   51708785134   2026-12-25T02:22:36Z   (commit del giro 3)
in_progress             51717119246   2026-12-25T03:28:11Z   (commit di adesso)
```
Nel registro della 51708785134 ci sono `NOT PASSED` a 250, 187,5 e a caso (due macchine); tre macchine di guasti sono state fermate a metà. Il workflow ha `cancel-in-progress: true`, quindi ogni lancio nuovo ferma il vecchio.
**Danno:** chi apre quel numero legge i risultati di un altro circuito. Che le corse lunghe non siano finite non è un rilievo.
**Correzione:** mettere 51717119246, e scrivere che la prima è stata fermata.

### 3. BASSO: la finestra del difetto del giro 3 era molto più larga di "pochi cicli"
**Dove:** `RISULTATI.md:79`: "in una finestra di pochi cicli da 4 ns. Se il clock si perdeva mentre finiva un reset".
**Prova:** `control_sweep` con `fnxk_control.sv` di 9d51b3f5:
```
control_sweep part 0 of 1: 15816 cases, ... told as lost 14647 times; wrong 8038
```
8.038 casi su 72 combinazioni fanno in media 112 cicli, circa 0,45 µs: tutta la partenza, non solo la fine del reset.
**Danno:** nessuno oggi, il difetto è corretto. Il racconto lo fa sembrare più raro.
**Correzione:** "in tutta la partenza, circa 0,45 µs".

## Le domande
**La macchina a stati è giusta?** Sì, a parte la finestra del rilievo 1.
- Clock perso o fermo in `RESET`, `CLEAR`, `LEAVE`: torna a `LOCK` e resetta il generatore.
- `LOST` arriva solo da `UP`. Il reset del generatore dura sempre almeno 8 cicli, anche se la shell si resetta in mezzo.
- Il lato core non esce mai da un reset più corto di 64 cicli, e il lato 250 non azzera mai con il lato core acceso.
- Le richieste ferme durante la partenza aspettano al più 1.023 cicli (4,1 µs) per stato, poi `dead` risponde: sotto gli 8 µs della shell (dal codice).

**Le prove falliscono sui circuiti sbagliati?** Sì. Modifiche mie:
| Modifica | `control` | `crossing` |
| --- | --- | --- |
| `LEAVE` tolto da `starting` | vista | vista |
| `RESET` tolto da `starting` | vista | vista |
| perso a code aperte, ma ricomincia senza dirlo | vista | vista |
| reset del generatore di 4 cicli | vista | passa |
| in `LOST` il generatore si resetta a colpi | vista | passa |
| il reset della shell taglia quello del generatore | vista | passa |
| `CLEAR` tolto da `starting` | passa | passa |
| attesa di 8 cicli invece di 32 | passa | passa |
| riparte con `restart` < 8 | passa | passa |
| `cnt` non azzerato tornando a `LOCK` | passa | passa |
| fermo dopo 255 cicli invece di 1.023 | passa | passa |
| `cnt` azzerato entrando in `UP` | passa | passa |

Le ultime sei non sono buchi: non ho trovato un comportamento sbagliato.
- `CLEAR`: 8 cicli dopo se ne accorge `LEAVE`.
- 8 cicli: 0 errori anche nei miei due banchi (60.000 corse e 144.000 casi); i 32 sono margine.
- Le altre cambiano solo quando si riprova, o niente.

**`SAME` è giustificata?** La voce nuova (`locked` creduto durante il reset del generatore) sì: provata, non vista, e il motivo scritto torna con il codice. "One cycle to clear" rifatta: non vista, motivo giusto.

**I documenti sono veri?** Sì, tranne i rilievi 1, 2 e 3. Tornano 15.816 casi, 49 vincoli, 2.672 bit, 2.950 LUT, 0,23 %, e i "quattro casi rossi" (sono nel registro di GitHub).

## Che cosa della skill è stato fatto
- Letti `SKILL.md`, le sezioni, `gate-integrity.md` e l'unico specialista di questa versione, `specialists/cross-cutting.md`. Passata fatta da me, senza altri agenti: niente danni che non si annullano.
- `gstack-gate-diff 9d51b3f5`: 0 pezzi segnalati. Lo strumento non legge il C++, quindi i banchi li ho letti a mano: nessuna prova tolta. L'eccezione della riga 58 è il rilievo 1. `Gate edits: none`.
- `gstack-review-precision gate`: non lanciato, zero critici. Non fatti, per incarico: registro, telemetria, correzioni.

**Pre-Landing Review: 3 rilievi (0 critici, 0 alti, 2 medi, 1 basso). Verdetto: pulito.**

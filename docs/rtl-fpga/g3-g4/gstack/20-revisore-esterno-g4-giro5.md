# G4, revisore esterno, giro 5 (25/12/2026, commit d7b3bbf4, diff da 22069f0a)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO
Le correzioni ai due MEDI del giro 4 sono giuste: la classe `race` non c'è più e un guscio che aggiorna i registri con `=` esce `WRONG`. Il MEDIO era già nel codice prima di questo diff e sta in `genera_stop`. Non fa passare un guscio sbagliato, perché lì il guscio non viene scritto. Però la prova a caso può finire con 0 anche se `genera.py` ha un difetto.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti, file in `/tmp/rev56/ext`):**
- **`prova_classi.py`**, i 6 errori di `ALL` rilanciati sui gusci già fatti dagli autori: exit 0, stessi numeri. 51+7+1+1+1+1 = 62 `WRONG`; con 205+249+255 corse senza effetto fanno 771; i gusci sono 5 (semi 193, 334, 522, 22, 554).
- **Le corse `WRONG` non sono fermate del guscio:** i 3 errori `early` e i 512 dei semi 193 e 522 finiscono con exit 0. Quelli del seme 334 non li ho controllati.
- **Errori miei**, messi in gusci già fatti e classificati dal vero `fuzz_comb.py` (`fake/genera.py`, `go.sh`):
  - registri con `=`, semi 9200-9202, 3 banchi ciascuno: 8 `WRONG` e 1 `stop_run` (banco con `force`). La corsa è stata tagliata dal limite di tempo prima dei semi 9203-9206;
  - un'uscita sbagliata, seme 554: 3 `WRONG` e 1 `stop_run`;
  - registri in ritardo di un passo `<=`, semi 22 e 23: 3 `order` e 3 `WRONG`;
  - guscio che si ferma senza motivo; `genera.py` che si ferma con due messaggi di difetto.
- **`prova_fnx.sh`:** exit 0, 7 `ok`. In più 11 istruzioni con `--fnx` e 5 rapporti rotti (manca, non JSON, binario, lista, cartella).
- **`cover` con `$display` in Verilator:** 0 righe senza opzioni, 2 con `--coverage-user`.
- **`rifai_g12.sh`:** i passi sono 17, come `N`. Il passo `classi`, lanciato su una mia copia a cui mancava un file, ha dato `uscita 1 ... come atteso: no` e il file `failed-classi`: un fallimento viene contato.
- **Documenti:** `r4-big.out` e `r4-small.out` confrontati con le frasi cambiate.

**NON verificato:**
- Il passo `classi` che riesce dentro `rifai_g12.sh`, con i gusci rifatti da zero: ho rilanciato la prova solo sui gusci già fatti.
- `rifai_g12.sh` intero, `genera.py` sui Rocket e `prova_pico.sh` (vietati); i 440 semi su GitHub.
- Che `mem_b_valid` e `mem_b_bits_id` non cambino un'uscita: viene dalla prova del revisore del giro 4, non rifatta.
- Una corsa vera al fronte con il guscio giusto: non cercata.

## Rilievi

### 1. MEDIO (c'era già): `genera_stop` nasconde due difetti di `genera.py`, e la prova a caso esce con 0
- **Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, righe 335-336.
  - `proof` non riconosce il messaggio del confronto a ingressi a caso ("il chip in Verilator e il suo FNX-IR danno valori diversi", `confronto_casuale.py` riga 232). È il controllo di `genera.py` che trova il suo risultato sbagliato, cioè quello che in `fuzz_env.py` si chiama `PROOF_STOP`.
  - `bad` cerca solo `Traceback`. Un errore di Python dentro il messaggio non diventa `GENERA_ERROR`, mentre `fuzz_env.py` lo riconosce (ho provato la sua espressione sullo stesso testo). Quindi "Classes as in fuzz_env.py", in testa al file, non è vero.
- **Prova** (seme 22 con il messaggio messo apposta, seme 23 buono):
```
s22 v0 genera_stop genera.py: confronto con Verilator a ingressi a caso: il chip in Verilator e il suo FNX-IR danno valori diversi ...
s23 v0 same 198 lines            -> genera_stop 1 same 1, exit 0
s22 v0 genera_stop genera.py: compilatore del motore: KeyError: 'n17'
s23 v0 same 198 lines            -> genera_stop 1 same 1, exit 0
```
- **Caso vero, non messo apposta:** nella mia copia incompleta `genera.py` è finito con `compilatore del motore: FileNotFoundError` e i 4 banchi del seme 193 sono usciti `genera_stop`.
- **Effetto:** un errore del convertitore su qualche chip lascia verde un gruppo dei 440 semi. Il caso resta scritto nel log (`run.sh` stampa le righe diverse da `same`), ma nessuno è avvisato.
- **Correzione minima:** aggiungere `danno valori diversi` a `proof` e usare per `bad` la stessa espressione di `fuzz_env.py`. Poi rileggere le righe `genera_stop` della corsa su GitHub, che gira con il codice di adesso.

### 2. BASSO (c'era già): `stop_run` non guarda né le righe prima della fermata né il motivo
- **Causa:** `fuzz_comb.py`, riga 342: basta che nell'uscita ci sia `guscio fz: `.
- **Prova A** (seme 554, banco 0, bit 0 di `o3` rovesciato dal primo fronte): le righe sono sbagliate già all'istante 5, il `force` arriva a 20, e la classe è `stop_run`:
```
chip:    5 edge 0a 0 0 74 74
guscio:  5 edge 0a 0 0 75 74
```
- **Prova B:** un guscio che si ferma al quinto fronte con "guscio fz: no reason", in un banco normale: `same 1 stop_run 1`, exit 0.
- **Perché BASSO:** nel caso A gli altri 3 banchi dello stesso seme danno `WRONG`. Nel caso B il guscio si ferma, non dà valori sbagliati.
- **Correzione minima:** prima della fermata chiedere le stesse righe del chip, a meno dell'ordine nell'istante; e accettare `stop_run` solo se il messaggio è uno di quelli previsti (`force`, scrittura da fuori, due fronti nello stesso istante).

### 3. BASSO: `prova_classi.py` è solo in `rifai_g12.sh`, non nelle prove su GitHub Actions
- **Causa:** `lab/rtl-fpga/g1-g2/github/jobs.txt`, riga `suite cone cone-rotto comb-rotto tristate tristate-no`: manca `classi`. Tutti gli altri passi di `rifai_g12.sh` ci sono (`casi` e `scope` con le loro righe).
- **Effetto:** il rilievo B2 di `17` nominava anche `jobs.txt`, quindi è corretto a metà. La frase del giro 4 in `RISULTATI-g4.md`, "`prova_classi.py` nelle prove automatiche", vale solo per chi lancia `rifai_g12.sh`.
- **Correzione minima:** aggiungere `classi` a quella riga, oppure scrivere "in `rifai_g12.sh`".

### 4. BASSO: un'imprecisione segnata in `18` è rimasta
- **Causa:** `docs/rtl-fpga/g3-g4/CONSEGNA.md`, riga 29: i comandi sarebbero "In fondo a `RISULTATI-g3.md` e a `RISULTATI-g4.md`".
- **Prova:** `RISULTATI-g3.md` finisce con la tabella delle revisioni; i comandi sono nella tabella "Prove". Lo diceva già `18`, risposta 6; non è corretto né scritto come limite.
- **Correzione minima:** "nella tabella Prove di `RISULTATI-g3.md` e in fondo a `RISULTATI-g4.md`".

## Risposte alle domande
1. **I rilievi di 17 e 18 sono corretti?**

| Rilievo | Stato |
|---|---|
| `race`: unità di tempo e righe al fronte (M1, M2; 1, 2) | Corretto: classe tolta, errore `early` aggiunto alla prova |
| `$printtimescale` (B1; 4) | Corretto: ora ferma, `PRINTTIMESCALE x1` |
| `cover` con un'azione (B1) | Scritto nel limite 7 con il motivo, e il motivo è vero |
| `--rapporto` che manca o non si legge (5) | Corretto: un messaggio in tutti e 5 i casi provati |
| Frase su `mem_r_bits_id` (3) | Corretta |
| `prova_classi.py` nelle prove e nei risultati (B2) | Corretto a metà: rilievo 3 |
| "15 minuti" in `CONSEGNA.md` (17, risposta 6) | Corretto |
| "In fondo a `RISULTATI-g3.md`" (18, risposta 6) | Non corretto: rilievo 4 |

   Non ho trovato difetti nuovi portati dalle correzioni.
2. **Un guscio sbagliato può nascondersi?**
   - **`unstable`:** non ci sono riuscito. Chiede tutte le righe uguali a quelle del chip con un'altra opzione.
   - **`order`:** ci entra il guscio con i registri in ritardo di un passo `<=` (seme 22, 3 banchi su 3; quello giusto è `same`). In quei banchi i valori stampati sono gli stessi, cambia solo l'ordine; con il seme 23 lo stesso errore è `WRONG` 3 volte su 3. Quindi la prova lo trova e non lo conto come rilievo.
   - **`stop_run`:** sì, in un banco solo: rilievo 2.
   - **`genera_stop`:** nessun guscio sbagliato, ma difetti di `genera.py` sì: rilievo 1.
   - **`discard`:** dal codice dipende solo dal chip, il guscio non viene nemmeno costruito. **`same`:** chiede righe identiche.
3. **`prova_classi.py` prova quello che dice?** Sì: 771, 5 e 62 sono veri e rifatti. Prova due tipi di errore, e la riga di G3 lo dice.
4. **Passo `classi`, `EFFECTS`, `--rapporto`?** Contato giusto (17) e un fallimento viene segnato. `EFFECTS` e `--rapporto` sono giusti.
5. **Frasi cambiate nei documenti?** Vere quelle controllate: 23.817 cicli su 24.215, 1 ciclo senza `mem_r_valid`, 0 nel piccolo, limite 7, la riga dei 771 errori. Fa eccezione "nelle prove automatiche" (rilievo 3).

# Giro 4: `plan-eng-review` sul piano "radice" (23/12/2026)

Oggetto: `../PIANO.md`. Istanza nuova, skill gstack applicata a mano (niente telemetria, Codex, domande, push).
**Verdetto: NON PULITO. 0 CRITICI, 2 ALTI, 3 MEDI, 2 BASSI.** Nessun valore sbagliato in silenzio: la strada regge. I rilievi nascono
dalle correzioni del giro 3. Per i due alti e per il medio 3 la correzione è già provata qui (il 3 solo in parte).

## Cosa ha verificato / cosa NON ha verificato
Verificato (eseguito qui, `/tmp/rev_g4_gstack/`): passi 4a, 4b, 4c e 5 scritti **alla lettera** su una copia della sonda (`rp/radice2.py`:
tabella con origine porta/segnale/istanza, usata in ogni giro); i 36 casi di `fuzz_n5` fra i primi 600 che oggi passano; circa 20 file
miei; guasti 2 e 3 con gli ingressi di 5.3 B e il confronto prima del primo fronte; conti sul **testo** dei 19 archivi (mai convertiti).
NON verificato: gli altri casi a caso, i controesempi e i test di N5; le 26 forme con la tabella letta nel posto nuovo (rifatte solo `T5`,
`S1`, `g5`); il passo 6; PicoRV32; quanti moduli pubblici cadono nei rilievi 3 e 4 (vietato convertirli).

## Rilievi provati
**1. ALTO. Passo 5: la tabella è letta troppo presto. 8 casi su 36 vanno da "passa" a "fermato" (vietato da 5.2).** Nel formato del passo 2
le funzioni e i `task` non sono ancora espansi: un registro scritto con un argomento `output` (`rf <= fv; setv(fv, x);`) non risulta scritto
dal processo, quindi "non è nella tabella" e ci si ferma. Il giro 3 aveva 36 su 36 perché la sua sonda usava la tabella solo dal
secondo giro; il piano la usa "in ogni giro". Prova (`fz.py n5 0 600`): 28 passano, 8 fermati (19, 52, 55, 370, 381, 447, 448, 597),
tutti su `fv`.
*Correzione provata:* leggere la tabella subito **dopo `llhd-inline-calls`**, prima di `llhd-mem2reg`: `T5` e `S1` passano ancora, gli 8 casi
passano, in tutto **36 su 36** (con la 2; 26 dei 36 anche con la 3).

**2. ALTO. Passo 4c: con i passi elencati `g5` si ferma, ma 5.1 lo vuole fra quelli che "devono passare".** Fra un giro e l'altro il piano fa
solo `llhd-sig2reg, cse, canonicalize, llhd-hoist-signals, …`. In `g5` il registro `l` è letto da un `always @*` sotto `if (DBG)`: finché quel
blocco non è abbassato `l` resta vivo, il secondo `llhd-deseq` non trasforma niente e dopo non gira più. Prova: `c/g5.v`, oggi 0 differenze,
"radice" alla lettera FERMATO ("operazione sconosciuta llhd.prb"); resta un `llhd.process`. Si ferma
anche con `r3.py` del giro 3 (06). La sonda di 05 passava perché in mezzo faceva altri passi (`P3`), che il piano non scrive.
*Correzione provata:* in 4c, prima di `llhd-sig2reg`, aggiungere `llhd-lower-processes, cse, canonicalize, llhd-remove-control-flow, cse,
canonicalize`. `g5` passa (0 differenze, 4 corse su 4).

**3. MEDIO. Passo 5: l'origine "segnale nostro `s<k>`" sparisce fra un giro e l'altro, e la tabella non serve più.** `llhd-sig2reg` (passo 4c)
sostituisce il segnale con la porta. Prova: `c/ck6.sv` (`logic ck; assign ck = clk;`, un registro morto nel blocco con reset asincrono): oggi 0
differenze, "radice" alla lettera FERMATO: nel giro 2 l'origine è la porta `clk`, la tabella ha solo `ck`. Usare comunque i numeri della
tabella sarebbe peggio: con `assign ck = ~clk` (`ck7.sv`) si legge 1 inversione contro 0, cioè un falso `negedge`.
*Correzione provata:* se l'origine è un segnale con una sola assegnazione continua, scrivere in tabella **anche** le origini a monte, fino alla
porta: `ck6` e `ck1` passano. Con `always @* ck = clk` (`ck2.v`, oggi passa) ci si ferma ancora: seguire anche quella copia, o scriverlo nella sezione 4.

**4. MEDIO. Sezione 5: la regola sui registri mancanti non si può soddisfare con una traduzione giusta.**
- *5.1:* "nessun registro non confrontato è ammesso", ma `g5` e le 2 forme "con un registro morto" hanno per costruzione un registro (`l`) che
  circt toglie. Prova: `g5` e `p1.v` (una delle 2), 0 differenze, `TOP.t.l` solo in Verilator. 5.1 sarebbe sempre falso, cioè piano B.
- *5.3:* "manca nel `.fnx` e un'uscita ne dipende = *diverso*". Prova: `c/k2.v` (reset asincrono, `if (DROP) drop <= a`, `DROP = 0`, `y = q[0] &
  ~drop`): 0 differenze oggi e con "radice", `drop` manca perché vale sempre 0. Sarebbe *diverso* e "0 diversi" cade, senza niente da correggere.
  Il giro 3 (06) diceva "o spiegato per nome": non è entrato nel piano.

*Correzione:* in 5.1 ammettere solo i registri morti di un elenco scritto prima. In 5.3 è *diverso* solo se in Verilator quel registro **cambia
almeno una volta**; se è sempre fermo si elenca come "costante". `r2`/`r3` del giro 3 restano presi (vanno da 0 al valore di reset).

**5. MEDIO. 5.3 B: "almeno 5 su 10 devono dare *diverso*, se no si cambiano gli ingressi" può fallire con tutto giusto, e cambiare gli ingressi
non serve.** Se i valori iniziali e di reset sono 0, o il reset asincrono è attivo alto da porta, il guasto **non cambia il programma tradotto**.
Prova (`guasto.py`, `ugu.py`): tre moduli tipici (`a0` reset basso a 0, `a1` stile `reg x = 0`, `a2` reset alto con valore 0x5a) danno 0
differenze con i guasti 2 e 3, e il `.fnx` ha **lo stesso hash** con e senza guasto. `a3` (reset basso, valore 0x5a) e `a4` (`s = 1'b1`) danno *diverso*.
Conto sui testi, indicativo (`conta.py`): su 402 moduli con reset asincrono o valore iniziale, 209 (52%) sono di quelli insensibili.
*Correzione:* prendere i primi 10 moduli per cui il guasto **cambia il `.fnx`** (basta confrontare i file) e tenere la soglia su quelli.

**6. BASSO. "Almeno metà dei bit di stato cambia" è impossibile per i chip con una memoria grande.** `axis_fifo` e `axis_async_fifo` (chip 14 e
15) hanno `DEPTH = 4096`: in 2000 tick si scrivono al massimo 2000 parole, il 48,8%; in B, con 1000 tick, il 24%. Sempre "poco provato".
Vale per almeno 7 dei 17 moduli a due clock (ne servono 3). *Correzione:* contare la metà sui registri; per le memorie, almeno una parola scritta e riletta.

**7. BASSO. `res` "come pezzo del nome" prende porte che non sono reset:** `resp_ready_i`, `mem_resp_valid_i`, `csr_result_*`. Nei testi 87 porte
di ingresso di 1 bit hanno `res` nel nome senza essere reset. *Correzione:* `res` solo come nome intero; `rst`, `reset`, `clear` come pezzo.

## I rilievi del giro 3
| Rapporto | Chiusi nel testo | Aperti di nuovo |
| --- | --- | --- |
| 05 (3) | 2 (verso misurato, stato che si muove), 3 (cartelle, 400-500) | 1: scelta giusta, ma tabella letta troppo presto, `g5` ancora fermo, origine persa → qui 1, 2, 3 |
| 06 (3) | 1 (prima del fronte e seme 2: provati, funzionano), 2, 3 | del rilievo 1, i punti 3 (guasti) e 4 (registro mancante) → qui 5 e 4 |

## Le sezioni della skill, in breve
- **Passo 0, ambito:** accettato, si riusa quello che c'è. **Architettura:** rilievi 1-3. Ordine giusto:
  `--ir-llhd → Modifica 1 → inline-calls → TABELLA (con le origini a monte) → resto → [deseq + Modifica 2 → abbassa i blocchi → sig2reg] × n`.
- **Codice e prestazioni:** nessun rilievo (24 ore: la somma torna). **Prove:** 4-7. **Guasti silenziosi:** nessuno. **In parallelo:** no.
- **Compiti:** T1 passo 5 (1, 3); T2 passo 4c (2); T3 regole di 5.1 e 5.3 (4-7). Poi un revisore nuovo.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | ISSUES OPEN (script gstack non eseguiti) | 7: 2 alti, 3 medi, 2 bassi |
| Outside Review | altra istanza, lanciata dal chiamante | Independent 2nd opinion | 0 | non lanciata da qui | - |

- **VERDICT:** NON PULITO; le correzioni tornano a un revisore nuovo. **UNRESOLVED** (deciso dal revisore, da rivedere): "diverso solo se in Verilator cambia" (4); 10 moduli scelti dove il `.fnx` cambia (5).

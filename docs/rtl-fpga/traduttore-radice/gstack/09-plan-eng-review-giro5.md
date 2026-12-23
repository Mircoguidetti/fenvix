# Giro 5: `plan-eng-review` sul piano "radice" (23/12/2026)

Oggetto: `../PIANO.md`. Istanza nuova, skill gstack applicata a mano (niente telemetria, Codex, domande, push).
**Verdetto: PULITO. 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI.** I 12 rilievi del giro 4 sono chiusi nel testo. Le correzioni del giro 4 non hanno
portato regole che danno valori sbagliati né criteri impossibili. I due bassi si correggono con una riga ciascuno.

## Cosa ha verificato / cosa NON ha verificato
Verificato (eseguito qui, `/tmp/rev_g5_gstack/`): la sonda del giro 4 con **tutte insieme** le regole nuove (tabella del verso dopo
`llhd-inline-calls` con le origini a monte, passi in più fra un giro e l'altro, senza `seq-reg-of-vec-to-mem`), confrontata con Verilator:
- i 26 file delle forme (2 semi, 300 tick, v2 e v0): 24 con 0 differenze, 2 fermi per i nomi doppi già previsti dal passo 6;
- prova a caso, solo casi che oggi passano: `fuzz_n5` 36 su 36, `mem` 60 su 60, `firmem` 40 su 40, `vicine` 40 su 40, `bersaglio2` 37 su 37;
- circa 40 file miei o dei giri prima; il controllo "costante / morto" provato forzando i registri in Verilator; conti sul testo dei 19 archivi.

NON verificato: gli altri casi a caso (i 685 che oggi passano non li ho rifatti tutti), i controesempi e i test di N5, il passo 6, i due PicoRV32,
`async_fifo`, PicoRV32 contro Verilator (qui solo i registri mancanti), i tempi della sezione 6. I chip pubblici non sono mai stati convertiti (vietato).

## Rilievi provati
**1. BASSO. R5 e sezione 4: manca un tipo di origine, e una riga della sezione 4 non è vera.** R5 chiude l'elenco delle origini a "porta, uscita di
un'istanza o registro", e "se l'origine non è nella tabella ci si ferma". Un segnale scritto da un blocco combinatorio non c'è.
- Prova: `c/ck8.v` (`always @* ck = clk;`) e `c/rx3.sv` (`always_comb ar = rst;`, usato come reset asincrono) **oggi passano** (0 differenze, 4
  corse su 4) e passano con la sonda, che accetta quell'origine. Con R5 alla lettera (`rplett/`) si fermano tutti e due: "passa → fermato",
  vietato da 5.2 e 5.3.
- La sezione 4 mette "clock copiato in un `always @*`" fra le forme che "oggi si fermano": `ck8.v` e `ck2.v` oggi passano. Con la sonda si
  ferma solo `ck2.v`, che in più ha un registro morto nel blocco con reset asincrono.
- Perché è basso: nei testi pubblici un solo modulo su 2.140 scrive in un blocco combinatorio un segnale usato come fronte (`rstgen_bypass`), e lì c'è una
  scelta fra due reset, forma che si ferma già oggi. Il criterio non ne risente.
- *Correzione:* in R5 aggiungere fra le origini "un segnale scritto da un blocco senza fronte"; nella sezione 4 scrivere "clock o reset copiato in un
  `always @*` insieme a un registro morto (oggi passa)", o seguire anche quella copia.

**2. BASSO. 5.3 B: "il guasto cambia il `.fnx`" non basta a dire che il guasto si può vedere.** Il piano dice che "con valori iniziali e di reset tutti 0
non cambia niente". Non è sempre vero: tolto il valore iniziale, circt toglie anche i registri che restano sempre a 0.
- Prova: `m/spare.v` (reset sincrono, tutto a 0, un registro scritto solo con `EN = 1`, di norma 0): il `.fnx` cambia (`17977a1037` contro
  `dc5a060955`, da 2 registri a 1) e il confronto dà 0 differenze in 2 corse su 2 da 1000 tick. Nessun ingresso può vederlo. È lo stesso fatto che
  il piano scrive in fondo alla sezione 3 per PicoRV32 ("8 registri in più, sempre 0, che oggi circt toglie").
- Perché è basso: per fallire servono 6 moduli così fra i primi 10; il danno è cambiare ingressi per niente, non un errore nascosto.
- *Correzione:* scegliere i moduli in cui il guasto cambia **un valore iniziale o il verso di un registro che resta nel `.fnx`**, non solo il file.

## I rilievi del giro 4
| Rapporto | Chiusi | Prova rifatta qui |
| --- | --- | --- |
| 07, 1 (tabella troppo presto) | sì | `fuzz_n5`: 36 su 36 passano, con dentro gli 8 casi che si fermavano |
| 07, 2 (`g5` fermo) | sì | `g5.v`: 0 differenze, 4 su 4 |
| 07, 3 (origine persa) | sì; resta la copia in `always @*` → qui 1 | `ck1`, `ck3`, `ck4`, `ck6`: 0 differenze |
| 07, 4 e 08, 2 (registri mancanti) | sì | `l` di `g5` e `ck2` forzato a caso per 200 tick: niente cambia (morto); un registro vivo forzato si vede al tick 0 o 1 (`vivo1-3.v`) |
| 07, 5 e 08, 3 (guasti sui 10 moduli) | sì, resta un caso raro → qui 2 | `spare.v` |
| 07, 6 e 08, 5 (memorie grandi) | sì | metà dei bit solo sui registri; per le memorie una parola scritta e riletta |
| 07, 7 (`res`) | sì | testo |
| 08, 1 (memoria con reset asincrono) | sì | `mra1`, `mra3`, `memrsta`: oggi diversi, "radice" fermi; con il passo rimesso di nuovo diversi (il guasto 7 si vede) |
| 08, 4 (`full_case` tenuto) | sì | `fc.v`: con l'attributo diverso, senza fermo. In PicoRV32 `mem_wordsize` riceve solo 0, 1 e 2 (righe 1493, 1861-1888): la regola vale |

## Le sezioni della skill, in breve
- **Passo 0, ambito:** accettato. Un modulo nuovo più le copie di banco e convertitore; si riusa quello che c'è. La seconda strada è scritta (sezione 7).
- **Architettura:** togliere `seq-reg-of-vec-to-mem` non costa niente nelle prove fatte: i 100 casi di `mem` e `firmem` rifatti passano ancora, così 4 memorie mie
  confrontate (byte, porta unica, blocco da 1.024 parole, FIFO). Una da 65.536 parole si converte in 1,3 s contro 0,5 (non confrontata). Rilievo 1.
- **Codice:** nessun rilievo. Le regole vincolanti separate dall'ordine dei passi vanno bene: l'ordine lo giudicano 5.1 e 5.2.
- **Prove:** rilievo 2. Il criterio "né costante né morto = diverso" si può soddisfare: due registri uguali non vengono fusi (`dup1-3.v`), e
  su PicoRV32 i registri mancanti che Verilator mostra (8) sono fermi in 1000 tick, e forzati non cambiano niente. Limite di quella corsa: con
  ingressi a caso il processore può fermarsi presto; la prova vera è con il firmware (5.2).
- **Prestazioni e conti:** 24 ore, 2.200 casi, 685 confrontati oggi, 64 file in 5.1, 7 guasti, 19 archivi: tornano tutti.
- **Guasti silenziosi rimasti:** nessuno trovato. **In parallelo:** no, un modulo solo.
- **Note, non rilievi:** (a) fra le eccezioni di 5.2 manca `full_case` non dimostrabile (diverso → fermato); in quelle prove nessun file di N5 o della
  fase 1 lo usa. (b) Una memoria oltre 16,7 milioni di bit fa fermare circt sulla costante 0 della Modifica 1; si ferma già oggi.
- **Compiti:** T1 una riga in R5 e una nella sezione 4 (1); T2 una riga in 5.3 B (2).

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 5 | CLEAR (script gstack non eseguiti) | 2 bassi |
| Outside Review | altra istanza, lanciata dal chiamante | Independent 2nd opinion | 0 | non lanciata da qui | - |

- **VERDICT:** PULITO per gstack; manca l'esito del revisore esterno. **UNRESOLVED** (deciso dal revisore, da rivedere): i due bassi si correggono senza cambiare la strada.

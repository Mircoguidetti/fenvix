# Giro 2: `plan-eng-review` sul piano "radice" (23/12/2026)

Oggetto: `../PIANO.md`. Istanza nuova, skill gstack applicata a mano (niente telemetria, Codex, domande, push).
**Verdetto: NON PULITO. 0 CRITICI, 2 ALTI, 6 MEDI, 4 BASSI.** La strada regge: le correzioni toccano ordine dei passi e criterio.

## Cosa ha verificato / cosa NON ha verificato
Verificato (eseguito qui, cartella `/tmp/rev_g2_gstack/`; sonda provvisoria con le correzioni del piano):
- le 27 correzioni del giro 1, una per una; i 25 file delle forme note con l'ordine corretto al rilievo 2: 23 con 0 differenze, 2
  fermati per il nome doppio che il passo 6 deve togliere;
- PicoRV32 (1000 tick, seme 1, con maschera); circa 55 file piccoli miei, oggi e con "radice";
- il **testo** dei 22 chip di 5.3 (letto, mai convertito) e i loro commit: 19 repo su 19 uguali alla tabella.

NON verificato: i 22 chip interi (vietato dal compito: il rilievo 1 si basa su file ridotti con lo stesso costrutto); il passo 6
(nomi); i 2.200 casi a caso; il firmware di PicoRV32; la stima totale.

## Rilievi provati

**1. ALTO. Il criterio 5.3 (almeno 5 chip che passano, 1 a due clock) non si può raggiungere: ne possono passare al massimo 3, e
nessuno a due clock.** In 19 chip su 22 c'è una forma che si ferma oggi e con "radice". Per 17 l'ho provata con un file ridotto o
con la stessa forma di un altro chip; per Ibex e CV32E40P lo dice già il piano.

| Forma che ferma | Chip | Prova |
| --- | --- | --- |
| filo (`wire`) assegnato a pezzi | 1, 4, 6, 7, 13, 14, 15, 16, 17, 19 | `m01`, `m06`, `m07`, `m13`, `c15b`, `c17`: "uso llhd.net.extract non previsto (Q1)" |
| `for` in un `always` o in una funzione | 2, 3, 10, 11, 20 (e 15) | `m02`, `m10`, `m11`, `m20`: "ciclo (for/while) in un processo (Q4)" |
| memoria scritta da due clock | 18 (`fifomem_dp.v`) | `c18`: "scritta da più di un blocco always … (D5)" |
| indice variabile su un array packed | 21 (`data_d[src_widx_i]`) | `c21`: "indice variabile fuori misura, H6-bis" |
| clock spento da un latch | 8, 9 | piano, sezione 5.3 |

Restano 5, 12 e 22. I quattro a due clock (15, 17, 18, 21) si fermano tutti. Controllo: `m05` e `m12` (forme dei chip 5 e 12) passano.
Righe: `serv_decode.v:217`, `axis_async_fifo.v:312`, `lfsr.v:372`, `i2c_master_top.v:318`, `riscv_lsu.v:489`, `axidma.v:618`.
*Correzione:* mettere "fili assegnati a pezzi" dentro il lavoro. Gli stessi file con `logic` al posto di `wire` danno 0 differenze (4
su 4: `m01`, `m07`, `c15b`, `c17`), quindi basta riscrivere `llhd.net.extract` come segnale nel formato intermedio. Può sbloccare 1, 6,
13, 17 (due clock) e forse 7. Aggiungere le ore alla stima (la mia, non misurata: 2-3 h). Come chip a due clock di riserva,
scriverne adesso un altro senza queste forme, oppure far valere l'`async_fifo` di 5.2. Va deciso **prima** di misurare.

**2. ALTO. Con l'ordine dei passi scritto nel piano PicoRV32 va da "passa" a "fermato", vietato da 5.2.** Il passo 4 toglie
`llhd-deseq` da `PASSI_CIRCT_OPT`; il passo 7 lascia il resto com'è. Ma `togli_coroutine_vuote` (`converti.py:51`) gira dopo il nostro
ultimo `llhd-deseq`: i processi che chiamano un `task` vuoto (`empty_statement`) diventano registri solo lì.

| Strada (PicoRV32) | Esito |
| --- | --- |
| oggi | 0 differenze, 142 registri |
| ordine del piano | **FERMATO**: "operazione sconosciuta llhd.prb alla riga MLIR 168" (7 registri mai nati) |
| `togli_coroutine_vuote` spostato prima del primo `llhd-deseq` | 0 differenze, 151 registri |

Anche `n/task_vuoto.v`: fermato, fermato, passa. *Correzione:* scrivere lo spostamento nel passo 4 e "circa 9 registri in più" (non 8).
Nello stesso passo mancano due cose. Fra un giro e l'altro servono `llhd-sig2reg,cse,canonicalize,llhd-hoist-signals,cse,canonicalize`:
ripetendo solo `llhd-deseq`, `n/r1.v` va da passa a fermato. E "finché nascono registri" si ferma troppo presto: in `n/r2.v` il
primo giro ne crea 0, il secondo 1. Regola: almeno 2 giri, stop quando il testo non cambia più.

**3. MEDIO. `(* full_case *)` resta sbagliato in silenzio, e il piano non lo dice.** `fc/full.v` (`t = 0; (* full_case *) case (1'b1)
s[0]: t=a; s[1]: t=b;`): DIFFERENZA, 0xa contro 0x0; `fc/full_ff.v` (registro): 0x22 contro 0x11. Uguale oggi e con "radice"; senza
l'attributo 0 differenze. Non è ALTO: è un limite già scritto (`FNX-IR.md:181`) e nessuno dei file scelti dei 22 chip ha l'attributo.
*Correzione:* applicare al testo unico la regola che esiste già in `g1-g2/programma.py:28-45` (si toglie; se senza si ferma, come
PicoRV32, si tiene e si avvisa), aggiungere il file a 5.1 e la forma alla sezione 4.

**4. MEDIO. 5.1 chiede che passi un file che i passi non possono far passare.** Contatore con `initial` e `always_ff` dentro
`` `ifdef VERILATOR `` (`/tmp/rev_gstack_piano/v/w1/d.sv`): oggi 0 differenze; con il testo unico circt-verilog dà errore "driven by
always_ff". Il piano esenta solo `$c`. *Correzione provata:* opzione `-W no-multiple-always-assigns` a circt-verilog: 0 differenze, 2
registri confrontati.

**5. MEDIO. Due guasti di 5.1 non provano quello che dicono.** Senza Modifica 1 i file `re_mai_scritta` diventano *fermati*, e nel
loro gruppo fermato va bene: nessun file fallisce, quindi 5.1 è falso e si va al piano B per un difetto della prova. Senza Modifica 2 il
controllo del segno ferma ogni file: il guasto è "visto" senza che nessuno veda un valore sbagliato. *Correzione:* `re_mai_scritta`
deve **passare**; il guasto 2 toglie il valore e lascia il segno; i guasti 2, 3 e 5 devono dare almeno un *diverso*.

**6. MEDIO. La regola dei bit X ha due buchi.** (a) "Cambiano solo i bit scritti `'bx`" è falso: `n/oob.v` (memoria di 6 celle,
indirizzo a 3 bit, nessun `'bx`) dà copie diverse in 60 tick su 200. (b) Un registro calcolato da un X resta *diverso* anche con
la maschera: `n/n6_x_derivato.v`, interprete 1, copia 0 e copia 1 a 0. *Correzione:* scrivere "bit `'bx` e letture fuori misura";
dire che la maschera vale anche per le uscite; in 5.3 aggiungere la causa "X scritto nel sorgente", contata a parte e mostrata a Mirco.

**7. MEDIO. "Solo prima del primo reset" non è vero per tutti i registri.** I 7 file con reset negato sono a posto (diversi solo al
tick 0, poi 0 differenze: 5.1 si può fare). Ma `n/s1.v` (un registro **senza** reset che somma quello con reset) resta diverso da
Verilator senza `--public-flat-rw` in 2000 tick su 2000. *Correzione:* l'avviso (passo 8) e la sezione 4 dicono "e i registri senza
reset che dipendono da lui possono restare diversi"; `s1` fra i limiti dichiarati.

**8. MEDIO. "Confrontati o elencati con il motivo" lascia passare un chip sbagliato.** `/tmp/rev_est_piano/c/n01_pezzi_nascosti.v`: il
convertitore di oggi parte da 0 invece di 6 e il confronto dice "0 differenze" (3 semi, 2000 tick), con quel registro non
confrontato. *Correzione:* in 5.1 nessun registro elencato, tutti confrontati; in 5.3 i motivi ammessi si scrivono ora, con una
quota minima di registri confrontati (proposta: 90%).

**9. BASSO. Esiti senza casella.** *Guasto* e *passa con maschera* non sono negli elenchi di 5.2 e 5.3; l'esito "forme riuscite, chip
non misurati abbastanza" non chiede 0 chip *diversi* e dice "confrontati" dove 5.3 dice "che passano". *Correzione:* guasto = non
ammesso; passa → passa con maschera ammesso solo se è così anche oggi; aggiungere "0 diversi".

**10. BASSO. Sezione 4 incompleta.** Mancano: memoria scritta da due `always` (chip 18), ritardi `<= #1` (`n/n1_ritardo.v`, fermato
oggi e con "radice"), `for` dentro una funzione (chip 20), indice variabile su un array packed (chip 21).

**11. BASSO. "Circa 850 casi, 0 regressioni con le correzioni" conta troppo.** Dai rapporti 01 e 02 i casi rifatti con le correzioni
sono 506; i 260 del revisore esterno erano con la sonda non corretta. *Correzione:* scrivere 506.

**12. BASSO. `unique case` e `priority case` fanno morire Verilator con ingressi a caso** (`fc/unique.sv`: "Assertion failed …
Aborting"). Li usano Ibex e CV32E40P. *Correzione provata:* `--no-assert` nel banco: 0 differenze in `unique.sv` e `priority.sv`.

## I rilievi del giro 1
| Rapporto | Chiusi | Chiusi a metà o riaperti |
| --- | --- | --- |
| 01 (15) | 1, 4, 5, 8, 9, 10, 11, 12, 13, 14, 15 | 2 → qui 2; 3 → qui 5; 6 → qui 4; 7 → qui 1 e 10 |
| 02 (12) | 1, 2, 3, 4, 6, 8, 9, 10, 11, 12 | 5 → qui 1; 7 → qui 5 |

Chiusi ma con un buco nuovo nel testo: 01/4 e 02/3 (qui 8), 01/5 e 02/4 (qui 6), 01/10 e 02/8 (qui 7), 01/15 (qui 9).

## Controllato e a posto
- Somma della stima (18,5 h), 2.200 casi e 685 confrontati, circa 47 file in 5.1; `--no-timing` assente in `-E` non cambia niente.
- Nomi nei generate annidati, senza nome e con escape: il banco li può leggere (`g[0].h[1].u.r`, `genblk1.h`).
- Memorie grandi: 2^18 × 32 bit passa e 2^19 × 32 si ferma, oggi e con "radice": nessuna regressione.
- `arst_i` di I2C attivo alto; dove gira: 4 processori, 15 GB, 56 GB di disco. Scelta del contenitore confermata.

## Le sezioni della skill, in breve
- **Passo 0, ambito:** accettato, con l'aggiunta del rilievo 1. Già esistente e da riusare: `converti2.py`, `abbassa.py`,
  `banco2.py`, `g1-g2/programma.py` (full_case), gli esiti in `n5-clock/fuzz/esiti/`.
- **Architettura** (rilievi 2, 3, 4):
```
file .v -> verilator -E -P -> testo unico -> circt --ir-llhd -> Modifica 1 -> [togli_coroutine_vuote: va QUI]
   |                                                                              |
   |                                    [passi intermedi + llhd-deseq + Modifica 2] x almeno 2 giri
   |                                                                              |
   +-> Verilator (riferimento) == confronto ==  Convertitore2 <- PASSI_CIRCT_OPT senza deseq <- controllo del segno
```
- **Qualità del codice:** nessun rilievo; il lettore che si ferma sulle righe sconosciute è la scelta giusta.
- **Prove** (rilievi 1, 5, 6, 7, 8, 9). Mancano in 5.1: `task_vuoto`, `r1`, `r2`, `full`, `s1`, `oob`, un filo a pezzi.
- **Prestazioni:** nessun rilievo; le memorie grandi vanno come oggi.
- **Modi di guasto silenziosi rimasti:** `full_case` (3) e registro non confrontato (8). Gli altri fermano o si vedono.
- **Fuori ambito:** cicli `for`, latch, memorie a due clock. **Lavoro in parallelo:** no, i passi sono in fila.
- **Compiti:** T1 ordine dei passi (2); T2 fili a pezzi e criterio 5.3 (1); T3 full_case (3); T4 opzioni di circt e del banco (4, 12);
  T5 guasti, X, elenchi, esiti (5-9); T6 testi (10, 11). Poi un revisore nuovo.
- **Riassunto:** architettura 3, codice 0, prove 6, prestazioni 0, bassi 3 (10, 11, 12). Voce esterna: non lanciata da qui.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | ISSUES OPEN (script gstack non eseguiti) | 12: 2 alti, 6 medi, 4 bassi |
| Outside Review | altra istanza, lanciata dal chiamante | Independent 2nd opinion | 0 | non lanciata da qui | - |
| CEO, Design, DX Review | - | - | 0 | - | non richieste |

- **OUTSIDE COVERAGE:** Codex non installato; nessun revisore esterno lanciato da questa istanza.
- **VERDICT:** NON PULITO. Le correzioni devono tornare a un revisore nuovo.

**UNRESOLVED DECISIONS:**
- (raccomandazioni "deciso dal revisore, da rivedere") Rilievo 1: fili a pezzi dentro questa prova (raccomandato) o criterio dei chip più basso
- Rilievo 6: come contare un chip diverso per un X scritto nel suo sorgente (raccomandato: a parte)
- Rilievo 8: quota minima di registri confrontati nei chip (raccomandato: 90%)

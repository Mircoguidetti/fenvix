**Esito: PULITO. 0 CRITICO, 0 ALTO, 4 MEDIO, 3 BASSO.**

# Giro 1: `plan-eng-review` sul piano "Misurare Verilator su lr10" (24/12/2026)

Oggetto: `../PIANO.md` di oggi, non ancora nel ramo (punta 0b3e1f19). Skill gstack 1.114.1.0 applicata a mano, senza domande: dove la skill chiede, ho scelto la raccomandazione e l'ho segnata "deciso da Claude, da rivedere". Il codice non esiste ancora: ho guardato solo il piano.

La strada regge. I 4 MEDI vanno corretti **prima** di scrivere il kit: toccano regole e prove che il piano vuole fisse prima di misurare.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:**
- **I due modi dei thread sono davvero diversi.** Con un processo legato a 2 CPU su 4, `hardware_concurrency()` dà ancora 4: quindi con `numactl` Verilator si ferma a "processor affinity already set" (`verilated_threads.cpp:153`) e non sposta i thread. La scelta automatica si accende solo se il programma chiama `threads(N)` (`verilated.cpp:3479`), come il piano prevede.
- **Le opzioni "guida"** sono quelle di `simulating.rst` r. 77-79. Le opzioni "articolo", il programma `mt-mm_32.hex` e `-Os` di serie sono quelli del Makefile di Parendi e di `verilated.mk`.
- **519 s e 7,2 GB** con 4 thread: c'è il log. I costi in euro, rifatti con 100 GB di disco, tornano (scarto massimo 0,01 €). Prezzi e immagine del 18/12 sono negli elenchi scaricati.
- **I tempi stanno nel tetto di 5 ore (STIMATO).** Qui clang `-O3` ha compilato 177 MB di lr10 in 384 s su 4 core, con altro lavoro acceso. Otto compilazioni fanno circa 18 ore di un core, cioè circa mezz'ora sul server. Le 45 corse, a 50-150 s l'una, fanno 40-110 minuti. La misura intera viene fra 2 ore e un quarto e 4 ore: "2 ore e mezza" è la parte bassa.

**NON verificato:** i numeri dell'articolo (arxiv.org è bloccato da questa rete); la velocità con più di 4 thread; se con i profili il numero migliore di thread cambia (il piano lo sceglie solo con "guida"); lr10 con "guida" fino in fondo; gli script AWS, che non ci sono ancora; il secondo parere di un'altra IA (Codex non c'è).

## Rilievi provati

**1. MEDIO (sicurezza 9/10). Se il tempo finisce durante il punto 3, la regola scritta butta via la misura.**
Prova: §3 dice "il kit salta **i passi che restano**" e "il numero vale **solo se il punto 4 è completo**". Se il tempo stringe al punto 3, fra i passi che restano c'è proprio il 4: si pagano fino a 17-20 € e il numero non vale. §7 invece dice che saltano solo i profili: le due regole non vanno d'accordo.
*Correzione:* tenere da parte il tempo del punto 4 e, prima di ogni configurazione, controllare che ci stia. Se non ci sta, si salta quella configurazione e si va al punto 4 con la migliore già misurata. Se mancano i profili, scrivere "numero minimo di Verilator, senza profili": la guida dà ai profili del compilatore un 5-15% (`simulating.rst`, Compiler PGO). Aggiungere questo caso ai guasti di §6.3.

**2. BASSO (10/10). "profilo-tutto" vuole due cose che il piano non scrive.**
Prova: su questa macchina, dove clang-18 è installato senza i pacchetti consigliati, `clang++ -O3 -fprofile-generate a.cpp` si ferma: `cannot find .../libclang_rt.profile-x86_64.a`. Il file sta in `libclang-rt-18-dev`, che è solo "consigliato" da `libclang-common-18-dev` (`dpkg -s`): un'installazione normale lo mette, una con `--no-install-recommends` no. Seconda cosa: la prova del 3×3 in `/tmp/s3` si è fermata con `undefined reference to __llvm_profile_instrument_memop`, perché `-fprofile-generate` mancava nel collegamento finale. La guida lo chiede (`-LDFLAGS`). Se succede, §7 "elimina" la configurazione e il Verilator migliore esce più lento del vero. È BASSO perché §6.2 lo vede prima di spendere.
*Correzione:* scrivere nel piano `libclang-rt-18-dev`, `llvm-18` (per `llvm-profdata`) e `-fprofile-generate` anche in `LDFLAGS`; controllarli all'inizio di `bench.sh`.

**3. MEDIO (10/10). Un profilo che non vale passa in silenzio.**
Prova: su un chip piccolo ho dato a Verilator il profilo di un disegno diverso, con `-Wno-fatal` come in `corsa_a4.sh`. Risposta: `PROFOUTOFDATE ... 4 of 4 mtasks had no data`, ma esce con **0** e scrive il modello. La guida dice che in quel caso usa le stime di prima (`warnings.rst`, PROFOUTOFDATE). Anche g++ con `-fprofile-use` e nessun profilo dà solo un avviso ed esce con 0. Quindi "profilo-thread" può essere "guida" con un altro nome: ciclo e impronte tornano lo stesso, e §6.3 non ha questo guasto.
*Correzione:* se nel log c'è `PROFOUTOFDATE`, o un avviso di profilo mancante o vecchio del compilatore, la configurazione è fallita. Aggiungere a §6.3 il guasto "profilo sbagliato".

**4. MEDIO (9/10). Con 48 thread la regola non si può applicare su due macchine su tre.**
Prova: §2 chiede "un core vero per thread" anche a 48, ma §4 dà 32 core veri a c7i e c8i. Con `numactl -C0-47`, come nel Makefile di Parendi, 16 core avrebbero due thread. Anche la scelta automatica smette di dare un core a testa: 47 thread sono più di 32 core (`verilated_threads.cpp:230`, `num_threads <= cores.size()`). Inoltre, se si aggiunge il 64, il piano non dice quante corse fa né se entra nella finale. Queste scelte si farebbero a macchina accesa.
*Correzione (deciso da Claude, da rivedere):* su c7i e c8i thread fino a 32, più il 48 solo con la scelta automatica. Su c8a mettere il 64 nella lista fin dall'inizio, senza "se vince il 48".

**5. MEDIO (8/10). La prova gratis su lr10 non dice con quale configurazione si fa.**
Prova: §6.1 dice "lr10 compilato qui con 2 e 4 thread" e basta; le cinque configurazioni si provano solo sul 3×3 (§6.2). Ma tutto il giro largo e la finale (§3, punti 1 e 2) usano solo "guida". La guida di Verilator avverte che `--x-assign fast --x-initial fast` "may increase the risk of reset bugs" (`simulating.rst` r. 80-82). La corsa già salvata di lr10 usava altre opzioni (`--x-assign 0`, g++). Se "guida" sbaglia su lr10, la regola 5 la elimina, cadono tutte le 28 corse dei punti 1 e 2 e non resta un modo per scegliere i thread.
*Correzione:* scrivere in §6.1 che le due prove si fanno con "guida" (clang, `-O3 -march=native`), fino al ciclo 451.524 e alle impronte.

**6. BASSO (10/10). Il 3×3 ha 6 core, non 10, e non ha un risultato atteso.**
Prova: `TilePRCIDomain` compare 6 volte nel Verilog del 3×3 e 97 in quello di lr10. Lo dicono anche `PIANO-v4.md` r. 60 e `luce-giro4/RISULTATO.md` r. 53 (N × N − 3). Inoltre il ciclo 451.524 e le impronte salvate valgono per lr10: per il 3×3 il piano non dice con che cosa si confronta.
*Correzione:* scrivere 6 core e fissare il riferimento del 3×3 con una corsa a 1 thread, opzioni "articolo", salvata prima delle altre.

**7. BASSO (9/10). Ci sono due definizioni del numero.**
Prova: §3.4 dice che il numero è la mediana delle 5 corse nuove; §3.8 dice che per il 5,5× vale "il più alto di tutti". Esempio: al punto 3 A fa 10,3 e B 10,2; nelle 5 corse nuove A fa 10,1. Per la regola 4 vale 10,1, per la 8 vale 10,3. `choose.py` e `choose.awk` potrebbero scegliere diverso.
*Correzione:* in §3.8 scrivere "il più alto fra il numero del punto 4 e 9,27 kHz; se si misurano più macchine, il più alto dei loro numeri".

## Le parti della skill
- **Portata:** accettata com'è. I file nuovi sono circa 10, sopra la soglia di 8, ma la parte AWS copia una forma già provata e i doppi conti sono una regola del progetto. *Deciso da Claude, da rivedere.*
- **Esiste già e si riusa:** `n4-memoria/a4/` (preparazione e impronte), `verilator-veloce/` (mediana e thread fissati), `core-v4-shell/aws/` (freni, raccolta, AWS finto).
- **Architettura:** rilievi 1 e 4. **Qualità:** 7. **Prove:** 2, 3, 5 e 6. **Prestazioni:** nessun altro rilievo.
- **Fuori:** UVM, 97 core al lavoro, scelta della macchina (la fa Mirco a kit chiuso).
- **Lavoro in parallelo:** no, i pezzi dipendono da `bench.sh`: uno alla volta.

```
prepara -> compila "guida" x N thread -> giro largo -> finale -> altre 4 configurazioni -> 5 corse nuove -> console
              [5]                          [4]                     [2] [3]    tempo finito? [1]    [7]
```

| Guasto possibile | Prova prevista | Si vede? |
| --- | --- | --- |
| impronta sbagliata, corsa infinita, compilazione fallita | sì (§6.3) | sì |
| tempo che finisce al punto 3 | in parte | sì, ma il numero è perso (rilievo 1) |
| profilo non usato | **no** | **no, in silenzio** (rilievo 3) |
| quota occupata, altra macchina accesa | sì (§6.4) | sì |

## Lavori da fare
- [ ] T1: regola del tempo con il punto 4 garantito, e il suo guasto (rilievo 1)
- [ ] T2: pacchetti e opzioni dei profili, e controllo all'inizio (rilievo 2)
- [ ] T3: profilo non usato = configurazione fallita, e il suo guasto (rilievo 3)
- [ ] T4: lista dei thread per macchina (rilievo 4)
- [ ] T5: prova di lr10 con "guida" (rilievo 5)
- [ ] T6: 6 core, riferimento del 3×3, una sola definizione del numero (rilievi 6 e 7)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN (non salvato nel registro gstack) | 7 rilievi, 1 guasto silenzioso |
| Outside Review | Codex | Secondo parere | 0 | non disponibile | – |

- **OUTSIDE COVERAGE:** Codex non installato, nessun secondo parere.
- **VERDICT:** PULITO per la regola del progetto (zero CRITICO e ALTO). Correggere i 4 MEDI prima di scrivere il kit.

NO UNRESOLVED DECISIONS

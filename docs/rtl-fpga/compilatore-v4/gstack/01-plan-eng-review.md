# Revisione tecnica del piano del compilatore v4, giro 1 (skill gstack `plan-eng-review`, 23/12/2026)

Bersaglio: `docs/rtl-fpga/compilatore-v4/PIANO-compilatore-v4.md` (ramo `claude/agenti`, commit ee3cedcd più il piano non ancora in git).
Skill seguita dai file (`SKILL.md` e `sections/*.md`), senza avvio, telemetria, registri né domande: le scelte sono rilievi con una correzione proposta.

**Esito: NON PULITO. 0 critici / 1 alto / 4 medi / 4 bassi.** L'impianto del piano regge (due tempi, pezzi riusati, prove). L'alto si corregge con poche righe.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** letti il piano, il codice e i contratti che cita. Fatte quattro prove piccole in `/tmp/rv-gs1` (`parole.py`, `banco.py`, `statico.py`, `posti.py`; pochi
  secondi l'una, non salvate nel repository). Riletti i JSON di `o8-memorie/risultati/`.
- **NON verificato:** nessun chip grande ricompilato (limite di 1 minuto e 2 GB). KaHyPar non usato: nelle prove le divisioni sono date a mano.
  Il revisore esterno è un altro lavoro del giro: qui non c'è.

## Rilievi

### A1. ALTO: togliere le parole non lette con `togli_non_lette` più `unisci` dà valori sbagliati, e il modello non se ne accorge
Sezione: architettura. Fiducia 10/10. Piano §1 ("si allarga") e §3.3 ("resta il posto del padrone, come fa già `unisci`").
- `lr10-fnxir/pezzi_lr10.py` r. 134-136 **accorcia** la lista: `resta = [x for x in d['parole'] if x in letti]`, poi `d['parole'] = resta`.
- `fase2/compilatore/compila_fpga.py` r. 118-120 ricava il numero della parola **dalla posizione nella lista**: `for j, posti in enumerate(v['parole'])`, poi `caselle[o][(rn, j)]`.
- Finora non si è visto perché `pezzi_lr10.py` non chiama mai `unisci` (lo dice nella sua intestazione).

**Prova** (`parole.py`): registro da 48 bit nella FPGA 0; la FPGA 1 ne legge solo la parola 2 (bit 32-47). L'unica parola rimasta diventa la "0" e riceve la casella della parola bassa.

| Ciclo | Uscita giusta | Com'è oggi | Con le due funzioni insieme |
| --- | --- | --- | --- |
| 0 | 3 | 3 | **1** |
| 1 | 37.306 | 37.306 | **45.558** |
| 2 | 24.347 | 24.347 | **7.381** |

Diverse in 5 cicli su 5, senza nessun errore del modello: anche la copia sbagliata è uguale alla parola 0 del padrone, quindi il controllo delle copie passa. P2 lo vede solo se il
generatore fa quel caso; P5 com'è scritta non lo vede.

**Correzione:** la parola tolta lascia il suo posto vuoto, il numero non cambia mai (lista di coppie numero-parola, o `None`). Scriverlo in §3.3. Aggiungere a P2 un caso fisso (registro da 3 parole, letta solo l'ultima,
poi solo quella in mezzo), a P5 "ogni destinazione riceve la parola che la mappa dice", a P6 il guasto "indice accorciato".

### M1. MEDIO: `ripara` "con il tetto giusto" riempie la parte della rete, e ritardare i `SEND` lì non serve
Sezione: architettura. Fiducia 9/10. Piano §3.6.
- `registri.py` r. 184-186 accetta un core d'arrivo guardando un totale solo. Chi si sposta e legge una parola di stato rimasta altrove crea una **copia** nella parte della rete del core d'arrivo.
- Una copia occupa il registro per tutto il Vcycle (`compila_v2.py` r. 90: le copie sono `fissi`; anche `scambio.py` r. 68: "più uno fisso per copia"). Ritardare i `SEND` non la toglie.

**Prova** (`banco.py`): `ripara` vera, con il tetto a 1.792 contato sui soli registri della pipeline; 1.500 registri, ognuno con un lettore; k 4.

| | Core 0 | Core 1 | Core 2 | Core 3 |
| --- | --- | --- | --- | --- |
| pipeline / rete dopo `ripara` | 1.396 / 0 | 1.039 / **341** | 1.036 / **350** | 1.037 / **345** |
| di cui copie fisse | 0 | 341 | 350 | 345 |

Una divisione che ci sta esiste: registro e lettore insieme danno 1.127 / 0 in tutti e 4 i core (stesso programma di prova). Con le regole del piano si finirebbe in "errore", non in un programma sbagliato: per questo è medio.
Il rimedio della pipeline serve proprio dove c'è P7: nelle compilazioni del 64 core a k 96 salvate da O8 i core oltre un limite sono 6 e 8, con 1.890 e 1.986 registri di pipeline
(`o8-memorie/risultati/c64/k96-N0-s2.json`, `-s3.json`). Il §3.3 può abbassarli: di quanto non è misurato.

**Correzione:** nel rimedio della pipeline due conti e due tetti per il core d'arrivo (copie e arrivi contro 256); spostare insieme chi scrive il `next` e chi legge la parola; rete piena di copie = stesso rimedio,
non il ritardo; un numero massimo di giri fra i due rimedi, poi errore. Caso qui sopra in P6. La stima di 1 g va riguardata: non basta cambiare un tetto.

### M2. MEDIO: il piano controlla k, ma il programma chiede un toro intero, più grande di k
Sezione: architettura. Fiducia 9/10. Piano §3 (riga di comando), "Parametri" (F, k, N, L, R, Rn, P, semi: mancano NX e NY), §3.7, P8.
- Il toro lo sceglie `dividi.py` r. 211-214 (uguale in `ridividi.py` r. 101-104 e `o8.py` r. 185-188): il quadrato più vicino. k 96 → 10 × 10 = **100** posti; k 331 → 19 × 18 = **342** posti.
- Il caricatore v4 vuole NX e NY **uguali** a quelli del core costruito (`carica4.py` r. 290, `PROGETTO-core-v4.md` §2.7), e l'RTL costruisce tutti gli NX × NY core (`fnx4_macchina.sv` r. 164).
- I posti vuoti non si possono lasciare fuori dalla sintesi: cambiano a ogni compilazione. Prova (`posti.py`, `o8.posti` vera, k 96, N 4, tre traffici): vuoti 63, 66, 79, 89; poi 5, 21, 35, 43; poi 13, 49, 50, 59.
- A volte si usano anche più di k core: a k 126 fino a 129 (`o8-memorie/risultati/usati.tsv`).

**Conseguenze:** un core v4 da 96 core costruito 12 × 8 (la forma grande delle sue prove) rifiuta ogni programma fatto con `--k 96`, e non c'è un'opzione per chiederlo. In P8 "sta nei limiti" passerebbe con un
programma da 342 posti, mentre i core che stanno in una FPGA sono 331 (caso prudente, `RISULTATI-O8.md` §3): 11 in più.

**Correzione:** NX e NY parametri, con k ≤ NX · NY; se k è minore, i posti vuoti sono una lista fissa, uguale per ogni FPGA e ogni seme, come già i core con memoria. Controllo in P5. Per P8 scegliere un toro
che ci sta (18 × 18 = 324) o dichiarare i 342 posti.

### M3. MEDIO: `scrivi_file` non "rifiuta un programma sbagliato", e lr10 non lo controlla nessun altro
Sezione: prove. Fiducia 10/10. Piano §3.9, P5, P8.
`modello_rif.scrivi_file` (r. 253-258) fa solo i controlli del caricamento: campi, parti del banco, posti doppi, lunghezza. Le regole sui tempi le vede solo la corsa.

**Prova** (`statico.py`): tre programmi vietati, tutti e tre scritti senza errore. Il modello li ferma solo eseguendoli:
- una lettura con la scrittura in volo;
- un effetto dopo VCPL ("visibile al ciclo 14, dopo VCPL = 5");
- due arrivi nello stesso core nello stesso ciclo.

P5 elenca banco, `LLD`/`LST`, lunghezza e `XSEND`, non i tempi. P8 chiede solo "sta nei limiti": lr10 non si esegue. Il chip più grande avrebbe quindi un VCPL preso da un programma mai controllato, con calendario, registri e rimedi nuovi.

**Correzione:** togliere la frase dal §3.9. In P5 aggiungere le regole che si vedono senza eseguire, perché il programma è fisso: letture e scritture in volo, effetti entro VCPL, collegamenti e arrivi. Si parte da
`quota-scambio/verifica.py`. Passare P5 anche sul programma di P8.

### M4. MEDIO: la regola di P8 può dire "non costa" quando costa, e metà della domanda ha già la risposta
Sezione: prove. Fiducia 9/10. Piano §4, "Regola scritta prima di misurare".
- **Confronto non pari.** Il 2.570 di O8 è senza spostamento di alberi (`o8-memorie/lr10.py` r. 57: `sposta=False`) e con le parole non lette ancora dentro. `compila4.py` fa lo spostamento (§3.8, −2,5 % sulla FPGA 1 di
  lr10, RIPORTATO in `RISULTATI-O8.md` §2), toglie le parole e prende il migliore di 3 semi. Un costo vero del 7 % con uno spostamento da −2,5 % esce a circa +4,3 %: sotto il 5 %, quindi "non costano".
- **Sotto la soglia non si separano i due pezzi:** se la divisione in due passi guadagna e il banco costa, si scrive che nessuno dei due costa.
- **Il banco diviso da solo ha già la risposta.** I registri si scelgono dopo il calendario (`compila_v2.py` r. 10) e cambiano il VCPL solo se un core supera un limite. A k 331, N 4, seme 1, `core_oltre_v2` è 0 in tutte e 8 le FPGA
  (`risultati/lr10sm/p*-k331-N4-s1.json`: al più 645 di pipeline e 234 di rete). Quindi con la divisione in un passo il VCPL resta 2.570.

**Correzione:** citare quel dato e chiudere la metà sul banco. Per i due passi confrontare la stessa catena con un passo e con due, stessi semi, tutte e due senza spostamento, sempre (non solo sopra la soglia). Il numero finale con lo spostamento si scrive a parte.

### B1. BASSO: 31.918 e 3.074 sono di due macchine diverse
Piano §3.1. 31.918 è a **320** core per FPGA, 3.074 a **266** (`RISULTATI-LR10.md` §4). A 320 core il confronto è 31.918 contro **2.607**. Correzione: cambiare il numero.

### B2. BASSO: i 282 cicli su 2.602 sono senza O8
Piano §4. `RISULTATI-O8.md` §1, FPGA 5 a k 331: 2.602 (2.570-2.852) è la colonna "senza O8". Con N 4, la forma di P8, i tre semi danno 2.570 / 2.843 / 2.568: 275 cicli su 2.570. Correzione: usare questi.

### B3. BASSO: P7 non dice quale VCPL va bene
Piano §4. "Sta nei limiti e dà lo stato giusto" passa anche se il VCPL raddoppia, e non è scritto con quale N si corre. I confronti ci sono già: O8 a k 96 senza impacchettare i contatori, 5.689 (5.135-5.969).
Correzione: scrivere N e una soglia prima di misurare.

### B4. BASSO: P1 chiede l'uguaglianza anche dove non ci può essere
Piano §4. Il compilatore della fase 2 ripara sopra 2.048 registri in tutto, il nuovo sopra 1.792 di pipeline. In mezzo il nuovo sposta istruzioni e il vecchio no. Caso vero: Gemmini a k 80, seme 1, 1.997 di pipeline e nessun riparto
(`risultati/gem/k80-N0-s1.json`). Correzione: "uguale se nessun rimedio è partito", con il conto dei casi in cui è partito.

## Le sezioni della skill

**Perimetro.** Accettato com'è. I moduli nuovi sono 6-7 più le prove: la soglia della skill (8 file) scatta, ma ognuno ha un lavoro suo. *Deciso da Claude, da rivedere.* I due tempi sono giusti: la prima parte serve con qualunque D4.
Somme della stima ricontrollate: 7,5 + 7,5 = 15; 10 + 1 + (1-1,5) + (1-1,5) = 13-14.

**Architettura** (A1, M1, M2). Due forme confrontate:
1. moduli per passo, come nel piano;
2. un solo file che sostituisce a caldo le funzioni della fase 2 (come `o8.misura` e `compila_v2`): meno codice, ma due tetti e due passi vogliono cambi dentro `ripara` e `compila_k`.

Scelta: la 1, con P1 che tiene legati i due compilatori. Attenzione: la sequenza di `compila_fpga.py` r. 209-257 è già riscritta in `prepara.py` e `pezzi_lr10.py`; `fronte.py` è la terza copia, e P1 deve coprirla con F > 1.

```
chip.fnx -> morti -> catene, letture anticipate, divisione fra FPGA -> pezzi 0..7
                                                                        |  legalizza, bilancia, LUT (una FPGA per volta)
      parole lette da ogni FPGA  <------ servono TUTTE le FPGA ---------+
             |  A1: il numero della parola non deve cambiare
             v
  per FPGA e per seme: due passi -> memorie 1 su N -> posti sul toro (M2) -> lista.cpp -> registri (M1: pipeline <-> rete)
             v
  scelta del seme -> spostamento -> documento -> scrivi_file (M3: non guarda i tempi) -> modello v2
```

**Qualità.** Nessun rilievo in più. Bene: errore con il motivo di ogni seme, elenco dei nomi tolti, niente numeri fissi (tranne M2).

**Prove** (M3, M4, B3, B4).

```
morti.py       [P4] uguale a togli_morti.py   [P4] chip con e senza
parole         [P2] a caso                    [BUCO A1] registro di più parole letto in parte
dividi4        [P1] un passo, N 1             [P2] N 2 e 4       [BUCO M2] toro dato, posti vuoti fissi
registri4      [P1] senza rimedi [P5] parti   [BUCO M1] rete piena di copie, i due rimedi insieme
documento      [P5] campi                     [BUCO M3] tempi, su un programma che non si esegue
VCPL           [P8] regola da rifare (M4)     [B3] P7 senza soglia
```

**Prestazioni.** Nessun rilievo. Conto per P8: 24 compilazioni (8 FPGA × 3 semi) da 80-132 s e 4,1-5,6 GB l'una (JSON di O8), due alla volta: circa 25 minuti più il passo in più di KaHyPar, che su lr10 non è misurato.

**Cosa può andare storto.** Un solo caso è silenzioso: A1. M1 e M2 finiscono con un errore chiaro; M3 è silenzioso solo per lr10.

**Fuori perimetro:** la seconda parte (ferma fino a D4), V = 2, sintesi, runtime.

**Lavoro in parallelo:** prima `fronte` e parole (A1); poi `dividi4` e `registri4` insieme; poi scelta, documento e prove. P5 lo può scrivere un altro fin da subito.

## Cose da fare
- [ ] **T1 (prima del codice)** §3.3: il numero della parola resta fisso; casi in P2, P5, P6 (A1).
- [ ] **T2 (prima del codice)** §3.6: due tetti, copie, giri massimi, stima (M1).
- [ ] **T3 (prima del codice)** §3: NX, NY e posti vuoti fissi; P8 con un toro che ci sta (M2).
- [ ] **T4** §3.9 e P5: regole sui tempi, anche su lr10 (M3).
- [ ] **T5** §4: regola di P8 a parità di catena; dato già noto sul banco (M4).
- [ ] **T6** numeri e soglie (B1, B2, B3, B4).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN (non registrata: registri vietati) | 9 rilievi: 0 critici, 1 alto, 4 medi, 4 bassi |
| Outside Review | altro lavoro del giro | Seconda opinione | 0 | non fatta qui | — |

- **VERDICT:** **NON PULITO.** Serve un altro giro dopo le correzioni.

**UNRESOLVED DECISIONS:**
- M2: quale toro per 96 e per 331 core.

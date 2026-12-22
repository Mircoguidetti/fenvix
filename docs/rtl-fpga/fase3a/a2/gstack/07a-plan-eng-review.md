# A2, piano v7: `plan-eng-review` del giro 7 (revisore indipendente, 21/12/2026)

Oggetto (fisso): `docs/rtl-fpga/fase3a/a2/PIANO-A2.md` v7 e la regola del verdetto scritta come programma,
`lab/rtl-fpga/fase3a/a2/verdetto.py`, con la prova `lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` e i mutanti
`lab/rtl-fpga/fase3a/a2/mutanti_verdetto.py` (uscita salvata in `lab/rtl-fpga/fase3a/risultati/a2-mutanti-verdetto.txt`).
Modifiche del giro: `git diff ead813e4 75725ed0` (HEAD `fc7515e8`, che per questi file è uguale a `75725ed0`).
Le righe "r." sono del piano v7, "v." di `verdetto.py`, "p." di `prova_verdetto.sh`.
Ho letto solo i file e i rapporti del giro 6 (`06-`, `06b-`, `06c-`); non ho letto `gstack/07*.md` dell'autore.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove eseguite** (programmi e ingressi in `/tmp/a2-rev7a/`, comandi in fondo):
  - `bash a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0, 56 s;
  - `python3 -I a2/mutanti_verdetto.py 4`, rilanciato da me: `mutanti presi: 47 su 47`, uscita 0, gli stessi 47 del
    file salvato;
  - 6 mutanti miei in più (`miei_mutanti.py`): 4 presi, 2 sfuggono ma cambiano il numero "per caso" di 0,3-1,8 punti;
  - ogni rilievo del giro 6 (`06`, `06b`, `06c`) uno per uno, sul diff `ead813e4..75725ed0`;
  - il numero "per caso" con una simulazione mia, scritta da capo in numpy dal testo del piano (`mio_nullo.py`, 400.000
    prove per riga, tre leggi del rumore), e quanto cambia il numero stampato perché sa e sb vengono da 3 valori
    (`stima_rumore.py`);
  - `verdetto.py` su 6 ingressi miei (i due casi della prova sul "per caso", oggi (a) con 3 VCPL uguali con e senza
    rumore del seme, `obiettivo_hz` senza valore, una cartella al posto del file, `1e400`);
  - nel codice: le formule `lo` e `hi` di `fase3a/conto/otto.py` (r. 22, 26, 135-137), il percorso della divisione in
    `fase2/compilatore/compila_fpga.py` (r. 213, 229) e `dividi_fpga.py` (r. 58, 184-190).
- **NON verificato:** nessuna compilazione (il compito non le chiede); se a0 è davvero uguale a oggi (b) con il seme 1
  (si vede solo con due compilazioni; il codice va in quella direzione, aperto 1); quanto valgono davvero sa e sb sul
  64 core (si sa solo dopo il passo 4); `impacchetta.py`, `uguali.py`, `misura.py`, che non esistono ancora.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 1, BASSO 2.**

- **MEDIO 1:** con oggi (a) senza rumore d'ordine il piano dice che il "per caso" sale verso il 18 %, ma il programma
  stampa 10,0 % (o 0,0 %); con il rumore solo in A2 il valore giusto è 17-23 %.
- **BASSO 1:** passo 3, quattro controlli dichiarati sono ancora senza un mutante (uscite, operazione o larghezza di
  un nodo, larghezza / valore iniziale / `interno` dei registri che non sono contatori).
- **BASSO 2:** passi 4-5, `misura.py` (passo 4) deve scrivere i t_x `lo` e `hi`, che vengono da `otto.py` con
  l'opzione del passo 5. Il passo 4 non lo dice.

## 1. I rilievi del giro 6 sono chiusi?

Sì, tutti. Due correzioni hanno lasciato un pezzo nuovo, che conto come rilievo nuovo (MEDIO 1, BASSO 1).

| Rilievo del giro 6 | Chiuso? | Prova |
| --- | --- | --- |
| 06 MEDIO 1 ("per caso" quasi costante, non prudente) | **chiuso** | v. 144-176: sa da oggi (a), sb da oggi (b), A2 (a) sulla divisione q1 di oggi, A2 (b) su divisioni nuove, come chiedeva D1. Il programma dà 5,2 % (sb = 0) e 9,6 % (sb = 4 sa), la mia simulazione numpy 5,24 % e 9,58 %, il `nullo.py` del giro 6 5,3 % e 9,5 %. Il testo nuovo sul caso "ordine senza rumore" ha però un errore: MEDIO 1 |
| 06 BASSO 1 (nessun caso "solo (b)" e "tutte e due, vince (b)") | **chiuso** | p. 93-100 (casi 10 e 11); i mutanti M19 (`solob.txt`) e M8 (`dueb.txt`) sono presi |
| 06 BASSO 2 (`nan` passa) | **chiuso** | v. 89-90 `math.isfinite`; p. 131-134, 9 righe sbagliate; M14c preso (`'nan 8000 14000' non si ferma con 2 (rc=1)`) |
| 06 BASSO 3 (B1 sotto il piano B) | **chiuso** | r. 221-224: "B1 è già dentro il verdetto ... Non è quindi un piano B a parte", con la nota per il compilatore |
| 06 BASSO 4 (chi scrive l'ingresso; campi in due programmi) | **chiuso** | r. 154: "Margini, campi del rumore e verdetto li fa solo `a2/verdetto.py`: `a2/misura.py` scrive per ogni compilazione la riga". Resta un buco di ordine fra i passi 4 e 5: BASSO 2 |
| 06 aperto 1 (l'ordine da solo può non fare rumore) | **chiuso** | r. 108-111: anche in oggi i nomi dei contatori cambiano nei due ordini mescolati; v. 198-201 avvisa con 3 VCPL uguali (M36 preso). La frase sul 18 % è sbagliata: MEDIO 1 |
| 06 aperto 2 ("per caso" per k, non per il verdetto) | **chiuso** | r. 136-137 "fra il quadrato del numero e il numero stesso". Il limite alto vale sempre (passare a k 80 e a k 96 non è più probabile che passare a un k); quello basso vale con k 80 e k 96 legati nello stesso verso, come qui (stesse divisioni e stessi FNX-IR) |
| 06b MEDIO 1 (12 mutanti seri sfuggono) | **chiuso** | i 15 mutanti di 06b sono tutti nella lista: `meglio_vs_min` = M23, `campo_media` = M32, `campo_2di3` = M33, `peggio_vs_max` = M25, `solo_k80` = M9b, `unita_ciclo` = M21 (ciclo × 1,01, più stretto di × 1,2), `oggi_b_no_a0` = M7, `scegli_max_first` = M15, `scegli_leggero` = M10, `scegli_media` = M15b, `scegli_tie2_rev` = M3, `both_a` = M8, `meglio_ge` = M1, `peggio_le` = M2, `scegli_tie_b` = M4. Rilanciati: tutti presi |
| 06b MEDIO 2 (passo 3, controlli senza mutante) | **chiuso** per i 4 mutanti chiesti | r. 185-189: valore iniziale di un registro nuovo, due `memw` scambiate, un intero cambiato, il next di un registro che non è un contatore. Altri controlli dichiarati restano senza mutante: BASSO 1 |
| 06b BASSO 1 (`nan`, `inf`) | **chiuso** | come 06 BASSO 2; anche `inf` e `-inf` (p. 131-132) |
| 06b BASSO 2 (tempo per ciclo contro margine) | **chiuso** | r. 97-100: si decide col margine, con il perché |
| 06b BASSO 3 (dichiarazioni `reg` e `mem`) | **chiuso** | r. 174-175, e il mutante "profondità di una memoria" (r. 189) |
| 06b aperto (copia giusta ma morta) | **chiuso** | r. 176-180 (mappa unica dalle radici all'indietro) e il mutante a r. 188 |
| 06b aperto (formule di TX_LEGGERO e TX_PESANTE) | **chiuso** | r. 138-140 contro `otto.py` r. 22, 26, 136-137: `lo` con K = 1,0, ΔS = 0 e un'attesa L_r; `hi` con K = 1,5, ΔS = 404 ns e due attese L_r. Uguali |
| 06b aperto (a0 = oggi (b) con il seme 1) | **non toccato**, resta aperto (non era un rilievo) | aperto 1 sotto |
| 06c R1 ALTO (`nan`, `inf`, t_x negativi) | **chiuso** | v. 89-92; M14b, M14c, M20 presi; `1e400` → `numero non finito`, uscita 2 (mia prova) |
| 06c R2 MEDIO (8 mutanti su 21) | **chiuso** | i 21 mutanti di 06c sono M1-M21 della lista; rilanciati: tutti presi |
| 06c R3 BASSO (traceback invece di uscita 2) | **chiuso** | v. 51-54, 58-63, 70-73; p. 135-138; mie prove: `obiettivo_hz` senza valore → `obiettivo_hz non valido`, uscita 2; una cartella → `non si legge`, uscita 2 |
| 06c R4 BASSO (rumore `uniform(0.99, 1.01)` non scritto) | **chiuso** | il codice è stato tolto; la simulazione nuova è scritta tutta nel docstring di v. 154-162 |

## 2. Errori nuovi

### MEDIO 1 — Con oggi (a) senza rumore d'ordine il piano dice "circa 18 %", il programma stampa 10,0 % (o 0,0 %)

**Dove.** Piano r. 135: "se l'ordine non fa rumore (3 VCPL uguali in (a)) sale verso il 18 %, e il programma lo
avvisa". Docstring v. 29-30: "senza rumore d'ordine il 'per caso' sale, circa al 18 % secondo il giro 6". Il codice
(v. 163-173) usa lo stesso sa per oggi e per A2:

```
xa = [mg(q1 + r.gauss(0, sa)) for _ in range(3)]
...
a2a = [mg(q1 + r.gauss(0, sa)) for _ in range(3)]
```

**Prova 1, il programma.** Ingresso `in/punto_sb.txt`: oggi (a) con 3 margini uguali (1,0), oggi (b) 1,0 / 1,05 /
1,10. Uscita:

```
AVVISO: oggi (a) a k 96 ha 3 VCPL uguali: il rimescolamento non ha cambiato niente?
"passa" per caso se A2 non cambiasse niente: 10.0 % (... sa = 0, rumore del seme sb = 0.05)
```

Con anche oggi (b) senza rumore (`in/punto_0.txt`): `0.0 %`.

**Prova 2, il conto indipendente.** Il 18 % del giro 6 (`punto.py`) viene da un altro modello: oggi (a) senza rumore,
ma A2 (a) con il suo rumore d'ordine (in A2 i nomi dei registri nuovi cambiano, r. 109-110, e il revisore del giro 2
ha misurato +4,8 % fra due FNX-IR di A2 uguali, r. 18-19). Rifatto da me (`stima_rumore.py`, `p_asim`, 400.000
prove):

| sb / sa di A2 | "per caso", oggi (a) senza rumore e A2 (a) con rumore | il programma stampa |
| --- | --- | --- |
| 0 | 23,4 % | 0,0 % |
| 0,5 | 17,1 % | circa 10 % |
| 1 | 16,7 % | circa 10 % |
| 2 | 17,0 % | circa 10 % |

Con lo stesso sa = 0 anche per A2 (il modello del programma) viene il 10,0 % (`mio_nullo.py`, riga `inf`), come
stampa il programma.

**Perché è un errore.** Il testo e il programma danno due numeri diversi proprio nel caso che il piano nomina.
Per la regola del piano (r. 114-115, "vale il programma") vince il 10 %, cioè il numero meno prudente. Il "per caso"
è la sola difesa contro un "passa" per caso, e un "A2 tiene" va a Mirco con questo numero accanto (r. 136). Il
programma ha già il dato che decide quale modello vale: le 3 compilazioni di A2 (a). Se quelle variano e oggi (a) no,
vale il 17-23 %.

**Perché MEDIO e non ALTO.** Il verdetto non cambia (il numero si stampa soltanto), e in quel caso c'è l'avviso.
L'avviso però non dice il numero giusto.

**Come si sistema (una delle due).**
- (i) Usare due rumori d'ordine, uno per circuito: sa di oggi da oggi (a), sa di A2 da A2 (a). Il rumore d'ordine di
  A2 si misura anche se A2 cambia la media, quindi va bene anche sotto l'ipotesi "A2 non cambia niente". Una prova
  con oggi (a) uguali e A2 (a) diversi deve dare circa il 17 %.
- (ii) Quando oggi (a) ha 3 VCPL uguali, stampare "fra il numero e circa il 18-23 %", e correggere r. 135 e v. 29-30.

### BASSO 1 — Passo 3: quattro controlli dichiarati non hanno ancora un mutante

**Dove.** I controlli dichiarati sono a r. 168-175: "ogni nodo vecchio ha nel nuovo un nodo con la stessa
operazione, la stessa larghezza e gli stessi argomenti"; "i next di tutti gli altri registri, le scritture di memoria
nel loro ordine, le uscite, gli interi delle operazioni e il valore iniziale di ogni registro nuovo"; "tutte le
dichiarazioni `reg` e `mem` che non sono contatori: larghezza, valore iniziale, `interno`, profondità". I mutanti
sono a r. 185-189.

**Prova** (confronto delle due liste):

| Controllo dichiarato | Mutante a r. 185-189 |
| --- | --- |
| `extract` e posti del `concat` | sì (bit scambiati, `extract` sul bit sbagliato) |
| next degli altri registri | sì |
| `memw` nel loro ordine | sì |
| interi delle operazioni | sì |
| valore iniziale dei registri nuovi | sì |
| copia morta | sì |
| profondità di una memoria | sì |
| **le uscite** | **no** |
| **stessa operazione / stessa larghezza di un nodo** | **no** (l'intero cambiato non cambia l'operazione) |
| **larghezza, valore iniziale, `interno` dei `reg` che non sono contatori** | **no** |

È la stessa cosa del 06b MEDIO 2 (un controllo senza mutante può essere rotto senza che nessuno lo veda). Il valore
iniziale degli altri registri la simulazione non lo vede mai (r. 173-174), e nel 64 core i 78.173 registri partono
tutti da 0 (06b confermato 6): un controllo rotto su questo punto si vedrebbe solo su un chip nuovo.

**Perché BASSO.** I 4 mutanti chiesti dal 06b ci sono; quelli che mancano sono pochi e il piano è ancora da scrivere
(`uguali.py` non esiste).

**Come si sistema.** Aggiungere a r. 185-189: l'uscita collegata a un nodo vicino; un `and` cambiato in `or` (o una
larghezza cambiata) in un nodo che non è dei contatori; un registro che non è un contatore con larghezza, valore
iniziale o `interno` cambiati (sul caso fatto a mano, che può avere un registro con valore iniziale diverso da 0).

### BASSO 2 — Passi 4-5: `misura.py` deve scrivere i t_x che dà `otto.py` del passo dopo

**Dove.** Passo 5 (r. 154): "`otto.py` e `otto.awk` leggono la matrice vera ... e danno t_x `lo` e `hi` per ogni
compilazione ... `a2/misura.py` scrive per ogni compilazione la riga d'ingresso di `verdetto.py` (circuito, k,
divisione, id, VCPL, t_x `lo`, t_x `hi`)". Passo 4 (r. 199-201): `misura.py` "stampa `info['coppie']` ..., il VCPL di
ogni FPGA, le parole dei contatori, le parole dei registri da meno di 16 bit (per B3) e il tempo". La tabella è "in
ordine" (titolo della sez. 4).

**Prova.** La riga d'ingresso di `verdetto.py` vuole tre numeri che `misura.py`, come la descrive il passo 4, non ha:
- i due t_x, che esistono solo dopo l'opzione nuova di `otto.py` (passo 5);
- il VCPL "della macchina con lo spostamento della fase 2" (v. 8), mentre il passo 4 stampa il VCPL di ogni FPGA.
  Che il VCPL della macchina sia il più alto delle 8 FPGA non è scritto.

Il passo 4 non dice né che chiama `otto.py`, né chi fa il passaggio. È proprio il punto del 06 BASSO 4 (un solo
codice per la regola): se il passaggio lo fa una persona a mano, o un terzo programma, il rischio di righe sbagliate
torna.

**Perché BASSO.** Nessun numero sbagliato: è un ordine dei lavori da scrivere. Il piano dice già che le compilazioni
girano mentre si scrive il conto (r. 212).

**Come si sistema.** Al passo 4: "`misura.py` salva la matrice e il VCPL della macchina (il più alto delle 8 FPGA,
con lo spostamento) per ogni compilazione; dopo il passo 5 un comando di `misura.py` chiama `otto.py --matrice` su
ogni matrice e scrive le righe di `verdetto.py`". Più una prova: una riga scritta così e rifatta a mano con un caso
piccolo.

## 3. Il modello "per caso" è ragionevole?

Sì, a parte il caso del MEDIO 1. Lo dicono queste prove.

1. **Fa quello che dice il piano.** Un mio programma scritto da capo in numpy dal testo del piano (`mio_nullo.py`,
   400.000 prove) dà gli stessi numeri del programma:

   | sb / sa | mio (normale) | `verdetto.py` | `nullo.py` del giro 6 |
   | --- | --- | --- | --- |
   | 0 | 5,24 % | 5,2 % (`sb0.txt`) | 5,3 % |
   | 0,5 | 5,69 % | | 5,7 % |
   | 1 | 6,47 % | | 6,5 % |
   | 2 | 7,92 % | | 7,9 % |
   | 4 | 9,58 % | 9,6 % (`sb4.txt`) | 9,5 % |
   | 8 | 10,97 % | | |
   | infinito (sa = 0) | 10,01 % | 10,0 % (`punto_sb.txt`) | |

   Il piano (r. 134) dice "dal 5 % circa al 10 % circa": giusto fino a sb = 4 sa; oltre arriva all'11 % circa.
2. **La legge normale non conta.** Con la legge uniforme e con quella di Laplace, alla stessa deviazione, i numeri
   cambiano al più di 0,2 punti (5,23-9,59 % uniforme, 5,23-9,40 % Laplace).
3. **Leggero uguale al pesante è dalla parte prudente.** Con leggero e pesante nello stesso ordine, "meglio" nel
   pesante vuol dire "meglio" anche nel leggero, quindi il punto 5 diventa "almeno una divisione meglio nel pesante".
   Se il leggero si muove in parte da solo, "passa" può solo diventare più raro (la condizione sul leggero toglie dei
   casi, non ne aggiunge). Quindi il numero è un limite alto per questa parte.
4. **I due rumori sono stimati bene in media, ma con 3 valori il numero stampato balla.** Con sa e sb veri noti, ho
   simulato le 6 compilazioni di oggi, ricavato sa e sb come fa `rumori` (v. 144-150) e letto il numero che si
   stamperebbe (`stima_rumore.py`, 200.000 prove):

   | sb / sa vero | "per caso" vero | stampato, 10° / 50° / 90° percentile | stampato 2 punti o più sotto il vero |
   | --- | --- | --- | --- |
   | 0 | 5,3 % | 5,3 / 5,3 / 8,4 % | 0 % |
   | 1 | 6,5 % | 5,3 / 6,5 / 9,5 % | 0 % |
   | 2 | 7,8 % | 5,3 / 7,8 / 10,6 % | 21 % |
   | 4 | 9,6 % | 6,4 / 9,6 / 11,5 % | 20 % |

   La mediana è giusta. Una volta su cinque, con sb grande, il numero stampato sta 2 o più punti sotto il vero. Il
   piano lo scrive STIMATO e il docstring dice "stima grossolana" (v. 146-147), quindi non lo conto come errore
   (aperto 2).
5. **La struttura del modello è quella delle misure.** A2 (a) sulla stessa divisione q1 di oggi (a) è giusto: con la
   divisione fissata la matrice non cambia, quindi neanche i t_x, e cambia solo il VCPL. A2 (b) su divisioni nuove è
   giusto: KaHyPar gira su un FNX-IR diverso. a0 in comune fra oggi (a) e oggi (b) è giusto per il codice
   (`compila_fpga.py` r. 213 e 229: tutte e due le strade finiscono in `dividi_fpga(..., fissa=d.blocco_pozzo)`).
   L'unica cosa che il modello non segue è un rumore d'ordine diverso fra oggi e A2: è il MEDIO 1.

## Confermati (provati giusti)

1. **La prova passa:** `bash lab/rtl-fpga/fase3a/a2/prova_verdetto.sh` → `PROVA VERDETTO: OK`, uscita 0, 56 s.
2. **I mutanti:** rilanciati da me, `mutanti presi: 47 su 47`, uscita 0, gli stessi del file salvato.
3. **I miei 6 mutanti in più** (`miei_mutanti.py`):
   - presi: X1 A2 (b) sulle divisioni di oggi (`sb4.txt` 3,4 %); X2 sb senza togliere sa (`sb0.txt` 6,6 %); X3 A2 (a)
     senza rumore d'ordine (7,8 %); X5 rumore preso dal leggero (0,0 %);
   - sfuggono, ma cambiano poco: X4 1.000 prove invece di 100.000 (4,8 / 9,3 / 11,8 % invece di 5,2 / 9,6 / 10,0 %);
     X6 oggi (b) con s2 e s3 sulla stessa divisione (9,9 % invece di 9,6 %). Le differenze stanno dentro la
     tolleranza della prova (±0,5 punti) o poco fuori, e sotto l'incertezza del numero stesso (punto 4 sopra). Non li
     conto come rilievi.
4. **I controlli dell'ingresso** escono con 2 e un messaggio per: riga mancante, doppia, `s1` in oggi (b), t_x leggero
   sopra il pesante, VCPL 0 o negativo, `nan`, `inf`, `-inf`, t_x negativo, `1e400`, `dati.txt` mancante, obiettivo
   0 o `nan` o senza valore, file mancante, cartella al posto del file.
5. **Il numero nella sezione in cima del piano** (r. 24-27: 5,2 % e 9,6 %) è quello che stampa il programma sugli
   ingressi della prova.
6. **TX_LEGGERO e TX_PESANTE** (r. 138-140) sono `lo` e `hi` di `otto.py` r. 136-137.
7. **Il confronto "per k" contro "per il verdetto"** (r. 136-137) è giusto (sopra, 06 aperto 2).

## Aperti (non provati come errori)

1. **a0 uguale a oggi (b) con il seme 1.** Il codice va in quella direzione (`compila_fpga.py` r. 213: senza
   divisione data si usa `dividi_fpga(g, F, alfa=alfa)` con `seme=1`; r. 229: tutte e due le strade rifanno
   `dividi_fpga(..., fissa=d.blocco_pozzo)`), ma per (a) la divisione data è "la divisione di oggi intera" passata come
   `fissa` (r. 203-205): se è fatta dalla stessa corsa, i `blocco_pozzo` sono uguali e la compilazione è la stessa. Lo
   decide una prova di due compilazioni: stesse `coppie` e stesso VCPL. Il piano conta 22 corse su questa uguaglianza
   (r. 212-213); conviene scrivere nel passo 4 che si controlla.
2. **Il numero stampato balla con 3 valori** (punto 4 della sez. 3): una volta su cinque è 2 o più punti sotto il
   vero, con sb grande. Si potrebbe stampare anche il numero con sb al suo limite alto, o l'intervallo 5-11 %. Lo
   decide la scelta di quanto essere prudenti, non una prova.
3. **"26 casi a mano"** (r. 24): non riesco a ricostruire 26. Conto 16 ingressi con l'esito controllato, 17 ingressi
   sbagliati, 17 gruppi numerati e 37 controlli d'uscita. Non è un errore che cambia qualcosa; conviene scrivere
   cosa si conta.
4. **"Il tempo per ciclo si stampa soltanto"** (r. 99-100): nessun programma del piano dice di stamparlo
   (`verdetto.py` no, passo 5 no). Cosmetico.

## Come ho seguito la skill

Skill: gstack → `plan-eng-review`. Lo strumento Skill apre il router `gstack`, che manda a `/plan-eng-review`;
l'ho letta da `~/.claude/skills/gstack/plan-eng-review/SKILL.md`, poi `sections/preamble.md` e tutte le 1.788 righe di
`sections/review-sections.md`.

- **Inizio:** `gstack-skill-start --skill plan-eng-review` (`SESSION_ID 408-1797886798-e70d7a1e`).
- **Due domande dell'avvio** (aggiornamento 1.111.7.0 → 1.113.1.0 e telemetria): **deciso da Claude, da rivedere:**
  niente aggiornamento, telemetria lasciata `off`: cambiano la macchina, e il compito dice di cambiare solo il
  rapporto.
- **Scope gate:** l'oggetto è nominato nel compito (percorsi), caso 2, senza domanda.
- **Brain context:** "brain unreachable; no cache available".
- **Ricerca web:** non serve (nessuna architettura nuova); Aside non c'è.
- **Design doc check:** nessun design doc, nessun piano CEO.
- **Prerequisite Skill Offer** (`/office-hours`): **deciso da Claude, da rivedere:** B, salto (giro 7 di un piano già
  rivisto).
- **Prior learnings:** 3 caricati. Applicato **Prior learning applied: prova-otto-p99-uguale-p50 (confidence 8/10, from
  2026-12-21)**: un caso a mano troppo semplice lascia passare un mutante; per questo ho fatto 6 mutanti miei sul
  "per caso" (X4 e X6 passano, con effetto piccolo). Applicato anche `gate-diff-misses-italian-test-names`: le prove
  le ho lette a mano. `cross_project_learnings` non impostato: **deciso da Claude, da rivedere:** lasciato com'è.
- **Retrospettiva:** `git log` sul piano e su `lab/rtl-fpga/fase3a/a2`: 8 commit (v1-v7), nessun revert.

### Step 0, Scope Challenge
- **A:** cosa c'è già: `fnx.py`, `interprete.py`, `compila_fpga`, `dividi_fpga(fissa=)`, `sposta.py`, `otto.py`,
  `albero.py`, `stima.py`, `verdetto.py`, `prova_verdetto.sh`, `mutanti_verdetto.py`. Lavoro minimo: `impacchetta.py`,
  `uguali.py`, `misura.py`, l'opzione del conto. Complessità: 3 file nuovi, 2 da cambiare (`otto.py`, `otto.awk`), 0
  classi o servizi nuovi. `TODOS.md` non esiste. Distribuzione: non serve.
- **B:** meno di 8 file e meno di 2 classi: saltato, come dice la skill.
- **C:** nessun rilievo dello Step 0. Esito: **scope accepted as-is**.
- **Reality rows** (`gstack-plan-reality rows --phase eng`):

| Premessa | Fonte | Esito |
| --- | --- | --- |
| rilievi del giro 6 chiusi | tabella della sez. 1 | sì |
| "per caso" 5,2 % e 9,6 % sui casi di prova | `verdetto.py` su `sb0.txt` e `sb4.txt`; `mio_nullo.py` | sì |
| "se l'ordine non fa rumore sale verso il 18 %" | `punto_sb.txt` → 10,0 %; `p_asim` 17-23 % | no (MEDIO 1) |
| `lo` e `hi` come scritti | `otto.py` r. 22, 26, 136-137 | sì |
| 47 mutanti su 47 | rilanciato | sì |
| a0 = oggi (b) seme 1 | `compila_fpga.py` r. 213, 229 (può); nessuna misura | unverified |
| "26 casi a mano" | conto in `prova_verdetto.sh` | unverified (aperto 3) |

REALITY: premise-table finding 7 premesse, 1 sbagliata (MEDIO 1), unverified=2 docs/rtl-fpga/fase3a/a2/PIANO-A2.md:135
REALITY: already-done pass nessun codice A2 oltre `albero.py`, `stima.py`, `verdetto.py`, `prova_verdetto.sh`, `mutanti_verdetto.py` (`git log` locale; niente `git fetch`) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:150
REALITY: surface-check pass `dividi_fpga(fissa=)`, `compila_fpga`, `lo`/`hi` di `otto.py` esistono lab/rtl-fpga/fase3a/conto/otto.py:136
REALITY: binding-decisions pass `gstack-decision-search` vuoto; regole di CLAUDE.md rispettate (piano B prima di fermarsi) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:240
REALITY: numbers finding il 18 % del caso senza rumore d'ordine non è quello che stampa il programma (10,0 %) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:135
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/fase3a/a2/PIANO-A2.md:1
REALITY: pr-count pass nessuna PR, solo commit su `claude/agenti` docs/rtl-fpga/fase3a/a2/PIANO-A2.md:245

### Sezione 1, Architettura
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase3a/a2/verdetto.py:172` — MEDIO 1. Testo:
  `a2a = [mg(q1 + r.gauss(0, sa)) for _ in range(3)]` con lo stesso sa di oggi; piano r. 135 "sale verso il 18 %".
- `[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/fase3a/a2/PIANO-A2.md:154` — BASSO 2. Testo: "`a2/misura.py`
  scrive per ogni compilazione la riga d'ingresso di `verdetto.py` (... t_x `lo`, t_x `hi`)".
- Due forme (design-twice): nessun modulo nuovo in questo giro (`verdetto.py` era già del giro 6, con la sua
  scelta: programma a parte con un ingresso da 7 colonne). Bandiere: nessuna nuova; la n. 6 del giro 6 ("due modi per
  lo stesso lavoro", campi in `otto.py` e in `verdetto.py`) è tolta da r. 154.
- Dispositions: MEDIO 1 → D1; BASSO 2 → D3.

### Sezione 2, Qualità
- Nessun rilievo nuovo nel codice. `leggi` e `ciclo_ns` ora leggono tutto il file in un `try` (v. 51-54, 70-73) e
  controllano i numeri (v. 58-63, 85-92). `rumori` e `per_caso` sono scritti come dice il docstring.
- Codice in comune: nessuna proposta.
- Dispositions: nessuna.

### Sezione 3, Prove
Nessun framework: le prove del progetto sono script (`prova_verdetto.sh`, `mutanti_verdetto.py`).

```
CODE PATHS (verdetto.py)                                    ALTRE PARTI
[+] ciclo_ns()                                              [+] a2/uguali.py (da scrivere)
  ├── [★★★ TESTED] mancante, 0, nan             p.135-137    ├── [PIANO ★★★] 7 mutanti a r.185-189
  └── [★★  TESTED] senza valore (prova mia)                  └── [GAP] uscite, op/larghezza, reg non contatori (BASSO 1)
[+] leggi()                                                 [+] a2/misura.py + conto (da scrivere)
  ├── [★★★ TESTED] mancante, doppia, s1, tl>tp  p.55-63      └── [GAP] chi scrive t_x e VCPL della macchina (BASSO 2)
  └── [★★★ TESTED] nan, inf, negativi, 0        p.131-134
[+] scegli()  [★★★ TESTED] min, max, parità     p.101-110
[+] passa()   [★★★ TESTED] solo (a), solo (b), tutte e due (a) e (b)  p.22-43, 89-100
[+] main()    [★★★ TESTED] un k basta per il piano B (k 80 e k 96)    p.50-54, 111-113; valori stampati p.81-88
[+] rumori() / per_caso()
  ├── [★★★ TESTED] sb = 0 e sb = 4 sa           p.114-124
  ├── [★★  TESTED] sa = sb = 0 → 0,0 %          p.87
  └── [GAP]        oggi (a) senza rumore, A2 (a) con rumore (MEDIO 1)
COPERTURA: 15 strade, 13 con prova, 2 buchi nel programma (MEDIO 1) e 2 nel piano (BASSI 1-2)
```

Test Plan Artifact (**non salvato**: il compito permette di scrivere solo questo file nel repo, e lo tengo qui):
- **Edge Cases:**
  - oggi (a) con 3 VCPL uguali e A2 (a) con 3 VCPL diversi → "per caso" circa 17 % (con la correzione D1).
    Value: protects=il "per caso" nel caso nominato dal piano; fails_when=un solo sa per oggi e A2 (oggi); why_new=p.87
    ha tutto uguale; seam=none; no_claim=il rumore vero del compilatore
- **Critical Paths:**
  - una compilazione finta → `misura.py` + `otto.py --matrice` → riga di `verdetto.py` uguale a quella fatta a mano.
    Value: protects=un solo codice dalla matrice al verdetto; fails_when=VCPL di una FPGA al posto della macchina, t_x
    scambiati; why_new=il passaggio non esiste; seam=none; no_claim=compilazioni vere
- **Tests to Retire:** none.
- **Pending Decisions:** none (D1-D3 decise da Claude, da rivedere).
- Dispositions: BASSO 1 → D2.

### Sezione 4, Prestazioni
- Nessun rilievo. `prova_verdetto.sh` 56 s; `per_caso` 100.000 prove per k, alcuni secondi; i mutanti circa 25 min
  con 4 processi su questa macchina (il docstring dice circa 1 min per mutante e per processo: 47 / 4 × 1 min = 12
  min; qui erano in corsa anche le mie prove).

### Outside Voice
- Preflight: `codex` non c'è, `codex_reviews` non impostato → riserva nativa.
- La riserva nativa vuole lo strumento Agent (tipo Plan), che qui non c'è. **OUTSIDE_VOICE_UNAVAILABLE: nessuno
  strumento Agent.** Per `CLAUDE.md` il revisore esterno nuovo lo lancia chi mi ha lanciato, con solo i file e la
  domanda. Questo rapporto è già una revisione indipendente (ho ricevuto solo i file e la domanda), ma non sostituisce
  quello della skill.

## Decision ledger

Ai punti di approvazione: **deciso da Claude, da rivedere** (nessun caso 1-5 di `CLAUDE.md`: solo testo del piano e
codice di misura gratuito e reversibile).

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | MEDIO 1 | A) due rumori d'ordine, uno per circuito (sa di oggi da oggi (a), sa di A2 da A2 (a)), con un caso di prova "oggi (a) uguali, A2 (a) diversi → circa 17 %"; correggere r. 135 e v. 29-30 | approvato (auto) |
| D2 | BASSO 1 | A) aggiungere i mutanti: uscita cambiata, operazione o larghezza cambiata, `reg` non contatore con larghezza / valore iniziale / `interno` cambiati | approvato (auto) |
| D3 | BASSO 2 | A) al passo 4: `misura.py` salva matrice e VCPL della macchina; dopo il passo 5 scrive le righe di `verdetto.py` chiamando `otto.py`; una prova su un caso piccolo | approvato (auto) |

Approval readiness: PASS (D1-D3, auto, da rivedere). TODOS.md: non esiste, nessuna voce proposta.

## Uscite richieste

- **NOT in scope:** le compilazioni (aperto 1), k 80 misurato, lr10 con il suo FNX-IR, B2-B4, il compilatore vero.
- **What already exists:** Step 0, A.
- **Diagramma del "per caso"** (modello di v. 163-173, con la correzione D1 tratteggiata):

```
oggi (a) a0 a1 a2 ──stdev──> sa_oggi ─┐            q1 ── oggi (a) x3 ──┐
oggi (b) a0 s2 s3 ──stdev──> sb ──────┼──> per_caso: q2,q3 ─ oggi (b) ─┼─ scegli ─> oggi
A2 (a)   a0 a1 a2 ··stdev··> sa_A2 ···┘  (D1)       q1 ── A2 (a) x3 ───┤
                                                    q4..q6 ─ A2 (b) ───┴─ passa ─> % "per caso"
```

- **Failure modes:**
  - oggi (a) senza rumore e A2 (a) con rumore: il "per caso" stampato è 10 % invece di 17-23 %; c'è un avviso, ma
    senza il numero giusto (MEDIO 1);
  - il passaggio matrice → t_x → riga fatto a mano: righe sbagliate senza errore (BASSO 2); il programma controlla
    solo che i numeri siano finiti e in ordine;
  - nessun buco critico (ogni caso ha un avviso o non cambia il verdetto).
- **Parallelizzazione:** sequenziale, niente da fare in parallelo.
- **Implementation Tasks** (`gstack-tasks prior`: `PRIOR_TASKS: none`):
  - T1 (P2, umano ~1 h / CC ~15 min): D1, `per_caso` con sa di oggi e sa di A2, caso di prova, r. 135 e v. 29-30;
  - T2 (P2, ~30 min / ~5 min): D2, 3 mutanti in più a r. 185-189;
  - T3 (P2, ~30 min / ~5 min): D3, passo 4.
  - Il JSONL e `gstack-tasks add` **non sono scritti**: andrebbero in `.gstack/tmp` dentro il repo.
- **Completion summary:**
  - Step 0: scope accepted as-is;
  - Reality rows: 7/7 (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete`), 2 premesse non verificate;
  - Architettura: 2 (MEDIO 1, BASSO 2); Qualità: 0; Prove: diagramma fatto, 2 buchi (MEDIO 1, BASSO 1);
    Prestazioni: 0;
  - NOT in scope e What already exists: scritti; TODOS: 0; failure modes critici: 0; decisioni aperte: 0;
  - Outside voice: unavailable (nessuno strumento Agent);
  - Parallelizzazione: 1 corsia, sequenziale; Lake Score: 3/3.
- **Review Log:** scritto con `gstack-review-log` nello stato di gstack (fuori dal repo): plan-eng-review,
  issues_open, unresolved 0, critical_gaps 0, issues_found 3, FULL_REVIEW, commit `fc7515e8`; più una riga
  codex-plan-review unavailable. Riletto con `gstack-review-read`. Fine skill: `gstack-skill-end` outcome success.

## Giri

- Giri 1-6: vedi `06-plan-eng-review.md`, sezione "Giri".
- Giro 7, questo rapporto (07a): **CRITICO 0, ALTO 0, MEDIO 1, BASSO 2 → PULITO.** Il MEDIO e i due BASSI vanno
  corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.

## Comandi

```
cd /home/claude/fenvix/lab/rtl-fpga/fase3a && bash a2/prova_verdetto.sh          # PROVA VERDETTO: OK, 56 s
python3 -I a2/mutanti_verdetto.py 4 > /tmp/a2-rev7a/mutanti.out                     # mutanti presi: 47 su 47
cd /tmp/a2-rev7a
python3 -I miei_mutanti.py 3                  # X1, X2, X3, X5 presi; X4, X6 sfuggono (effetto 0,3-1,8 punti)
python3 -I mio_nullo.py                       # tabella della sez. 3, punti 1-2
python3 stima_rumore.py                       # sez. 3 punto 4 e MEDIO 1 (p_asim)
V="python3 -I /home/claude/fenvix/lab/rtl-fpga/fase3a/a2/verdetto.py"
$V in/punto_sb.txt in/d.txt                   # MEDIO 1: 10.0 %, con AVVISO
$V in/punto_0.txt in/d.txt                    # MEDIO 1: 0.0 %
$V in/sb0.txt in/d.txt; $V in/sb4.txt in/d.txt   # 5.2 % e 9.6 %
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | nativa (Claude, Plan) | Independent 2nd opinion | 0 | unavailable | nessuno strumento Agent; il revisore esterno lo lancia chi mi ha lanciato |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (giro 7, 07a) | issues_open (PULITO per CLAUDE.md) | 3 issues, 0 critical gaps (MEDIO 1, BASSO 2) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** provider nativo, fase plan-review, unavailable (manca lo strumento Agent), 0 rilievi.
- **VERDICT:** nessuna revisione CLEAR nel senso di gstack (3 rilievi da correggere); per `CLAUDE.md` PULITO, cioè 0
  CRITICO e 0 ALTO. eng review required (le correzioni D1-D3 ripassano da un revisore nuovo).

NO UNRESOLVED DECISIONS

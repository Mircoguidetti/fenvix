# Revisore esterno, giro 1: piano del compilatore v4 (23/12/2026)

**Esito: NON PULITO. 0 critici / 1 alto / 3 medi / 3 bassi.**
L'impianto regge: le scelte sono coerenti con ISA v2 e v4, quasi tutti i numeri citati tornano. Va corretto prima di scrivere codice il
rilievo 1: con le opzioni di serie i Rocket del progetto diventano un programma vuoto, e le prove P3 e P7 lo accettano.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato leggendo:** il piano; i contratti ISA v2 e v4; `compila_fpga.py`, `compila.py`, `calendario.py`, `registri.py`, `dividi.py`, `compila_v2.py`,
  `o8.py`, `ridividi.py`, `rete.py`, `scambio.py`, `lista.cpp`, `togli_morti.py`, `pezzi_lr10.py`, `modello_rif.py` (caricamento);
  i risultati di quota-scambio, divisione-urgenti, O8, lr10 e core v4.
- **Verificato eseguendo** (file in `/tmp/rv-es1`, prove sotto 1 minuto): le prove dei rilievi 1, 2 e 4, con il codice del repository usato da fuori.
- **NON verificato:** Rocket veri (il FNX-IR non è su questa macchina: il rilievo 1 viene dal sorgente Chisel e da un caso piccolo con le
  stesse porte); VCPL, tempi e memoria su lr10 e sul 64 core; `lista.cpp` con L diverso da 14.

## Rilievi

### 1. ALTO — Lo stato morto, di serie, cancella tutto il Rocket; P3 e P7 passano con un programma vuoto (§3.1, §4 P3, P4, P7)
Il piano toglie "quello che non arriva a un'uscita". `FnxRocketTop` ha una sola uscita, ed è una costante:
`lab/rtl-fpga/fase1/rocket/FnxRocket.scala` r. 55 (`val vivo = Output(Bool())`) e r. 71 (`io.vivo := true.B`). Memoria e periferiche stanno **dentro**
il modulo (r. 62-63; `prova_rocket.py` r. 8). Quindi nessun registro e nessuna memoria arriva a un'uscita: neanche `mmio_mem/srams/mem`, dove il
programma di prova scrive il suo risultato. Lo stesso modulo è usato per il Rocket piccolo, il 64 core (`misura_core.sh` r. 18) e Gemmini
(`gemmini/installa-gemmini.sh` r. 52).

**Prova.** Un FNX-IR piccolo con le stesse porte (ingresso `reset`, uscita `vivo` = 1, un `pc` che conta, una memoria MMIO scritta a ogni ciclo):
```
$ python -I lab/rtl-fpga/lr10-fnxir/togli_morti.py top.fnx fuori.fnx
operazioni 5 -> 1; registri 1 -> 0 (32 bit tolti); memorie 1 -> 0
compila_fpga(fuori.fnx), poi 300 cicli nel modello contro l'interprete:
F 1 vcpl 1 istruzioni 0 registri RTL 0 memorie 0  ok
F 8 vcpl 1 istruzioni 0 registri RTL 0 memorie 0  ok
```
Zero istruzioni, "sta nei limiti e dà lo stato giusto": P7 passa. Anche P4 ("stesse uscite") passa: `vivo` vale 1 in tutti e due i casi. Non è
CRITICO perché chi guarda il VCPL se ne accorge, ma nessuna prova scritta nel piano lo ferma.

**Correzione.**
- Le radici sono le uscite **più** un elenco di posti osservati, scritto nel comando (per Rocket almeno la memoria MMIO e quella principale).
- Il compilatore si ferma con un errore se le uscite sono tutte costanti e non c'è un elenco, o se resta zero stato.
- P3 e P7 su Rocket si fanno con `--tieni-stato-morto`, o con l'elenco. Ogni prova scrive quanti registri e memorie ha confrontato e quanti sono
  cambiati almeno una volta (`esegui_motore.py` lo fa già), con un minimo sotto cui non passa.

### 2. MEDIO — `togli_non_lette` "allargata" collega le parole sbagliate, e il modello non se ne accorge (§1, §3.3, §3.9)
`togli_non_lette` **accorcia** la lista delle parole (`pezzi_lr10.py`, `d['parole'] = resta`). `unisci` invece usa la posizione nella lista come numero
della parola (`compila_fpga.py`, `for j, posti in enumerate(v['parole'])`, poi `caselle[o][(rn, j)]`). Se una FPGA legge solo la parola alta di un registro da
32 bit, riceve quella bassa. Finora non si è visto perché `pezzi_lr10.py` non unisce mai i programmi (r. 3-4 del suo testo).

**Controesempio (eseguito).** Registro `r` da 32 bit; una FPGA legge tutte e due le parole, un'altra solo quella alta (registro `b`); 3 FPGA:
```
senza togliere niente:   ok
con togli_non_lette:     ciclo 0, stato b diverso
```
Il programma passa tutti i controlli del modello: anche la mappa delle copie è sbagliata allo stesso modo. Quindi la frase del §3.9 (`scrivi_file` "rifiuta un programma
sbagliato") è troppo larga: rifiuta un programma **malformato**. Su 420 circuiti a caso del generatore della fase 2: 416 giusti, 3 `KeyError`, **1 sbagliato in
silenzio**. P2 può prenderlo, ma il piano non dice quanti circuiti si provano: con 100 è facile non vederlo.

**Correzione.** Scrivere nel §3.3 che la parola non letta lascia un posto vuoto, senza spostare le altre. Aggiungere questo caso a mano fra le prove e
il guasto fra quelli di P6. Dare a P2 un numero di circuiti (almeno 1.000) e contare quanti hanno parole tolte. Correggere la frase del §3.9.

### 3. MEDIO — X "dal conto del caricatore" fa perdere quasi tutto il guadagno della seconda parte (§5.2, §6)
`scambio_massimo` è un limite alto (`carica4.py`, "È un limite alto, non una stima"). I 4.679-4.696 cicli citati nel §6 sono stati fatti con X = 2.666, non con quel conto. Sugli stessi calendari il conto dà
4.031 / 3.889 / 3.713 (`quota-scambio/risultati/rtl-a*-X2666.txt`), e `quota-scambio/RISULTATI.md` dice che per questo non è stato usato. Con X = 4.000 il periodo
di a0 è **6.196** (`risultati/sensibilita-a0.txt`), cioè +32 % su 4.690 e peggio del piano B a un lotto per coppia (5.001-5.072). Anche "se lo scambio
vero è più lungo, si alza X" non torna: un limite alto non viene superato.

**Correzione.** X di partenza = trasporto + scambio **misurato** dentro la macchina; decide l'RTL; si alza X solo se il periodo dell'RTL è più lungo del calendario
(come `divisione-urgenti` §4: 2.717 → 2.770). Il conto del caricatore resta come numero prudente, scritto accanto. Un X corto rallenta e basta (ISA-v4 §5.4).

### 4. MEDIO — I due rimedi sui registri quasi non vengono provati (§3.6, §4)
Sono "la parte nuova" (§6), ma con R = 2.048 e Rn = 256 non partono quasi mai. Su 200 circuiti a caso del generatore (F 1-4, L 3 e 14), con
l'allocatore a due parti: al più **44** registri di pipeline su 1.792 e **11** di rete su 256 (eseguito). PicoRV32 arriva a r118 e Rocket piccolo a r367, con
la rete fino a r1.835 e r1.815, cioè 44 e 24 registri (`fase3/P1-P2…md`). lr10 senza stato morto: al più 719 e 234 (`o8-memorie/risultati/conti.txt`, ultima riga). Il 3x3 di lr10 non ha un dato. Resta P7,
un caso, e solo se quel seme supera un limite. P2 elenca F, N, L e opzioni, non R e Rn.

**Correzione.** In P2 mettere R e Rn a caso e piccoli (per esempio R 32-128, Rn 4-32: il modello li accetta) e contare quante volte parte ogni rimedio; la prova non
passa se uno dei due è a zero. Attenzione: `registri.ripara` e `compila_v2.py` hanno R = 2.048 fisso nel codice.

### 5. BASSO — "31.918 cicli invece di 3.074" mette insieme due misure diverse (§3.1)
31.918 è la FPGA 0 a **320** core (`RISULTATI-LR10.md` §4); 3.074 è la macchina a **266** core. A 320 core il numero giusto è **2.607** (stessa tabella).
**Correzione:** "31.918 invece di 2.607, a 320 core per FPGA".

### 6. BASSO — Lo spostamento di alberi non è nella stima (§3.8, §6)
Il §3.8 lo rifà con le due parti dei registri e lo misura con e senza sul 64 core; nessuna riga del §6 lo nomina. Nella fase 2 la sua stima era di 16,5 ore
(`fase2/SPOSTA.md` r. 266-272). La somma 7,5 + 7,5 = 15 è giusta, ma manca questo pezzo.
**Correzione:** aggiungere una riga (qui il programma c'è già: circa 0,5 g, STIMATO da me), oppure lasciarlo fuori dalla prima parte: può solo abbassare il VCPL.

### 7. BASSO — P7 non dice quale Rocket a 64 core usa, né con che numero si confronta (§1, §4 P7, §7)
I confronti del §1 (A2, quota-scambio, divisione-urgenti) sono sul chip con i contatori **impacchettati** (`quota-scambio/prepara.py`, `IP.impacchetta`): 20.165 parole
scambiate. Il §7 lascia l'impacchettamento fuori: senza, sono 34.865 (`RISULTATI-LR10.md`). I due VCPL non sono confrontabili, e P7 passa con qualunque VCPL.
**Correzione:** dire quale FNX-IR si usa e scrivere prima il numero di confronto (per esempio 3.826 / 4.686 / 4.095 di quota-scambio §1, se impacchettato).

## Cosa torna
- **Numeri citati giusti:** 2.570 (O8, k 331, N 4); 2.570-2.852, cioè 282 cicli su 2.602 (è la riga senza O8); 5.001-5.072 e 4.679-4.696; 4.096 voci della raccolta; i 10 g e le loro
  parti; 1 g, 1-1,5 g e 1-1,5 g (somma 13-14); 18 g contro mezza giornata.
- **Ragionamenti giusti:** costanti in una parte qualsiasi (ISA v2 §2 punto 5); scelta FPGA per FPGA ottima con lo scambio a fine Vcycle; parole non
  lette tolte prima di decidere quali istruzioni sono urgenti; ordine delle `voci`; regole v4 su costanti a zero, uscite e posti di stato non condivisi.
- **Il modello v2 della fase 3 esegue programmi con F > 1:** sì, ha gli scambi e prove a 2 FPGA (`test_doppio.py`, `test_fuzz.py`, `test_v2.py`).

**NON PULITO: 0 critici / 1 alto / 3 medi / 3 bassi.**

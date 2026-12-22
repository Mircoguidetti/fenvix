# Revisore esterno, giro 1: contratto ISA v4 (22/12/2026)

**Esito: NON PULITO.** 0 CRITICO, 4 ALTO, 6 MEDIO, 4 BASSO.

Il meccanismo di base (due Vcycle in volo, copie alternate, pausa, scadenze, Vcycle buttato) regge: non ho trovato un
controesempio al modello. I 4 ALTI sono punti in cui **il testo** dice una cosa diversa dal modello, o non dice una cosa
che il modello fa da solo (A1, A2, A3), e un caso che nessuna prova copre (A4). Si correggono tutti nel testo; A4 chiede
anche una scelta su come si fa il deposito.

## Come ho lavorato

- Copia in `/tmp/rev-esterno`, nessun file del repo toccato tranne questo. Metodo principale: prendo una frase del
  contratto, la applico **alla lettera** cambiando una riga del modello (o del compilatore di prova), e confronto con
  l'interprete RTL. Programmi miei in `/tmp/rev-esterno/prove/` (non salvati nel repo; i cambi sono scritti qui).
- Rifatto e confermato: `prove_v4.py` (810 programmi, 17.386 Vcycle, 437 con due stadi, 59 regole: numeri uguali al
  testo, 29 s); i 38 guasti (38 presi); `conti_v4.py` uguale all'awk; 300 corse di programmi con semi nuovi (240 con i
  semi 5000-5119, 60 con F = 3 e toro 4 × 3): 0 errori.
- Controllate le citazioni: `PIANO-v4.md` r. 296-297, 302, 406, 409, 585, 759, le stime 17 g, 10,5 g e 12-20 h, i
  numeri di A2: giuste. Le due fonti esterne lette con uno strumento che riassume la pagina, non riga per riga nel PDF:
  Manticore ferma il clock dei core e della rete (§5.3), Lotus tiene due versioni dei dati per cicli pari e dispari.
  Tutte e due d'accordo con il testo.
- **Non fatto:** i 51 controlli tolti uno alla volta (non rifatti); le stime in giorni di §10 (giudizio, non provabile
  qui); niente RTL v4, perché non esiste.

## Rilievi ALTI

### A1. `LUT` "conta come stadio 0": applicato alla regola dei nomi (§2.3) dà risultati sbagliati in silenzio
- **Testo:** §2.2, "`LUT` può stare in tutti e due, ma [...] per le regole qui sotto conta come stadio 0". La prima regola
  "qui sotto" che usa lo stadio è §2.3: nome = n XOR s XOR s'.
- **Prova:** il compilatore di prova usa per la `LUT` lo stadio **vero**. Messo stadio 0, come dice il testo (nei due posti di
  `genera_v4.py` che calcolano `st`), con V = 2: **19 programmi su 100 sbagliati** (15 con valori diversi dall'RTL e
  nessun errore del modello, 4 fermati). Senza il cambio: 0.
- **Controesempio:** una `LUT` dell'ultimo stadio, nel periodo k + 1, legge un temporaneo doppio scritto nello stadio 0
  con nome n, fisico n XOR (k mod 2). Con s' = 0 usa il nome n e legge n XOR ((k + 1) mod 2): l'altra copia.
- **Correzione:** la `LUT` conta come stadio 0 solo per i controlli e i divieti (§2.2 fine periodo, §2.4, §2.5, §2.6.1);
  per i nomi di §2.3 vale lo stadio vero. Conseguenza da scrivere: una `LUT` dell'ultimo stadio non può scrivere un
  posto di architettura, nemmeno doppio.

### A2. Motore "fermo" con le uscite ancora in viaggio: la corsa dopo le fa buttare
- **Testo:** §2.6.4 dice che il motore è fermo quando nelle FPGA non c'è niente in volo (più i lotti di stato, V = 1);
  §5.6 dice che si parte quando le FPGA sono ferme e che un lotto di una corsa vecchia si butta. Le uscite non sono nominate.
- **Prova:** il modello, dopo la fermata, aspetta le uscite con un ciclo suo (in fondo a `Macchina.corsa`) che il contratto
  non dice. Tolto quel ciclo: **62 programmi su 200 perdono uscite valide** (37 su 100 con V = 1, 25 su 100 con V = 2).
  Seme 0, V = 1, 3 uscite: del Vcycle 4 ne arriva 1 su 3, del Vcycle 9 ne arrivano 2 su 3.
- **Correzione:** l'host avvia la corsa dopo solo quando ha ricevuto tutti i lotti di uscita dei Vcycle fino a j − 1.

### A3. Un ingresso in ritardo entra a motore fermo e rovina gli "ingressi fermi" appena scritti
- **Testo:** §5.2, un ingresso di k entra "dal periodo k − 1", senza escludere il motore fermo; §5.6 butta solo i lotti di una
  corsa **vecchia**, e fino al nuovo avvio la corsa appena finita è ancora quella corrente.
- **Caso:** corsa a flusso che si ferma prima per la fermata; il gruppo j + 1 è ancora in viaggio; l'host scrive le due
  copie (§5.5); il gruppo arriva e ne copre una; parte la corsa a ingressi fermi.
- **Prova:** il modello non sbaglia perché ha una condizione che il contratto non ha (`if g.stato == FERMO or ...` in
  `_trasporta`). Tolta quella, con ingressi in ritardo fino a 1.000 cicli e uscite fino a 5: su 115 fermate anticipate,
  in 18 c'è un ingresso così ancora in viaggio e **15 corse dopo sono sbagliate, senza errori**. Con ritardo fino a 200:
  2 su 115. Modello com'è: 0.
- **Correzione:** a motore fermo nessun lotto entra nelle cassette.

### A4. Il deposito di un registro (§6.3) non aggiorna le letture anticipate: il circuito riparte con lo stato sbagliato
- **Testo:** §6.3, per scrivere un registro RTL bastano padrone, copie e cassette "di quel registro".
- **Perché no:** con più FPGA il compilatore vero trasforma le letture di memoria tagliate in registri nuovi
  (`fase2/compilatore/anticipa.py`, `FRA-FPGA.md` X1; 53-64 letture su 95 nel Rocket grande). Il registro
  `anticipa/<i>` vale M[indirizzo], calcolato un ciclo prima. Se l'host cambia l'indirizzo o la parola di memoria, quel
  registro resta vecchio.
- **Prova:** contatore `punt`, memoria di 8 voci, uscita = ram[punt], passato da `anticipa.anticipa` ed eseguito con
  l'interprete della fase 1. 10 cicli uguali, poi il deposito:

  | Deposito | Circuito RTL | Programma con lettura anticipata |
  | --- | --- | --- |
  | `punt` = 6 | 806 | **802** |
  | ram[punt] = 7777 | 7777 | **802** |

- Le prove del contratto non lo vedono: il compilatore di prova tiene chi legge nella FPGA della memoria. La fotografia
  con ripristino completo invece va bene, perché `anticipa/<i>` è un registro con un nome.
- **Correzione:** dopo un deposito l'host ricalcola i registri `anticipa/` che ne dipendono (serve l'elenco nel file), oppure
  il deposito su quei registri e quelle memorie si rifiuta con un messaggio. Serve anche la regola per il deposito in memoria,
  che oggi in §6 manca.

## Rilievi MEDI

- **M1. Un host che legge le uscite tardi blocca la macchina.** §5.4 dice "non può bloccarsi" e "chi manda è più avanti di
  chi riceve", ma per le uscite chi riceve è l'host, e nessuna regola gli chiede di svuotarle. Prova: trasporto con Q
  lotti nei due sensi, N = 12, host che manda tutti gli ingressi e poi legge le uscite: **48 programmi su 48 bloccati**;
  host che legge sempre: 0 su 48. MEDIO e non ALTO perché si vede subito e basta una frase: "l'host svuota sempre le
  uscite, anche mentre aspetta di mandare".
- **M2. La raccolta dei lotti a metà non viene azzerata nel testo.** Il Vcycle buttato può aver scritto solo le caselle dello
  stadio 0 di un lotto; quando si rifà, le stesse caselle dello stesso Vcycle si scrivono di nuovo, e §3 dice "una volta per
  Vcycle". Il modello azzera la raccolta all'avvio, il contratto no. Prova sui 2 programmi (su 287) con un lotto a cavallo
  dei due stadi, semi 136 e 191: senza azzeramento falliscono tutti e due ("casella 5 scritta due volte"); con una
  raccolta a contatore il lotto parte prima e la cassetta di r5 è sbagliata.
- **M3. Il riporto di un posto di stato si perde.** Niente vieta di leggere C di un posto di architettura nel Vcycle dopo, e
  il modello lo accetta; la fotografia (§6.4) e il deposito (C = 0) lo perdono. Prova: `ADD` 0x9000 + 0x9000 nel posto di
  q, `GETC` di q nel Vcycle dopo, x = 2 · C. Continuando x = 2, dopo il ripristino x = 0. Correzione: vietare di leggere
  C di un posto di architettura in un Vcycle diverso da chi l'ha scritto.
- **M4. Posti per la parola della fermata non detti.** §5.2 fa entrare la fermata di k dal periodo k + V − 2, quando quella
  di k − 1 può non essere ancora stata usata. Con una sola parola per FPGA: 8 programmi su 200 sbagliati (anche "FPGA non
  ferme insieme"). Il testo deve dire che ne servono due, scelte con k mod 2, o spostare l'apertura.
- **M5. I registri impacchettati non hanno posto nella mappa.** I numeri di §9 sono quelli di A2, che mette fino a 16
  contatori da 1 bit in un registro `count_pacco_<n>` (`fase3a/a2/impacchetta.py`) e toglie i nomi originali. La mappa di §8
  (come v2) dà larghezza e parole, non il bit. Quindi 2.240 registri RTL del 64 core (2.048 `mbus` + 192 `sbus`,
  `PIANO-A2.md` r. 37-38) non si leggono né si depositano "per nome" come promette §6. Serve la posizione del bit nella mappa e
  una scrittura che legge, cambia e riscrive la parola.
- **M6. Il ripristino non dice di scrivere j.** §6.4 mette j nella fotografia, ma il ripristino elenca solo programma,
  depositi e memorie. L'ordine conta: i depositi vanno "nella copia di j". Prova: il guasto degli autori "ripristino senza
  il numero del Vcycle" fallisce (rifatto, preso).

## Rilievi BASSI

- **B1. "Almeno 29 `XRCV` per core" (§9) non è un minimo.** 5.632 byte sono blocchi da 64 B, riempimento compreso. Dalla
  matrice 8 × 8 di `RISULTATI-A2.md` il lettore più carico riceve 2.666 parole vere: 2.666 / 96 = 27,8, quindi "almeno 28"
  (0,55-0,62 % del periodo). La conclusione non cambia.
- **B2. "Se non vale, la corsa si bloccherebbe" (§5.5) è troppo forte.** Tolto il controllo, si bloccano 58 programmi non
  reattivi su 126. La condizione conta anche X, quindi è prudente: scrivere "può bloccarsi".
- **B3. Costante in zona doppia.** Con la costante nel registro 10 (valore 4), un `SET` sul nome 11 la cambia (diventa 5) e
  il modello non se ne accorge, perché confronta i nomi e non i registri fisici. Scrivere in §2.5 che una costante sta fuori
  dalle zone doppie, e controllarlo.
- **B4. Larghezze non dette.** Il testo non dà i bit del numero di Vcycle e di corsa nei lotti, né cosa succede quando
  ripartono da 0. Chi fa il core e chi fa il runtime devono usare gli stessi (fatto: nel testo e nel CSV non ci sono).

## Cosa ho provato a rompere e ha retto

- Pausa di hmax = NX + NY − 2: due messaggi si toccano solo se la differenza dei salti (al più hmax) copre la distanza fra
  le partenze, che dopo la pausa è almeno hmax + 1. Giusto.
- Tabella dei nomi di §2.4 e regola n XOR s XOR s' (con lo stadio vero): rifatte a mano per k pari e dispari. Giuste.
- Fermata a S(j) con il Vcycle buttato, copie di stato e cassette alla ripartenza: nessun controesempio.
- Credito Q fra FPGA: chi è fermo per il credito è sempre più avanti di chi non fa entrare il lotto. Giusto.
- Codifica: `u` cade su bit liberi in tutte le istruzioni v2, anche `LLD` (bit 15).

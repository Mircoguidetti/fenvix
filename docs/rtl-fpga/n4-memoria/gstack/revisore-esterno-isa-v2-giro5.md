# Revisore esterno, ISA v2, giro 5 (diff `b6304ae..7c73319`)

Revisore: istanza di Claude indipendente (ha ricevuto solo i file e la domanda). Domanda: le righe cambiate nel commit
`7c73319` sono vere? Righe cambiate fuori dai rapporti: r. 1 di `lab/rtl-fpga/n4-memoria/a2/rf_2w4r_lvt.v` e le righe
105-106 della tabella "Revisione" di `docs/rtl-fpga/n4-memoria/BANCO-DIVISO.md` (i due rapporti del giro 4 sono file
nuovi: li ho usati come fonti). Non ho modificato file del repo: ho scritto solo questo file.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)

## Cosa ho controllato, con la prova

1. **Commento di `rf_2w4r_lvt.v` r. 1: "come nel contratto v1 (ISA.md v1 §1 e §4 r. 122-123)".** Vero.
   - `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md`: r. 1 "Contratto ISA del motore, versione 1"; §1 a r. 30
     ("R = 2.048 ... valore di 16 bit `V[r]` e un riporto di 1 bit `C[r]`" = 2.048 registri da 17 bit; r. 36
     "tabelle di verità a 4 ingressi"); §4 a r. 113; r. 123 "Un core riceve al più un messaggio per ciclo (una porta di
     scrittura dalla rete, oltre a quella della pipeline)" = 2 scritture per ciclo. (r. 122 è la fine del punto prima:
     già nel testo del 18/12, il commit aggiunge solo "v1"; non lo conto, come il giro 4.)
   - È la v1 in uso quando la prova A2 è stata fatta: `md5sum` di `ISA.md` a `dbf4e7d`, a `0ca8135` (commit della prova
     A2, 18/12 14:08) e a `4fb26d5` è lo stesso, `f055b2a74d762ec1b434090f2afdf735`.
   - Nella v2 di oggi r. 122-123 sono "ogni scrittura con abilitazione ..." e "`NOP #n`: ...", quindi "v1" serve ed è
     giusto.
   - Il commit cambia solo un commento: nessuna impronta del file è scritta nei risultati (`grep` dello sha256, md5 e
     blob di `b6304ae:.../rf_2w4r_lvt.v` in `docs` e `lab`: nessun risultato), quindi niente da rifare.
2. **`BANCO-DIVISO.md` r. 105 (giro 3), parte aggiunta: "`PIANO-v4.md` r. 396, che dice ancora `isa` = 2, passata al
   coordinatore".**
   - "dice ancora `isa` = 2": vero. `sed -n 396p docs/rtl-fpga/PIANO-v4.md`: "Il cambio alza la versione (campo `isa` =
     2: ISA.md r. 5 e r. 175, ...)". Ultimo commit sul file: `95f13e0` (controllo-piano), non questo.
   - "passata al coordinatore": non verificabile dal repo. Nel thread (letto con `read_thread`, ultimi 30 messaggi) non
     c'è traccia di messaggi mandati al coordinatore, ma i messaggi in uscita potrebbero non essere mostrati lì: non è
     una prova che manchi. Non è un rilievo; l'autore lo controlli.
3. **`BANCO-DIVISO.md` r. 106 (giro 4).**
   - Colonna gstack: "PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO" = `21-review-isa-v2-giro4.md` ("CRITICO 0, ALTO 0,
     MEDIO 0, BASSO 3"). Le tre descrizioni corrispondono a B1 (r. 104 = riga 2 della tabella, lettura sbagliata di
     `PIANO-v4.md`), B2 (r. 396 non detta passata al coordinatore), B3 (commento senza "v1"). Vero.
   - Colonna esterno: "PULITO: 0 rilievi" = `revisore-esterno-isa-v2-giro4.md` "PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 0
     BASSO)". Vero.
   - Correzioni: "riga 3 della tabella completata" (punto 2, vero); "commento con 'v1'" (punto 1, vero); "la lettura
     giusta è nella riga 3": vero (r. 105, colonna esterno: "`isa` = 2 era della regola degli ingressi nel giro di N
     Vcycle, non dello scambio sovrapposto"). "La riga 2 resta com'è perché riporta il rilievo di allora": vedi B1.

## Rilievi

**B1 (BASSO) — Il motivo per lasciare la riga 2 com'è dice una cosa non vera.** `BANCO-DIVISO.md` r. 106 dice: "La riga 2
resta com'è perché riporta il rilievo di allora". Ma la riga 2 (r. 104) non riporta il rilievo di allora: lo riassume
male.
- Riga 2: `sed -n 104p docs/rtl-fpga/n4-memoria/BANCO-DIVISO.md` → "... `isa` = 2 già previsto da `PIANO-v4.md` per lo
  scambio sovrapposto".
- Il rilievo di allora (B4, `gstack/revisore-esterno-isa-v2-giro2.md` r. 77-82): "`PIANO-v4.md` r. 396 dice che la regola
  del giro "corri da solo" "alza la versione (campo `isa` = 2 …)" ... chiamano "ISA v2" lo scambio sovrapposto ... ma la
  regola del giro resta fissata a `isa` = 2". Quindi per B4 `isa` = 2 era della regola del giro, non dello scambio
  sovrapposto.
- Lo dicono anche i due rapporti gstack: `20-review-isa-v2-giro3.md` (B1: "Stesso errore nel riassunto di B4 in
  `BANCO-DIVISO.md` r. 104") e `21-review-isa-v2-giro4.md` (B1: "il B4 originale diceva che `isa` = 2 era della regola
  del giro").

Il motivo quindi contraddice il rilievo a cui risponde. Il danno è piccolo: è una tabella di registro, il contratto è
giusto e la lettura giusta è nella riga 3, come dice la stessa cella; per questo BASSO. Correzione: o correggere il
riassunto nella riga 2 ("`isa` = 2 dato da `PIANO-v4.md` alla regola degli ingressi; "ISA v2" nome dello scambio
sovrapposto"), o scrivere il motivo vero ("la riga 2 resta com'era scritta allora; il suo riassunto di B4 è sbagliato,
la lettura giusta è nella riga 3").

## Osservazioni senza voto (non sono errori provati)

- Il commento di `rf_2w4r_lvt.v` cita "§4 r. 122-123" ma la frase sulle 2 scritture è a r. 123-124 della v1, e "mai sullo
  stesso registro nello stesso ciclo" viene da r. 124-125 ("Un invio e una scrittura della pipeline sullo stesso
  registro non possono essere in volo insieme"). Il testo c'era già prima del commit (che aggiunge solo "v1"), e la
  citazione trova comunque la regola: non lo conto.
- La riga 3 della tabella (giro 3) ora contiene un passo fatto nel giro 4 (r. 396 passata al coordinatore). La riga 4 lo
  dice ("riga 3 della tabella completata"), quindi non inganna.

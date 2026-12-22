# Revisore esterno, giro 9: contratto ISA v4 (22/12/2026)

**Esito: 0 critici / 0 alti / 0 medi / 1 basso. PULITO.**

Revisore: un'altra istanza di Claude. Ha ricevuto solo i file e la domanda; non ha aperto gli altri rapporti di
questa cartella né i messaggi dei commit. Ha lavorato in copia (`/tmp/rev9-esterno`).

## Cosa ha verificato / cosa NON ha verificato

**Verificato (MISURATO, comandi eseguiti in copia):**
- `prove_v4.py` intero: 17 prove su 17, uscita uguale riga per riga a `risultati/prove.txt` (73 s con la macchina occupata).
- `conti_v4.py` e `conti_v4.awk`: stesse righe fra loro e uguali a `risultati/conti.txt`. I numeri di §9 e §10 tornano con
  queste uscite; i totali di §10 (13 g e 6 g) sono la somma delle righe.
- I numeri di "Cosa ha verificato" del contratto contro `prove.txt` e `guasti.txt`: 856 programmi (398 + 458), 19.075 Vcycle,
  321 e 142, 164 guasti su 164, 101 controlli = 92 + 2 + 7, 183 usi sbagliati, 17 su 86, 116, 118, 96, 22 e 20: tutti giusti.
  "Da 7 a 38 operazioni, fino a 94" ricontato sui circuiti: giusto.
- Prove mie, a caso: 940 programmi con semi nuovi, da 2 a 4 FPGA, Q = 1, coda per mittente, un ritardo diverso per ogni
  mittente (fino a 900 cicli), host reattivo dove il programma lo regge (se no a flusso), con e senza maschera, metà a clock fermo, numero di corsa che fa il giro, JSON
  scritto e riletto. Nessun blocco; uscite, registri e memorie uguali all'interprete a ogni fermata.
- Programmi scritti a mano dal solo testo: stato doppio con V = 1 e V = 2 nei due stadi (nomi di §2.3 e §2.4), deposito, una
  casella in 4 lotti, uscita doppia che prima fa da temporaneo, `SEND` in zona doppia a cavallo di due periodi: tutti giusti.
- Le formule di velocità di §5.4 e §5.5, misurate sul modello (VCPL 100, scambio 42): la soglia della fermata è esatta (s_f 112
  piena velocità, 113 no); una fermata tardi costa 1,42 volte; la regola del credito torna in 21 casi su 21 (Q 1, 2 e 3).
- Riletti a mano, cercando un controesempio: pausa minima, apertura dei lotti, assenza di blocchi (§5.4), Vcycle buttato,
  regola del banco (§5.5), deposito e ripristino. Nessuno trovato.
- I rimandi a `PIANO-v4.md` (r. 296-297, 302, 406, 409, 585, 759), `compila.py` (r. 149-155 e 173), `PROGETTO-fase3.md`
  (17 g) e `RISULTATI-A2.md` (VCPL e t_x): giusti.

**NON verificato:**
- `guasti_v4.py` non è stato rifatto, nemmeno con guasti singoli: ho solo contato le righe dell'uscita salvata.
- Le due fonti esterne (Manticore su arXiv, Lotus ISCA 2026): provate a scaricare, la rete di questa sessione le rifiuta (403).
- I numeri che il testo prende da `gstack/07b` (28 su 57) e la tabella di §14: quei file non li potevo aprire. Il costo 1,42 di
  `gstack/11` l'ho rimisurato da me.
- Le stime in giorni, il circuito e i chip veri: non c'è niente da eseguire.

## Rilievi

### B1. BASSO: alcune chiavi del JSON non sono scritte in nessuno dei due contratti
**Dove:** `ISA-v4.md` §8 ("Come in v2, con questi cambi nel JSON"; "`ingressi`: solo la larghezza"; "`pacchi`: per ogni
registro RTL..."), e `contratti/ISA.md` §8.

**Prova:** `grep` nei due testi: `padrone`, `copie`, `parole`, `profondita`, `fpga` e `base` non compaiono mai come nomi di
chiave; `w` compare solo dentro `pacchi`. Tre file scritti in un modo che il testo permette sono rifiutati dal modello:
- `"ingressi": {"i": 16}` → `documento malformato: TypeError 'int' object is not subscriptable`;
- un registro con `larghezza` al posto di `w` → `documento malformato: KeyError 'w'`;
- `pacchi` come lista con il nome dentro → `documento malformato: AttributeError 'list' object has no attribute 'items'`.

**Perché solo BASSO:** nessun risultato sbagliato e nessun blocco, il file è rifiutato al caricamento. I nomi si trovano nel
compilatore di oggi (`compila.py` r. 137-180) e nel modello, che il contratto indica come riferimento. Chi legge solo il testo
però deve indovinarli.

**Correzione:** aggiungere in fondo a §8 l'esempio qui sotto. È provato: con 5 istruzioni il modello lo carica e fa 3 Vcycle
giusti (`tabella` va scritta con tutte e 32 le voci).

```json
{"isa": 4, "voli": 1, "F": 1, "NX": 1, "NY": 1, "R": 2048, "Rn": 256, "Rnd": 0, "W": 16384, "P": 4096, "L": 14,
 "Cp": 256, "X": 900, "Q": 2, "vcpl": 2000,
 "core": [{"fpga": 0, "core": 0, "Rd": 0, "init": [[10, 5]], "cassetta": [], "tabella": [0, 0, "... 32 voci"]}],
 "registri": {"q": {"w": 16, "padrone": [[0, 0, 10]], "copie": []}},
 "uscite": {"o": {"w": 16, "parole": [[0, 0, 11]]}},
 "ingressi": {"i": {"w": 16}},
 "memorie": {"m": {"fpga": 0, "core": 0, "base": 0, "w": 32, "parole_per_voce": 2, "profondita": 8}},
 "pacchi": {"q_basso": {"registro": "q", "bit": 0, "w": 1}},
 "derivati": [], "condizioni": [],
 "lotti": [{"tipo": "ingresso", "da": "host", "a": 0, "scadenza": 0, "voci": [{"ingresso": ["i", 0], "posti": [[0, 0]]}]},
           {"tipo": "uscita", "da": 0, "a": "host", "voci": [{"casella": 0, "uscita": ["o", 0]}]}]}
```

con la riga: "Un posto è [FPGA, core, registro]; `copie` è una lista di copie, ognuna con tutte le parole. `registri`, `uscite`,
`ingressi`, `memorie` e `pacchi` hanno per chiave il nome. Come in v2, ogni core ha anche `inizio` e `lunghezza`, e il
documento `bin_sha256`."

## Risposta alla domanda
- **Giusto:** sì, per quanto si può provare senza circuito. Nessun controesempio, né a mano né a caso.
- **Completo e non ambiguo:** sì per il comportamento di core, compilatore e host. Per il formato del file manca solo B1.
- **Il modello fa quello che dice il testo:** sì in tutto quello che ho provato. L'unico controllo che non può fare, lo stadio
  di una `LUT`, il testo lo dichiara.
- **I numeri tornano:** sì, con le eccezioni scritte in "NON verificato".

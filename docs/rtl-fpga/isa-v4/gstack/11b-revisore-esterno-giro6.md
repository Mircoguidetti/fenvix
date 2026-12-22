# Revisore esterno, giro 6 (22/12/2026)

**Esito: PULITO.** Critici 0, alti 0, medi 0, bassi 1.

Ho ricevuto solo i file e la domanda. Non ho aperto altri rapporti in `gstack/` (ne ho visto solo i nomi, elencando la
cartella). Ho lavorato su una copia in `/tmp/rev6-esterno`; nel repo ho scritto solo questo file.

## Rilievi

### B1 (BASSO): il testo non dice in che ordine viaggiano le parole di un lotto, né che il lotto porta il suo numero

- **Dove:** §5.1 dice che un lotto porta il numero del Vcycle e quello della corsa. §8 dice che l'indice nella lista è il
  numero del lotto. Da nessuna parte c'è scritto che le parole viaggiano nell'ordine di `voci`, né che il numero del
  lotto viaggia con lui. Con una coda per mittente (permessa da §5.1) chi riceve ne ha bisogno per sapere che lotto è.
- **Prova** (`/tmp/rev6-esterno/mio/ordine.py`): un host che manda le parole dei lotti di ingresso in ordine inverso non
  viola nessuna frase del testo. Sui 4 programmi a caso del gruppo provato (semi 5000-5039, V = 1) che hanno un lotto di
  ingresso con più voci, lo stato finale è sbagliato in 4 su 4, senza nessun errore. Con l'ordine di `voci` è giusto in 4 su 4.
- **Perché solo basso:** l'ordine di `voci` è la lettura naturale. Il modello fa così, e §13 dice che "il compilatore
  ordina le parole nel lotto". Chi legge il testo ci arriva, ma core e runtime li scrivono persone diverse.
- **Correzione:** in §5.1, dopo "Ogni lotto porta il numero del Vcycle...", aggiungere: "Porta anche il numero del lotto
  (l'indice in `lotti`, §8), tranne dove la coda è una per lotto. Le parole viaggiano nell'ordine di `voci`, una da 16 bit
  per voce."

## Che cosa ho provato e ha retto

1. **Macchina e host riscritti dal testo** (`mio/mio.py`, `mio/gira.py`). Ho scritto core, trasporto, host, banco, deposito,
   derivati, fotografia, caricamento e ripristino seguendo solo il testo, senza i controlli stretti del modello. Dal repo
   ho usato solo i circuiti a caso con il loro compilatore e interprete RTL, e la decodifica delle istruzioni.
   - Corsa grande: semi 6000-7999, V = 1 e V = 2, **3.991 programmi, 86.924 Vcycle, 0 errori**. Uscite a flusso, j, parola
     della fermata, registri, memorie e uscite da fermo sono uguali all'interprete.
   - Dentro: 12.270 corse reattive con un banco che ha memoria (ogni gruppo chiesto una volta sola), 9.674 a flusso, 3.642 a
     ingressi fermi, 2.351 da un Vcycle per i programmi che non reggono l'host reattivo, 3.562 fermate, 6.957 depositi con
     memorie e derivati.
   - A caso: pausa (anche più lunga del minimo) o clock fermo, buchi fra i periodi, Q da 1 a 3, una coda per lotto, per
     coppia o per mittente, ritardi fino a 400 cicli, partenze sfalsate, numeri di corsa vicini al giro dei 16 bit, veleno in
     tutto quello che secondo §2.5 non conta, tori 3 × 3 con 3 FPGA.
   - Il banco non ha mai visto un Vcycle poi buttato, e nessuna corsa si è bloccata.
   - Controllo della prova: con un'apertura sbagliata (stato di k accettato dal periodo k − 1) dà errore in 6 programmi su
     120; con le parole della fermata tenute dalla corsa prima, in 1 su 120. Quindi la prova vede gli errori.
2. **Fine anticipata con `basta`** (`mio/basta.py`): 596 programmi (V = 1 e V = 2), 2.384 corse con N = 2^32 − 1. Dopo il
   gruppo con `basta` l'host manda un solo gruppo in più, se V = 2, e poi smette. Il motore si ferma sempre al Vcycle
   giusto, con lo stato giusto.
3. **`prove_v4.py` rifatto intero:** 62 s, tutte e 17 le prove passano, e l'uscita è uguale riga per riga a `risultati/prove.txt`.
4. **Numeri del testo contro i file:** 856 / 398 / 458 programmi, 19.075 Vcycle, 242, 172, 457, 321, 142, 161, 96, 22, 20,
   116 su 116, 17 su 86, 4 su 860; 125 guasti su 125; 99 controlli = 90 + 2 + 7. Tornano tutti. Rifatte anche le misure dei
   circuiti: da 7 a 38 operazioni, fino a 94 con le letture anticipate.
5. **Conti di §9 e §10:** Python e awk danno le stesse righe. I totali 13 g e 6 g tornano. La matrice delle parole, VCPL e t_x sono
   quelli di `RISULTATI-A2.md` sez. 2.
6. **Tabella `isa-v4.csv`:** nessun campo sovrapposto ad altri o al codice. L'unica istruzione nuova è `XRCV`. Le altre hanno codice
   e campi della v2 più `u` (bit 15 in `LLD`, bit 0 altrove); `NOP`, `LST`, `LUT` e `XRCV` non lo hanno.
7. **Quando chi manda rallenta (§5.4):** il limite "tutto in Q periodi" è esatto. Con VCPL 40 le pause cominciano a 41, 81 e 121 cicli
   per Q = 1, 2 e 3.
8. **Pausa minima, assenza di blocchi, nomi fisici, copie di stato e uscite, numeri dei lotti:** ho rifatto i ragionamenti di §2.3, §2.4,
   §5.3, §5.4 e §5.5 cercando un controesempio. Non l'ho trovato.
9. **Rapporto con il compilatore di oggi:** `anticipa.py` (indirizzi, catene, valore 0 fuori misura), `impacchetta.py`,
   `compila.py` e `compila_fpga.py` (posti in comune, zeri fuori da `init`, ogni memoria in un posto solo). Le regole di §2.5, §6.3
   e §8 li coprono.

## Che cosa non ho verificato

- `guasti_v4.py` non l'ho rifatto (come chiesto): ho solo controllato i conti del suo file dei risultati.
- "1,39 volte" (§5.5) e "28 fermate su 57" (§5.5) rimandano a rapporti in `gstack/`, che non potevo aprire. Il primo è
  coerente con il conto: una fermata mandata al limite di §5.4 costa circa X cicli per Vcycle, cioè al più 1,42 con i numeri di §9.
- La mia macchina usa il compilatore di prova del repo: un errore nel compilatore che si annulla da solo non lo vedrei.
- Niente RTL, niente sintesi, niente chip veri: lo dichiara anche il contratto.

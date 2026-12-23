# traduttore-radice (lavoro in corso, 23/12/2026)

Piano: `docs/rtl-fpga/traduttore-radice/PIANO.md` (stato in fondo, sezione 9). Il codice della prova **non è ancora
scritto**.

- `casi/forme/`: i 26 file della sezione 5.1 (14 forme note, la 15ª, un caso in più). Top, reset e clock in `sonda/lista.txt`.
- `casi/aperte/`: le forme trovate dalle revisioni, con le attese scritte nella sezione 5.1 del piano.
- `casi/revisori/`: tutti i Verilog scritti dai revisori nei 5 giri, per rifarli come prova in più. Molti sono giusti o si
  fermano: non sono tutti errori.
- `sonda/`: codice **provvisorio** usato per scrivere il piano e corretto dai revisori fino al giro 6. Non è il codice finale: non
  segue ancora tutte le regole del piano (nomi leggibili, `full_case`, nomi dentro un `generate`). `prova.py` confronta un file con
  Verilator sul file originale; `radice.py`, `radice2.py` sono i passi 1-5; `tabella.py` è il passo 2 (indici, blocchi tolti,
  estensioni di segno letti dall'albero di Verilator); `innesto.py` lo attacca alla copia del convertitore; `regressioni_n5.py`
  rifà con questa strada i casi a caso di N5 che oggi passano.
- `casi/indice/`: i 5 file della 18ª forma (indice fuori misura), clock `clk=2`, senza reset.
- `casi/giro6/`: gli 88 file scritti dai revisori del giro 6 su indici e blocchi tolti, una cartella per revisore.
- `casi/expressions/`: i file piccoli delle espressioni che erano sbagliate (potenza, `x / x`, estensioni di segno).
- `casi/attesi.tsv`: tutti i casi noti con top, reset, clock ed esito atteso; `casi/rifai.py` li rifà e stampa solo quelli cambiati.
- `casi/a-caso/`: tre programmi che scrivono moduli a caso (`genera1.py` indici semplici, `genera2.py` indici difficili,
  `genera3.py` espressioni) e `corri.py`, che li confronta con Verilator. Il seme decide il modulo: lo stesso numero dà sempre lo stesso file.
- `raccolte/`: programmi della prova piccola sulle raccolte di test scritte da altri (sezione 5.4): `raccolte.tsv` (indirizzi e
  commit), `scarica.py`, `conta.py` (moduli utili, solo Verilator), `pilota.py` (campione), `elenco.py` (un elenco, una
  riga per caso), `rifai.py`, `cc.sh` (non ricompila il runtime di Verilator). I file delle raccolte non sono nel repo.
- `github/`: la stessa prova su GitHub Actions; `prova-uguale.tsv` sono i 180 file con l'esito misurato qui.

Dal 23/12/2026 il codice nuovo si scrive in inglese (regola di Mirco). Quello che c'è già resta com'è: la traduzione è un lavoro a parte.

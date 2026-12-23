# traduttore-radice (lavoro in corso, 23/12/2026)

Piano: `docs/rtl-fpga/traduttore-radice/PIANO.md` (stato in fondo, sezione 9). Il codice della prova **non è ancora
scritto**.

- `casi/forme/`: i 26 file della sezione 5.1 (14 forme note, la 15ª, un caso in più). Top, reset e clock in `sonda/lista.txt`.
- `casi/aperte/`: le forme trovate dalle revisioni, con le attese scritte nella sezione 5.1 del piano.
- `casi/revisori/`: tutti i Verilog scritti dai revisori nei 5 giri, per rifarli come prova in più. Molti sono giusti o si
  fermano: non sono tutti errori.
- `sonda/`: codice **provvisorio** usato per scrivere il piano e corretto dai revisori fino al giro 5. Non è il codice finale: non
  segue ancora tutte le regole del piano (nomi leggibili, blocchi `ALWNEVER`, `full_case`). Uso in `sonda/prova.py`.
- `casi/indice/`: i 5 file della 18ª forma (indice fuori misura), clock `clk=2`, senza reset.
- `raccolte/`: programmi della prova piccola sulle raccolte di test scritte da altri (sezione 5.4): `raccolte.tsv` (indirizzi e
  commit), `scarica.py`, `conta.py` (moduli utili, solo Verilator), `pilota.py` (campione), `elenco.py` (un elenco, una
  riga per caso), `rifai.py`, `cc.sh` (non ricompila il runtime di Verilator). I file delle raccolte non sono nel repo.
- `github/`: la stessa prova su GitHub Actions; `prova-uguale.tsv` sono i 180 file con l'esito misurato qui.

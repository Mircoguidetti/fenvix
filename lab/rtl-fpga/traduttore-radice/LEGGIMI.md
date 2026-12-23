# traduttore-radice (lavoro in corso, 23/12/2026)

Piano: `docs/rtl-fpga/traduttore-radice/PIANO.md`. Il codice della prova **non è ancora scritto**: il piano è fermo dopo 5
giri di revisione, in attesa di Mirco (sezione 9 del piano).

- `casi/forme/`: i 26 file della sezione 5.1 (14 forme note, la 15ª, un caso in più). Top, reset e clock in `sonda/lista.txt`.
- `casi/aperte/`: le forme trovate dalle revisioni, con le attese scritte nella sezione 5.1 del piano.
- `casi/revisori/`: tutti i Verilog scritti dai revisori nei 5 giri, per rifarli come prova in più. Molti sono giusti o si
  fermano: non sono tutti errori.
- `sonda/`: codice **provvisorio** usato per scrivere il piano e corretto dai revisori fino al giro 5. Non è il codice finale: non
  segue ancora tutte le regole del piano (nomi leggibili, blocchi `ALWNEVER`, `full_case`). Uso in `sonda/prova.py`.

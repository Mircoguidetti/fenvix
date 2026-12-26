# review sui risultati della corsia (26/12/2026)

gstack, skill `review`, seguita a mano. Oggetto: `RISULTATI.md` e quello che è cambiato dopo la review del circuito.

Pre-Landing Review: 0 critici, 2 informativi, corretti.
- [INFORMATIONAL] Le prove dello scambio e dei due clock cadevano su GitHub: 11 lavori di `run_tests.py`, più, in `run_faults.py`, il controllo "niente di cambiato" in ogni parte e 23 guasti del registro 0x30, più `cl-v4-merge/fault_in_real_file.py`. Motivo: file di prova rimasti indietro. `core-v4-shell/banco/macchina_finta.sv`, che sta al posto della macchina nelle prove del ponte, non aveva i quattro parametri della corsia. `core_alone.py` aspettava 2.022 programmi di `prove4.py`, che ora sono 2.037. Il circuito non è cambiato. Era sfuggito alle prove veloci fatte prima nel container, che non passavano dal ponte da solo.
- [INFORMATIONAL] Le prove del clock cercavano Yosys in una cartella diversa da quella della macchina di GitHub: `.github/workflows/lane-circuit.yml` ora dice dove sta.

Gate edits: `core_alone.py`, da 2.022 a 2.037 programmi: il controllo resta, il numero è quello di oggi (15 programmi in più, "dopo un programma muto"). Nessun controllo tolto.

Numeri del foglio ricontrollati con i file: casi di `prove5.py` 395 + 395 + 395 + 394 = 1.579; guasti 17 × 7 = 119; programmi del compilatore 40 × 5 = 200.
Il lettore di fuori: `03b-revisore-esterno-risultati.md`.

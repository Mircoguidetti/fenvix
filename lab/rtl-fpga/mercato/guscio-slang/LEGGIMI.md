# Controllo a 0 € che un guscio non usi costrutti propri di Verilator (18/12/2026)

Perché: il Piano B della fase 5 compila il guscio nel simulatore a pagamento del cliente. Compilarlo con Verilator non
basta a dire che è SystemVerilog standard: Verilator accetta anche costrutti suoi (prova del revisore del giro 3:
`$c(...)` compila con Verilator 5.054 con uscita 0). Serve un secondo strumento che legga lo standard IEEE 1800.

Strumento: slang (compilatore SystemVerilog aperto), pacchetto Python `pyslang==9.1.0`, installato solo come pacchetto
già compilato (`--only-binary :all:`) in una cartella isolata fuori dal repo (`/home/claude/venv-slang`).

Comando: `/home/claude/venv-slang/bin/python -I prova.py solo_verilator.sv standard.sv misto.sv > uscita.txt`
(esce con 1 se un file ha errori o funzioni di sistema sconosciute).

Risultato (MISURATO, `uscita.txt`):
- slang segnala una funzione di sistema sconosciuta solo come **avviso** (`[-Wunknown-sys-name]`), non come errore: il
  controllo va fatto su quell'avviso, e `prova.py` conta proprio quello (giro 4 di revisione: la prima versione contava
  solo gli errori e avrebbe lasciato passare `$c`).
- `solo_verilator.sv` (usa `$c`, che esiste solo in Verilator): 1 funzione sconosciuta → NON STANDARD. Il commento
  `/*verilator public_flat_rw*/` è un commento e non dà avvisi: per gli altri simulatori non conta.
- `standard.sv` (funzione DPI-C importata, come il guscio): 0 → ok (solo un avviso di conversione di segno).
- `misto.sv` (due funzioni DPI-C e un `$c` in mezzo): 1 → NON STANDARD. È il caso che il controllo deve fermare.

Cosa vuol dire: quando il guscio della fase 5 esisterà (G0, `PIANO-v4.md`), si può controllare a 0 € con slang che non
usi funzioni di sistema proprie di Verilator. NON vuol dire che VCS, Xcelium o Questa lo eseguano: quello si prova solo
con una licenza (sì di Mirco).

# Moduli piccoli per le fermate del convertitore di N5 (22/12/2026)

Tutti i casi si rifanno con `bash rifai.sh CARTELLA` (esce con 0 solo se ogni caso ha l'uscita della tabella e la parola attesa nell'ultima riga del log).

Comando per un caso, dalla cartella del repository, con `source /home/claude/strumenti/ambiente.sh`:

    PATH=/home/claude/strumenti/venv/bin:$PATH python -I lab/rtl-fpga/n5-clock/fnxir2/converti2.py verilog FILE --top TOP --clock clk=2 -o OUT

| File | Top | Esito (MISURATO) |
| --- | --- | --- |
| `filo.v` (clock da un filo, `assign c2 = clk`) | `filo` | si ferma, D6 (uscita 2) |
| `sotto.v` (clock da una porta di un sottomodulo) | `cima` | passa (uscita 0) |
| `v95.v` (`output q;` e poi `reg q;`, stile Verilog-1995) | `v95` | si ferma, D6 (uscita 2) |
| `v01.v` (`output reg q`) | `v01` | passa (uscita 0) |
| `fpga_ram_varianti1.v` (`fpga_ram` di `mmu_unico.v` r. 672-723, non cambiato, 1 istanza da 48 bit) | `cima` | passa, 1 memoria |
| `fpga_ram_varianti2.v` (2 istanze: 48 e 42 bit) | `cima` | passa, 2 memorie |
| `fpga_ram_varianti3.v` (3 istanze: 48, 42 e 4 bit) | `cima` | passa, 3 memorie, dal commit 47210950 di N5 (22/12); prima si fermava: "memoria senza valore iniziale che circt-verilog non tiene come memoria: fpga_ram.mem" |
| `regfile_due_blocchi.sv` (regfile riscritto: scrittura della memoria in un blocco suo; revisore esterno del giro 6) | `rf2` | passa (1 memoria) |

La conversione della MMU con i blocchi riscritti fatta dal revisore esterno del giro 4 ha il log in
`/home/claude/agw/rev-u5-est4/conv-mmu-clk.log`; quella con le tre riscritture del revisore esterno del giro 5 in
`/home/claude/agw/rev-u5-est5/conv-mmu-i0-r2.log` (fuori dal repository).

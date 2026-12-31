# ripartenza: quanto ci mette Vivado a rifare un solo pezzo cambiato

Un pezzo vero di circa 26.000 LUT, una modifica (200 LUT cambiate, 300 nuove), e Vivado che rifà **solo** quel pezzo dentro una parte fissa già pronta (DFX, Abstract Shell).
Su una macchina AWS normale (m7i.4xlarge), senza scheda FPGA. Approvata da Mirco il 31/12/2026: massimo 20 $ in tutto.

**Soglia scritta prima:** passa se il totale di `b_fretta` o di `b_normale` è al massimo 15 minuti, con tutti i fili collegati. Meta: 5 minuti.

## Cosa ha verificato / cosa NON ha verificato

- Verificato qui, gratis: `aws/run.sh` contro un AWS finto dietro la vera AWS CLI (pagina chiusa a ogni chiamata, quota, prezzo, allarme rifiutato, tetto delle corse); i due file Tcl con un
  interprete Tcl vero e comandi Vivado finti; i due pezzi letti da Yosys senza errori.
- **Non verificato:** i file Tcl su Vivado vero, perché qui non c'è. La prima corsa può fermarsi per un errore di Vivado: le righe `FNX|errore` e `FNX|coda` dicono quale.
- **Non misurato nemmeno dalla corsa:** il passaggio dal codice sorgente alle LUT (il pezzo arriva a Vivado già tradotto in LUT); un clock veloce (il vincolo è 100 ns, quindi Vivado
  lavora con molto margine e può metterci meno che con un clock stretto); un pezzo solo su un chip quasi vuoto, non 16 insieme; le memorie sono sostituite da porte; il tempo di caricamento sulla scheda.

## Uso (AWS CloudShell, us-east-1)

```
export FNX_SHA=<commit> FNX_SPENDO=si; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/ripartenza/aws/run.sh | bash
```

Lo stesso comando riprende una corsa già partita, o ne rimostra i risultati: non accende una seconda macchina. I risultati vanno letti entro circa due ore dalla fine della corsa: poi la
macchina si cancella, e un'ora dopo AWS butta le righe. Freni: spegnimento dall'interno a 5 ore, allarme AWS che la termina da fuori,
al massimo 3 corse in tutto. Conto peggiore: 5,62 $ a corsa, 16,85 $ in tutto, tasse comprese (`tests/kit.py times`). Niente chiavi, niente bucket.

| File | Cos'è |
| --- | --- |
| `base.tcl`, `rifai.tcl` | la preparazione, una volta sola; il rifacimento cronometrato |
| `pezzo_a.v`, `pezzo_b.v`, `sopra.v` | il pezzo, il pezzo modificato, la parte fissa |
| `aws/` | il comando, cosa gira sulla macchina, tempi e tetti |
| `tests/` | `FNX_AWSCLI=<venv con awscli==1.46.3> TCL_PYTHON=<python con tkinter> python3 tests/kit.py` |

## Revisione (31/12/2026)

gstack 1.116.2.0 (`review`, 4 lettori indipendenti): un difetto serio, trovato da tutti e quattro e corretto con la sua prova (una corsa pagata poteva sfuggire al conto delle 3 corse), più
rilievi minori corretti o dichiarati sopra. Revisore esterno nuovo sulla versione corretta: **PULITO** (0 critici, 0 alti, 0 medi, 1 basso).

Basso lasciato com'è, perché sbaglia dal lato sicuro: se la pagina si chiude nell'istante in cui la terza corsa viene chiesta e AWS non ha acceso niente, quella corsa resta contata e il comando si rifiuta di riprovarla.

`pezzo_a.v` e `pezzo_b.v` sono ricavati da un RocketTile di [Rocket Chip](https://github.com/chipsalliance/rocket-chip) (codice aperto; licenze: `LICENSE.Berkeley`, `LICENSE.SiFive` e `LICENSE.jtag` di quel repository).

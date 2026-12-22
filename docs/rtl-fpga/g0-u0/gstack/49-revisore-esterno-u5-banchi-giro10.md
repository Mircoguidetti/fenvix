# Revisore esterno, U5 banchi, giro 10 (22/12/2026)

Bersaglio: `git diff 3e411760 5921b194 -- lab/rtl-fpga/g0-u0/u5`. Revisore: istanza di Claude indipendente, senza skill.
Prove in `/home/claude/agw/rev-u5-est10/`.

## Cosa ho verificato / cosa NON ho verificato
- Verificato: `rifai.sh` rifatto; esito contro `risultati/prove-d6.txt`; 4 convertitori finti; il diff di 47210950 su
  `converti.py`; che 47210950 e 5b6af70b stanno dentro 5921b194 e che da 5921b194 a HEAD non cambiano né il convertitore né u5.
- NON verificato: la conversione della MMU intera con il convertitore di oggi (150-180 s, 4-5 GiB; non rifatta).

## Prove
1. `bash lab/rtl-fpga/g0-u0/u5/banchi/prove-d6/rifai.sh /home/claude/agw/rev-u5-est10/vero` → `uscita=0`, 8 casi
   "atteso", `fpga_ram_varianti3 ... 3 memorie`; `diff` con `banchi/risultati/prove-d6.txt`: **uguale**.
2. Controllo contro esiti sbagliati: copia di `prove-d6/` in un albero finto con un `converti2.py` finto che chiama
   quello vero e cambia solo fpga_ram_varianti3:
   - scrive "2 memorie", uscita 0 → `NON ATTESO`, `esito: 1`, uscita 1;
   - si ferma col vecchio messaggio `fpga_ram.mem`, uscita 2 → `NON ATTESO`, uscita 1;
   - scrive "13 memorie", uscita 0 → `NON ATTESO`, uscita 1 (il confine prima della cifra funziona);
   - scrive "ERRORE: 3 memorie ...", uscita 0 → passa come atteso. Caso artificiale (un convertitore che esce con 0
     dopo un errore), non lo conto come rilievo.
3. Il diff di 47210950 fa le due cose che i testi dicono: una voce per nome nella sonda e `(?!\.)` dopo `seq.firmem`
   (quindi `read_port` non conta).

## Rilievi
- **MEDIO** — `banchi/RISULTATI.md`, aggiornamento del 22/12 sera: "La MMU ... restano gli altri due ostacoli scritti
  sotto (clock da `gated_clk_cell` e uscite alla Verilog-1995, D6)". Lo stesso file dice che dopo i due D6 la MMU si
  ferma anche su S8c-bis (r. 54, 154, 172-174: `x_ct_mmu_ptw/lsu_data_flop: valore di reset asincrono non costante`,
  conversione del revisore del giro 5) e che sulle SRAM, "con il conteggio corretto", c'è la fermata Q1 (r. 177).
  Prova: `grep -n "S8c-bis" lab/rtl-fpga/g0-u0/u5/banchi/RISULTATI.md` → r. 54, 154, 174, 219. Gli ostacoli noti che
  restano sono almeno tre (più S3/Q1), non due. In più r. 151-154 ("servono almeno quattro cose ... il conteggio delle
  memorie (sopra)") non dice che la prima è già corretta. Correzione: "restano almeno tre ostacoli noti (i due D6 e
  S8c-bis), più Q1/S3 dopo" e una nota "(corretto in 47210950)" vicino a "il conteggio delle memorie".
- Nessun CRITICO, nessun ALTO.

## Esito
**PULITO** (0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO). Il MEDIO va corretto e ripassato da un revisore nuovo.

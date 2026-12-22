# Revisore esterno, giro 3: modo 3, 15 corse in più e velocità su lr10 (22/12/2026)

Revisore indipendente (un'altra istanza di Claude). Ha ricevuto solo i file e la domanda.

**Cosa ho guardato:**
- `git diff 55169eab 699edbd7 -- lab/rtl-fpga/g0-u0/agenti lab/rtl-fpga/g0-u0/u5`: 10 file, +318 −64.
- I file interi di `agenti/`: `RISULTATI.md`, `guscio_multi.cpp`, `costruisci_agenti.sh`, `rifai_agenti.sh`,
  `misura_agenti.sh`, `analisi_agenti.py`, `analisi_agenti.awk` e `risultati/`.
- `u5/RICOGNIZIONE.md`.
- I rilievi dei giri prima: `17-*`, `18-*`, `19-*` e `20-*`.
- Gli eseguibili di `/home/claude/agw/lav` (`n1/`, `n8/`). Li ho solo letti e lanciati, con i log in `/tmp/rev22`.

**La domanda:** quello che afferma `RISULTATI.md` è vero e dimostrato? Guardo soprattutto la risposta in breve, la
sezione "Il modo 2 più caro" con il modo 3 e la tabella della velocità su lr10. E i rilievi dei giri prima sono
corretti davvero?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

La tabella in cima è giusta e torna con i file. Anche la conclusione centrale del modo 3 è vera: il tempo in più del
modo 2 non c'è quando il modello C++ non gira sulla CPU. L'ho rifatta con corse alternate. C'è però un problema nella
frase "il modo 3 costa come il modo 1 **o meno**" e nei numeri che ne vengono (2,02-2,08×, "la tabella è la più
prudente"). Quella frase viene dal confronto fra corse fatte in due giorni diversi. Con corse alternate non regge:
modo 3 e modo 1 sono uguali entro il ±6%, e con UVM 2020 il modo 3 costa un po' di più (MEDIO 1).

## Rilievi

### MEDIO 1. "Il modo 3 costa come il modo 1 o meno" viene da corse fatte in due giorni diversi; con corse alternate sono uguali entro il ±6%

**Dove:** `agenti/RISULTATI.md`:
- r. 58-62 (risposta in breve, "Condizione"): "Lì il banco costa **come nel modo 1 o meno** (MISURATO ...)", poi
  "8 agenti danno 2,02-2,08× con RT 0 e 1,79-1,83× con RT 10 µs: la tabella sopra ... è il numero più prudente".
- r. 179: "Nel prodotto il banco costa come nel modo 1 o un po' meno, quindi la tabella in cima ... è prudente".
- r. 244 (Revisioni): "come nel modo 1 o meno".
- Anche la colonna "velocità su lr10 con il modo 3" della tabella della sezione "Il modo 2 più caro".

**Prova 1: i due modi sono stati misurati in momenti diversi.** Le date dei log in `/home/claude/agw/lav/n8`:

| Log | Data |
| --- | --- |
| `corsa-rtl-uvm17-1.log` | 21/12 21:28 |
| `corsa-rtl-uvm17-10.log` | 21/12 23:09 |
| `corsa-rip-uvm17-1.log` | 22/12 02:44 |
| `corsa-rip-uvm17-10.log` | 22/12 02:52 |

Quindi B1 (modo 1) è misurato il 21/12 e B3 (modo 3) il 22/12, più di 3 ore dopo. Per la relazione stessa la
macchina cambia fino al 52% fra una ripetizione e l'altra (r. 104). I numeri della relazione danno un modo 3 più basso
del 4-15%: 36,47 contro 42,89, 40,17 contro 46,26, 10,81 contro 11,29 e 13,51 contro 14,41 µs. Questa differenza
è più piccola dello spostamento della macchina fra i due momenti, quindi il confronto non la può dimostrare.

**Prova 2: corse alternate.** Ho lanciato gli eseguibili `lav` di `obj-rtl-*` e `obj-rip-*`, con
`FNX_TRACCIA=$L/nN/uscite.bin`, sempre gli stessi `+FIRMWARE` e `+FNXM`. Lo script è `/tmp/rev22/alterna.sh` e i dati
sono in `/tmp/rev22/alt.csv`. Ogni giro fa una dopo l'altra rtl-base, rtl-uvm17, rtl-uvm20, rip-base, rip-uvm17 e
rip-uvm20. Ho fatto 5 giri con 8 copie e 5 con 1 copia. Le 60 corse escono con 0, hanno "G0 base: OK" o
`UVM_ERROR : 0` e l'impronta attesa (`00ef9d4098959b85` e `25f95a66e5a3a271`). Ecco le mediane, in µs per ciclo:

| N | UVM | B1 modo 1 | B3 modo 3 | B3 / B1 | B3 − B1 in ogni giro (µs) | velocità RT 0 con il modo 3 / con il modo 1 |
| --- | --- | --- | --- | --- | --- | --- |
| 8 | 2017 | 57,60 | 51,43 | 0,89 | −6,5 −3,7 −3,3 +2,3 −8,0 | 1,89 / 1,77 |
| 8 | 2020 | 57,29 | 59,91 | 1,05 | +6,5 −1,8 +2,7 −3,2 +9,4 | 1,72 / 1,77 |
| 1 | 2017 | 17,98 | 18,29 | 1,02 | +0,2 −2,2 +1,4 +4,9 −0,1 | 2,32 / 2,33 |
| 1 | 2020 | 18,52 | 19,60 | 1,06 | +1,3 −1,0 −2,4 −0,9 +1,9 | 2,27 / 2,32 |

Le velocità vengono dalla formula della relazione (T_VER = 10⁶/9270, T_NOI = 10⁶/27800). In queste corse la
macchina andava più piano che nel CSV: rtl-base con 8 copie 5,41 contro 4,61 µs. Mentre correvo girava anche un `Vtb`
di un'altra sessione (`/tmp/rev21/corse.sh`, visto con `ps`). Uno lo vede su 4 core. Per questo non confronto i
valori assoluti con quelli della relazione: confronto solo il modo 3 con il modo 1 nello stesso giro.

**Cosa ne segue.**
- **Regge** la conclusione che conta: senza il modello C++ sulla CPU il banco costa come nel modo 1. Le due cose sono
  uguali entro il ±11%, mentre il modo 2 a coppie con 8 copie arriva a 94,38 µs con UVM 2020. Quindi il tempo in più
  del modo 2 viene dal modello che gira accanto, e il caso meno favorevole del modo 2 non vale per il prodotto. È
  giusto anche che la tabella in cima usi il modo 1.
- **Non regge** "o meno" e "un po' meno". In 3 casi su 4 il modo 3 alternato costa più del modo 1 (1,02-1,06×). Con
  UVM 2020 e 8 agenti, il modo 3 dal nostro lato dà 1,72× contro 1,77× della tabella in cima. Quindi la tabella in
  cima non è "il numero più prudente": è più o meno lo stesso numero (±3-7% sulla velocità). Anche i numeri
  "2,02-2,08×" e "1,79-1,83×" mescolano un B1 del 21/12 con un B3 del 22/12, e la differenza fra i due viene dalla
  macchina, non dal banco.
- Non cambia nessuna decisione: la tabella in cima resta quella. È un MEDIO, non un ALTO.

**Come si sistema:**
- Si scrive "il banco costa come nel modo 1 (entro il ±6% con corse alternate; il modo 3 e il modo 1 della relazione
  sono di giorni diversi)".
- Si toglie "o meno", "un po' meno" e "il numero più prudente".
- I 2,02-2,08× e 1,79-1,83× si tolgono, oppure si rifanno con modo 1 e modo 3 alternati nella stessa serie:
  `misura_agenti.sh LAV 10 "1 8" rtl-base rtl-uvm17 rtl-uvm20 rip-base rip-uvm17 rip-uvm20`, circa 25 minuti.
- Si aggiorna `analisi_agenti.py` / `.awk` se la velocità del modo 3 resta.

### BASSO 1. "Meno del 10%" viene dai numeri del giro 1; con il CSV di oggi lo stesso conto fa circa il 31%

**Dove:** `agenti/RISULTATI.md` r. 155: "Questi miss da soli non bastano a spiegare il tempo in più (revisione gstack
del giro 2: meno del 10%)".

**Prova.** La revisione gstack del giro 2 (`19-*`, MEDIO 1) ha fatto questo conto: prende il tempo per miss di UVM
2017 e lo usa per UVM 2020. Con il CSV di allora, modo 2 meno modo 1 era 6,68 µs (UVM 2017) e 71,00 µs (UVM 2020):
6,68 / 4.779,6 × 4.230,6 / 71,00 = **8,3%**. Con il CSV di oggi (`analisi_agenti_awk.txt`) le differenze sono
20,07 e 57,83 µs: 20,07 / 4.779,6 × 4.230,6 / 57,83 = **30,7%** (comando `python3 -c` rifatto da me). "Non bastano"
resta vero. Il numero "meno del 10%" invece non vale più con i dati che la relazione usa.

**Come si sistema:** scrivere "circa il 30% con lo stesso conto della revisione del giro 2", oppure togliere il
numero. Non cambia la conclusione: la causa la decide il modo 3.

### BASSO 2. `rifai_agenti.sh`: minuti del modo 3 e schema delle corse con 8 copie

**Dove:** `agenti/rifai_agenti.sh` r. 8 ("circa 4 min di costruzione, 6 min di registrazione e 18 min di corse per
N = 1 e 8") e `RISULTATI.md` r. 94-96 ("rifà tutto da zero con lo stesso schema (3 ripetizioni con il guscio, 10
senza) ... più circa 30 minuti per il modo 3").

**Prova.**
- **Corse:** la somma dei `secondi` delle 60 righe `rip-*` del CSV fa 695,6 s, cioè **11,6 min, non 18**.
- **Costruzione:** `agw/lav/modo3.txt` dà 7 + 5 + 73 + 88 + 4 + 5 + 70 + 86 = 338 s, cioè 5,6 min, non 4.
- **Registrazione:** `n1/registra.log` e `n8/registra.log` danno 26,7 e 275,9 s, cioè 5 min: va bene.
- **Totale:** circa 22 min, non "circa 30". Resta un ordine di grandezza giusto.
- **Schema:** il CSV ha 8 ripetizioni di gus con 8 copie (le 5 in più del giro 2). `rifai_agenti.sh` ne rifà 3, e non
  c'è nessuno script che rifaccia le 5 alternate. La relazione dice lo schema giusto fra parentesi, ma "lo stesso
  schema" non è più quello del CSV.

**Come si sistema:**
- Scrivere 12 min di corse, 6 min di costruzione e circa 25 min in tutto.
- Aggiungere a `rifai_agenti.sh` le 5 ripetizioni alternate con 8 copie (`PRIMA=4 misura_agenti.sh LAV 8 8 gus-base
  gus-uvm17 gus-uvm20`), oppure scrivere che non le rifà.

## Cosa ho controllato e trovato giusto

| Cosa | Prova | Esito |
| --- | --- | --- |
| Le due analisi rifanno i file | `python3 -I analisi_agenti.py risultati/misure_agenti.csv` e `awk -F, -f analisi_agenti.awk ...`: `diff` vuoto con `analisi_agenti.txt` e `analisi_agenti_awk.txt` | vero |
| 231 corse (156 + 15 + 60), tutte valide | `wc -l` = 232 (con l'intestazione); conteggi per variante: gus con 8 copie 8 ciascuna, rip 10 ciascuna con 1 e 8 copie; `analisi_agenti.py`: "231 corse valide" | vero |
| Tabella della velocità in cima (B, quota, RT 0/2/10) | uguale alle righe "N=..." di `analisi_agenti_awk.txt` per i 4 N e le 2 versioni | vero |
| 4,51 / 4,55 (mediane), 4,74 / 4,42 (retta), 11-16 µs con 1 agente, 43-46 µs con 8 | `analisi_agenti_awk.txt` e `analisi_agenti.txt` | vero |
| Quota 20% con 3,6-4,5 agenti, 50% con 21-22 | awk 4,5 / 3,8 e 22,4 / 21,5; py 4,3 / 3,6 e 21,4 / 21,9 | vero |
| "Il fatto": le 16 mediane modo 2 / modo 1 e l'eccezione di UVM 2020 con 1 agente | `analisi_agenti_awk.txt` (16,21/11,29 ... 104,09/46,26; 12,73 contro 14,41) | vero |
| A coppie da 20,25 a 123,26 (mediana 49,84) e da −7,81 a 175,68 (mediana 94,38); ripetizione 6: 340,0 contro 344,9 s | ricalcolato dal CSV: UVM 2017 [53,1 123,3 46,6 82,0 116,0 33,3 44,3 20,3], UVM 2020 [120,8 175,7 104,1 104,8 84,6 −7,8 75,1 43,8] | vero |
| Caso meno favorevole 1,10 / 1,08 / 1,03 (mediane), 1,25 / 1,23 / 1,15 (medie) | file delle due analisi | vero |
| Mediane del modo 3 (0,692, 11,505, 14,207; 2,931, 39,399, 43,098) e "entro il 17%" | ricalcolate dal CSV; massimo/minimo più grande 1,165 (rip-base, 1 copia) | vero |
| B del modo 3 (10,81, 13,51, 36,47, 40,17) e velocità 2,55 ... 1,79 della tabella | `analisi_agenti_awk.txt` e `.txt` (le formule sono giuste; il problema del confronto è il MEDIO 1) | vero come conto |
| Il guscio `rip` non carica il motore e fa le stesse chiamate DPI | `guscio_multi.cpp`: con `GUSCIO_RIPETI`, `gm_inizia` esce prima di `fnxm_carica`, `gm_ingressi` tiene gli ingressi e `gm_vcycle` legge un record senza `fnxm_vcycle`; `gm_uscite` è uguale | vero |
| Dimensione del file delle uscite (14,9 MB e 119,3 MB) | `ls -l`: 14.916.816 = 621.534 × 24 B e 119.334.528 = 621.534 × 192 B (6 parole da 4 B per copia, più lo stato iniziale) | vero |
| Le registrazioni finiscono bene | `n1/registra.log` e `n8/registra.log`: `$finish`, la riga "G0 base: OK" è controllata da `rifai_agenti.sh`, `modo3.txt`: "registra rc 0" | vero |
| Il banco UVM nel modo 3 è allineato al file (stesso reset, stessi cicli) | le 60 corse del CSV e le 30 rip mie: 621.533 cicli, `UVM_ERROR 0`, impronta attesa. Se il banco fosse sfasato sul file, le scritture viste dallo scoreboard cambierebbero | vero |
| Il tempo in più del modo 2 non c'è nel modo 3 | B3 (36-40 µs nel CSV, 51-60 nelle mie corse più lente) contro il modo 2 a coppie con 8 copie: con UVM 2020, 7 coppie su 8 sopra 40,17 µs | vero (il "o meno" no: MEDIO 1) |
| `rifai_agenti.sh`, modo 3 | costruisce reg/rip, registra con `FNX_TRACCIA`, controlla "G0 base: OK" e fa 10 ripetizioni alternate (`misura_agenti.sh` gira prima sulle ripetizioni, poi sulle varianti) | vero (minuti: BASSO 2) |
| Tempo di macchina del giro 2, "circa 2 h" | 15 corse gus 5.281,8 s (1,47 h) + 60 rip 695,6 s + costruzione 338 s + registrazioni 303 s ≈ 1,8 h | vero |
| `u5/RICOGNIZIONE.md`: `Makefile` r. 354 (`$(MAKE) -C $(DVMMU_DIR) ... libdvmmu.a`), r. 356-357 (`-I$(DVMMU_DIR) -I$(DVMMU_DIR)/whisper`, compila `whisper_dv_mmu_dpi.cpp`), `#include "DvMmu.hpp"` a r. 33, tipi `WdRiscv::*` | clone di `tenstorrent/tt-riscv-mmu-tb` al commit `b0847b7` | vero |

**I rilievi dei giri prima sono corretti davvero:**
- **ALTO del giro 2 esterno** (la prova con cachegrind non conteneva il fenomeno): è corretto. Le 15 corse in più
  mostrano un rumore enorme (UVM 2020 sotto UVM 2017 in 2 coppie su 5), quindi la frase "non è rumore" doveva cadere,
  ed è caduta. Il modo 3 dà la prova che mancava sulla causa. Resta il limite del MEDIO 1, ma solo su "o meno".
- **MEDIO del giro 2 gstack** (il tempo in più non viene dalla cache): è corretto. Il testo dice ora che il meccanismo
  non è verificato. Resta solo il numero vecchio del BASSO 1.
- **BASSI del giro 2** (2,2-2,7 min; eccezione di UVM 2020 con 1 agente; cartella finta per la MMU): sono corretti e
  verificati sopra.
- **Giro 1** (rumore 52%, 31-34 min, covergroup, sequencer, Antmicro, Ibex): già verificati nel giro 2 esterno. Le
  frasi non sono cambiate in questo diff.

## Tabella dei giri (revisore esterno)

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 esterno | 0 | 0 | 2 | 5 | PULITO |
| 2 esterno | 0 | 1 | 0 | 3 | NON PULITO |
| 3 esterno (questo) | 0 | 0 | 1 | 2 | **PULITO** |

I MEDI e i BASSI provati si correggono o si scrivono con il motivo. Per la regola del progetto la correzione ripassa da
un revisore nuovo.

## Cosa non ho verificato

- Se, con la macchina senza altri programmi, il modo 3 alternato resta uguale al modo 1. Durante le mie corse girava
  anche un `Vtb` di un'altra sessione. Il confronto è comunque alternato, quindi tutti e due i modi avevano lo stesso
  carico in media.
- Il modo 2 alternato con il modo 3 nella stessa serie (circa 6 minuti per corsa con 8 copie): non l'ho fatto. La
  conclusione "il tempo in più viene dal modello" si appoggia su modo 2 e modo 3 dello stesso 22/12, a 15 minuti di
  distanza, e sulla differenza grande (circa 2 volte con UVM 2020).

**Dove ho lavorato:** solo in `/tmp/rev22`. Ci sono lo script `alterna.sh`, i dati `alt.csv` e le uscite delle due
analisi. Clone e log li ho cancellati. Gli eseguibili di `agw/lav` li ho solo lanciati, con le uscite in `/tmp/rev22`.
Nel repo ho scritto solo questo file, senza commit né push. `21-review-agenti-giro3.md`, non tracciato, non è mio:
l'ho trovato già lì.

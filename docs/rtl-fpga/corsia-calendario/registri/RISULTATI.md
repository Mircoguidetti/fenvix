# Banco dei registri della corsia a gruppo: celle, prove e frequenza (19/12/2026)

Richiesta: Mirco, 19/12 13:47 UTC ("Si"): sintesi gratuita del banco a gruppo (8 porte di scrittura, circa 16 di
lettura, 365-1.931 registri), controllo della piena frequenza, piano B con due gruppi da 4. Piano approvato: `PIANO.md`
versione 7 (4.096 registri, scelta di Mirco del 19/12 16:14 UTC). Costo fin qui: 0 €. Tutti i file sono in
`lab/rtl-fpga/corsia-calendario/registri/` (codice) e qui (documenti); il motore, il compilatore, l'interprete e i
file delle fasi non sono cambiati: si usano da fuori.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo),
DICHIARATO (venditore).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** porte di lettura e scrittura e registri per banco della corsia (passo 1) su PicoRV32 k 16, Rocket
  piccolo k 64, Rocket grande k 128 e Rocket a 6 core k 256; VCPL del calendario con i vincoli dei banchi (passo 4) su
  PicoRV32, Rocket piccolo e Rocket grande, anche con 2 copie e con due gruppi da 4; il Verilog della corsia
  (`corsia.v`) contro un modello della ISA in Verilator (5 forme, 20 programmi a caso ciascuna) e con 4 guasti messi
  apposta (tutti trovati); il calendario vero del PicoRV32, con i suoi registri, rigiocato in Verilator (0
  differenze; con il riuso dei registri anticipato di 2 o più cicli la prova lo trova); le celle di Yosys 0.72 per 5
  forme.
- **STIMATO:** il costo in core normali per FPGA (formula di N4); i due incroci fra la corsia e i core normali (non
  nel Verilog); le 8 memorie di programma (8 URAM).
- **NON verificato:** la frequenza. Yosys conta celle e non misura i tempi; Vivado qui non c'è (i siti AMD sono
  bloccati dalla rete). I file per la corsa su AWS sono pronti e provati con un Vivado finto; la corsa chiede il sì di
  Mirco (circa 1,4 €, al più 1,8 €, STIMATO). Ancora in corsa: calendario vincolato del Rocket a 6 core e porte e
  calendario vincolato del Rocket a 64 core (circa 6 ore di calcolo, §6).

## 1. Risposta breve

- **Il vincolo dei banchi costa poco nel calendario** (MISURATO): VCPL 160 contro 155 sul PicoRV32 (+3%), 666 contro
  668 sul Rocket piccolo (uguale), 747 contro 737 sul Rocket grande (+1%). Contro il compilatore di oggi: 4,11×,
  2,49×, 2,18× (senza vincolo erano 4,25×, 2,48×, 2,21×).
- **Il Verilog fa quello che il calendario chiede** (MISURATO): 0 differenze su 2.774 letture e 1.232 uscite del
  calendario vero del PicoRV32, con 239 registri riusati da più valori, 456 letture a distanza esatta Lf
  (dall'inoltro) e 112 arrivi letti al primo ciclo utile.
- **Celle** (MISURATO, Yosys): la forma scelta (8 posti, 4 copie, Lf 2) è 29.104 LUT (di cui 6.272 LUT per 784 RAM
  di LUT), 1.496 FF, 8 DSP, 0 BRAM. Con gli incroci (STIMATO) 55.182 LUT, il 4% dei LUT della VU47P.
- **Costo in core normali** (STIMATO, formula di N4): **0 core**. I core normali oggi sono legati dai BRAM (420/504
  per FPGA) e la corsia non ne usa; i LUT e gli URAM restano sopra il tetto dei BRAM anche con gli incroci per 256 core.
- **Frequenza:** NON verificata. Serve la corsa su AWS (§5).

## 2. Porte e registri (passo 1, MISURATO)

Calendario finale del piano B 2 senza vincoli, rifatto con le opzioni di `rifai.sh`; il VCPL rifatto è uguale al
`.json` in ogni corsa. File: `risultati/porte-*.json`.

| Corsa | VCPL | Letture max per ciclo (indirizzi diversi) | Arrivi max per ciclo | Core che mandano / ricevono | Archi a distanza Lf | Registri (compilatore, un banco) | Somma dei 16 banchi | Banco più pieno |
|---|---|---|---|---|---|---|---|---|
| PicoRV32 k 16 | 155 | 28 (26) | 8 | 16 / 16 | 660 | 411 | 427 | 34 |
| Rocket piccolo k 64 | 668 | 28 (25) | 8 | 64 / 63 | 2.705 | 998 | 1.047 | 72 |
| Rocket grande k 128 | 737 | 29 (27) | 8 | 119 / 120 | 3.293 | 1.159 | 1.198 | 95 |
| Rocket a 6 core k 256 | 1.787 | 28 (25) | 8 | 171 / 177 | 6.939 | 1.886 | 2.096 | 157 |

Le letture sono più delle "circa 16" della richiesta: fino a 29 per ciclo. Il banco più pieno resta sotto il tetto di
256 (157 al massimo), e la somma sotto 4.096 (2.096 al massimo). Il registro contato con un banco solo è uguale a
quello del compilatore in ogni corsa (secondo conto indipendente).

## 3. Calendario con i vincoli (passo 4, MISURATO)

`calendario_vincolato.py` (copia del calendario a lista con posto, porta d'arrivo, banchi dei valori fissi, un
indirizzo per banco e campo per ciclo, un arrivo per porta per ciclo, tetto di 256), con `migliora` e `affina` come
nella corsa vera; `verifica_banchi` ricontrolla tutto da capo dal calendario finale (vuota in ogni corsa) e
`prova_verifica_banchi.py` mostra che trova 4 errori messi apposta. File: `risultati/vincolo-*.json`.

| Corsa | Oggi (migliorato) | Senza vincoli | 4 copie | 2 copie | Due gruppi da 4 (piano B) | Banco più pieno (4 copie) | Somma |
|---|---|---|---|---|---|---|---|
| PicoRV32 k 16 | 658 | 155 | **160** | 173 (+50 copie mancanti) | 179 | 44 | 453 |
| Rocket piccolo k 64 | 1.656 | 668 | **666** | – | 693 | 70 | 1.015 |
| Rocket grande k 128 | 1.626 | 737 | **747** | – | 779 | 98 | 1.249 |
| Rocket a 6 core k 256 | 3.889 | 1.787 | in corsa | – | in corsa | | |
| Rocket a 64 core, FPGA 6 e 3 | | | in corsa | – | in corsa | | |

Con 2 copie il VCPL sale (173) ed è anche ottimista: 50 letture chiederebbero un'istruzione di copia in più, non messa
in calendario. Due gruppi da 4 costano dal 4% al 12% di VCPL in più rispetto alla forma a 4 copie: il piano B funziona, ma è peggio della forma
scelta. Il Rocket piccolo con il vincolo dà 666 contro 668: il calendario è un'euristica e il vincolo cambia le scelte.

## 4. Verilog e celle (passi 2 e 3)

**Prove (MISURATO, `risultati/prove-verilator.txt`):** `corsia.v` contro il modello della ISA in Python
(`prova_corsia.py`), 20 programmi a caso da 200 cicli per forma, ogni scrittura dei posti e ogni `SEND` confrontati: 0
differenze con 8 posti e 4, 2 e 32 copie, con Lf 4, con un gruppo da 4. I programmi usano letture a distanza esatta
Lf, Lf + 1 e oltre, arrivi alle 8 porte letti al primo ciclo utile, costanti nei campi dei registri nello stesso ciclo
di letture dello stesso banco, scritture dell'host. Quattro guasti messi apposta in copie di `corsia.v` (senza
inoltro, senza maschera dei campi, una copia sola, arrivo un ciclo dopo) sono tutti trovati.

**Prova da capo a fondo (MISURATO, `risultati/da-capo-*.txt`):** `prova_da_capo.py` prende il calendario vincolato
del piano B 2 del PicoRV32 (VCPL 160), assegna i registri per banco con la regola del compilatore e rigioca il
programma in Verilator: valori a caso per tutto quello che non nasce nella corsia, istruzioni con gli stessi campi
letti; si confrontano gli operandi letti da ogni porta (2.774), le scritture e i `SEND` (1.232): 0 differenze. Con il
riuso dei registri anticipato apposta: 1 ciclo prima nessuna differenza (la regola del compilatore lascia 1 ciclo di
margine, perché chi scrive scrive Lf cicli dopo l'emissione), 2 cicli prima 1.450 letture sbagliate, 3 cicli 1.501, 6
cicli 1.627. Quindi la prova vede il riuso sbagliato, e la regola del compilatore è giusta.

**Celle (MISURATO, Yosys 0.72, `synth_xilinx -family xcup`, `risultati/sintesi.txt`):**

| Forma | LUT (con 8 per RAM di LUT) | RAM64M8 | FF | DSP | BRAM |
|---|---|---|---|---|---|
| 8 posti, 4 copie, Lf 2 (scelta) | 29.104 | 768 | 1.496 | 8 | 0 |
| 8 posti, 2 copie, Lf 2 | 25.687 | 384 | 1.496 | 8 | 0 |
| 8 posti, 32 copie (replica piena), Lf 2 | 91.486 | 6.144 | 1.496 | 8 | 0 |
| 8 posti, 4 copie, Lf 4 | 28.666 | 768 | 1.568 | 8 | 0 |
| due gruppi da 4 (2 × la sintesi di un gruppo) | 21.042 | 768 | 1.496 | 8 | 0 |

La replica piena costa 3× i LUT della forma scelta: le 4 copie per campo sono il punto giusto. La prima sintesi aveva
40 DSP: gli indici delle parti di vettore calcolati con una moltiplicazione (`w*12`) diventavano moltiplicatori;
corretto con indici costanti, rifatte prove e sintesi.

Non sintetizzate, con il motivo (deciso da Claude, da rivedere): il riferimento LVT completo (i banchi per chi scrive
tolgono il bisogno della tabella LVT: ogni banco ha una sola porta di scrittura) e le copie in RAMB18 (i BRAM sono la
risorsa che lega i core normali: 64 RAMB18 = 32 BRAM36 = 8 core in meno; la LUTRAM non ne toglie nessuno).

## 5. Costo in core normali e frequenza

**Costo (STIMATO, `costo.py` e secondo conto in awk `costo.sh`, stessi numeri):** core per FPGA = minimo fra URAM,
BRAM e LUT come in N4. Oggi 420/504 core, legati dai BRAM (4 BRAM36 per core). La corsia toglie 8 URAM (memorie di
programma: URAM 528/634, sopra 420/504) e i suoi LUT. Incroci STIMATI con alberi di mux da 4 a 1 (un LUT6 ciascuno)
su 26 bit: arrivi 8 × 26 × ceil((n − 1)/3), partenze n × 26 × 3, con n = 177 core (il più grande misurato) =
12.272 + 13.806 LUT.

| Forma | LUT in tutto | Tetto dei LUT (core) | Core per FPGA | Costo |
|---|---|---|---|---|
| 4 copie, Lf 2 | 55.182 | 1.892/2.290 | 420/504 | **0** |
| 4 copie, Lf 2, incroci per 256 core | 79.417 | 1.847/2.246 | 420/504 | 0 |
| 32 copie | 117.564 | 1.777/2.176 | 420/504 | 0 |
| due gruppi da 4 | 47.120 | 1.906/2.305 | 420/504 | 0 |

Se un giorno i core normali fossero legati dai LUT (per esempio con un banco che non usa BRAM), la forma scelta
varrebbe circa 101 core normali da 545 LUT. DSP: la corsia ne usa 8 dei 9.024 della VU47P (RIPORTATO, pagina AMD
Virtex UltraScale+ HBM), che non legano finché un core normale ne usa al più 17.

**Frequenza (NON verificata):** Yosys non misura i tempi e Vivado qui non si può installare. Pronti in
`registri/vivado/` (copie adattate dei file di `vivado-licenza/`, la prova del 19/12): involucro che registra gli
ingressi, `prova.tcl` con periodo e parametri, 4 corse in ordine di importanza (8 posti Lf 2 a 4 ns, Lf 4 a 4 ns, un
gruppo da 4 a 4 ns, 8 posti Lf 2 a 3,2 ns), tetto di 100 min, macchina che si cancella da sola, `test_locale.sh`
passato con un Vivado finto. Costo (STIMATO, `costo_aws.py`): 1,42 € nel caso tipico, al più 1,82 €. Chiede il sì di
Mirco. Senza il sì, cosa decide la frequenza: il percorso dal registro dell'istruzione all'operando (OR degli 8
indirizzi, lettura della LUTRAM, scelta del banco fra 16 e inoltro) e l'ALU nel ciclo dopo; i livelli di logica li
dirà Vivado.

## 6. Cosa resta

- Corse lunghe in corso (`coda.sh`): calendario vincolato del Rocket a 6 core (4 copie e due gruppi), porte e
  calendario vincolato del Rocket a 64 core. Questo file si aggiorna quando finiscono.
- Corsa di Vivado su AWS, dopo il sì di Mirco.
- Tempi: il piano stimava 14 ore per i passi 1-4; il lavoro è stato molto più breve. Per la regola del progetto il
  codice si rivede da capo: lo fanno la revisione gstack completa e il revisore esterno, a cui si chiede di rileggere
  tutto da zero.

# Revisore esterno: contratto ISA v2 e misura di Rn = 256 (19/12/2026)

Domanda: il contratto ISA versione 2 è giusto e coerente, e la misura che sceglie 256 registri per la rete è fatta
bene? File letti: `contratti/ISA.md`, `contratti/isa.csv`, `n4-memoria/BANCO-DIVISO.md`,
`lab/rtl-fpga/n4-memoria/banco-diviso/` (tutto), `a2/rf_2w4r_diviso.v`, `a2/conti_a2.sh` (righe della formula),
`RISULTATI-A4-A2.md` (righe 60-136), `fase2/compilatore/calendario.py` (`pianifica`, `_alloca`),
`fase2/motore/modello_rif.py` e `isa.py` (solo per usarli), `git show 34f4103`. Non ho letto i file in `gstack/`.
Le mie prove sono in `/tmp/rev-isa2-est/` (fuori dal repo); nessun file del repo è cambiato tranne questo.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO)

## Cosa ho rifatto e cosa torna (MISURATO dal revisore)

1. **Valori vivi, terzo modo indipendente** (`terzo.py`): srotolo tre Vcycle, per ogni lettura trovo la scrittura
   visibile più recente e conto l'occupazione [emissione + 1, max(visibile, ultima lettura)] nel Vcycle di mezzo.
   Su **tutti** i core (80 di Gemmini e 2.048 del 64 core, non un campione) Pv, Nv e Hv sono identici a quelli di
   `risultati/*.tsv` (`diff` vuoto). Massimi: Gemmini Pv 1.187, Nv 84, Hv 428; 64 core Pv 350, Nv 133, Hv 1.041.
   Registri scritti sia dalla pipeline sia dalla rete: 80 / 80 core (massimo 81) e 2.047 / 2.048 (massimo 82), come in
   `BANCO-DIVISO.md`. VCPL del 64 core 2.927 e sha256 dei due FNX-IR (028ab908a756c89e, 8c776d27000c6f7c) controllati.
2. **Un'allocazione v2 vera esiste, e il programma dà gli stessi risultati** (`rialloca.py`): ridò i registri valore
   per valore (pipeline in 0-1.791, `SEND` in 1.792-2.047, valori dell'host in posti fissi), con la stessa
   calendarizzazione (stesso VCPL, stessi core), e faccio girare il modello di riferimento della fase 2 sul programma
   originale e su quello riallocato, con lo stato iniziale dei registri RTL a caso (uguale nei due).
   - Gemmini, Rn 256: registri usati al più 1.527 nella parte della pipeline (con i valori dell'host) e 84 nella rete;
     0 violazioni della regola v2; **12 Vcycle su 12 uguali** (registri, uscite, memorie), 1.280-2.853 nomi che cambiano
     per Vcycle, nessun errore delle regole strette del modello.
   - 64 core (8 FPGA, con lo scambio), Rn 256: al più 1.246 e 133; 0 violazioni; **2 Vcycle su 2 uguali** (2.369 nomi
     che cambiano). L'ho fermato io dopo il Vcycle 1: il processo era a 8 GB, sopra il limite di 6 GB che avevo.
   - Prova di controllo: la stessa riallocazione rotta apposta (registri riusati con 30 cicli di sovrapposizione) è
     fermata dal modello al Vcycle 0 ("scrive r166 del core (0, 1) con un altro effetto in volo").
   Quindi per questi due programmi Rn = 256 non è solo "stanno i massimi": un'allocazione concreta c'è, senza cambiare
   il calendario (il dubbio "STIMATO: che un allocatore per parti arrivi al massimo dei valori vivi" qui si chiude in
   positivo, con un allocatore semplice).
3. **Sintesi**: rifatta su una copia `rf_diviso_rete256_lutram.v` con Yosys 0.72: 4 RAMB36E2, 48 RAM64M8, 88 LUT3,
   68 LUT6, 72 FDRE, come `risultati/rete-sintesi.txt`. Conti 420 / 504 rifatti a mano: 1.680 / 4 e 2.016 / 4; il
   tetto LUT (1.303.640 / (545 + 540) = 1.201) e LUTRAM non legano.
4. **Contratto**: le istruzioni con `rd` in `isa.csv` sono tutte tranne `NOP`, `LST`, `XSEND` (e `SEND`, che scrive
   in un altro core): la regola v2 di §2 punto 5 le elenca giuste. `&ra[10:8]` del Verilog sceglie proprio 1.792-2.047.
   La prova Verilator (799.992 letture, prova rotta con 31.292 cicli di errore) è fatta bene: modello e banco sono
   tutti e due "lettura del valore vecchio" nello stesso ciclo, e il contratto vieta comunque quella lettura.

## Rilievi

**MEDIO 1. In `ISA.md` Rn = 256 non è segnato "deciso da Claude, da rivedere", e sta sotto "decisione di Mirco".**
Prova: `ISA.md` riga 3 "Cambio dalla versione 1 alla 2 (19/12/2026, decisione di Mirco: banco dei registri diviso): ...
Rn = 256"; `grep -n "deciso da Claude\|Deciso da Claude\|da rivedere" ISA.md` trova solo la riga 15 (sul versionamento)
e la 151 (cicli per salto). Gli altri file lo segnano: `BANCO-DIVISO.md` riga 81 "Rn = 256 (deciso da Claude, da
rivedere)", `RISULTATI-A4-A2.md` riga 136 "Rn = 256 è deciso da Claude, da rivedere". Mirco aveva scelto la variante
(b) con le due metà (`RISULTATI-A4-A2.md` righe 125-126 e 133). Chi legge solo il contratto crede che 256 l'abbia
deciso Mirco (regola di `CLAUDE.md`, sezione gstack, ultimo punto). Correzione: scriverlo in riga 3 e in §1.

**BASSO 1. "Con 2 scritture ne servirebbero 8" senza "con un clock solo".** `ISA.md` riga 6 ("4 BRAM per core invece di
8") e §4 riga 147 ("con 2 scritture nello stesso banco ne servirebbero 8"). La fonte citata dice "Con il contratto di
oggi (2 scritture) e un clock solo, tutte le forme sintetizzate usano 8 BRAM" (`RISULTATI-A4-A2.md` riga 102) e ha la
variante 4 con 2 scritture e 2 BRAM a frequenza doppia (riga 77, STIMATO, non sintetizzata). Correzione: aggiungere "con un clock solo".

**BASSO 2. Hv non conta il registro della costante 0.** Il compilatore non mette in `init` le costanti che valgono 0
(i registri partono da 0, ISA §2 punto 1): in Gemmini 0 voci di `init` con valore 0. Quel registro è letto e mai
scritto da nessuno, e `registri_divisi.py` non lo conta né in Pv / Nv né in Hv (Hv conta solo `init`, ingressi e
scambi). Prova (`letti_orfani.py`): 1 registro così in 79 core su 80 di Gemmini e in 2.035 su 2.048 del 64 core (per
esempio core (0, 13) di Gemmini, registro 97, letto da `SEQ`, `MUX` e `OR`, non in `init`, non in ingressi né nomi).
Effetto sui risultati: nessuno (massimo di Pv + Nv + Hv 1.226 e 1.252 contro 2.048; la mia allocazione al punto 2 lo
mette e sta). Correzione: contarlo in Hv o scrivere perché non serve.

## Punti aperti (non provati come errori)

- **Il compilatore di oggi alloca molto più del necessario.** Core 28 di Gemmini: 1.995 registri distinti scritti dalla
  pipeline (colonna P di `gemmini16-k80.tsv`) contro 1.187 valori vivi. Se il lavoro sul compilatore fosse solo
  "scegliere la parte" (come dice "Cosa resta da fare"), un allocatore che si comporta come quello di oggi potrebbe
  superare i 1.792 registri della pipeline. Non ho capito da dove vengono gli intervalli più lunghi del compilatore
  (forse i tempi del calendario diversi da quelli finali): da guardare quando si cambia il compilatore.
- `BANCO-DIVISO.md` dice "NON verificato: come cambiano il VCPL ...": la mia prova al punto 2 mostra che, per questi
  due programmi, il VCPL può restare uguale (si cambia solo l'allocazione). Si può citare, con il limite dei Vcycle provati.
- `RAM64M8` ha 7 porte di lettura: le 4 letture della parte della rete potrebbero forse stare in meno LUT delle 4 copie
  fatte da Yosys (540 LUT). Non provato; non cambia i 420 / 504.
- La riga "La versione 1 resta aperta ... si corregge sul posto" in cima a `ISA.md` ora convive con la versione 2:
  è una questione di regole del padrone, non un errore di contenuto.

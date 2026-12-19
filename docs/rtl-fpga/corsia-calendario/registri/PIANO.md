# Banco dei registri della corsia a gruppo: piano della prova (19/12/2026, versione 7)

Richiesta: Mirco, 19/12 13:47 UTC ("Si" alla proposta del §6 punto 1 di `../RISULTATO.md`: sintesi gratuita del
banco a gruppo; se non regge, piano B con due gruppi da 4). Programmi in `lab/rtl-fpga/corsia-calendario/registri/`,
risultati in `RISULTATI.md` (questa cartella). Regole: 0 €, solo questa cartella, motore e compilatore usati da fuori.
Il sì di Mirco ai 4.096 registri della corsia è del 19/12 alle 16:14 UTC. La storia delle revisioni è in fondo.

## Cosa ha verificato / cosa NON ha verificato (questo piano)

- **RIPORTATO** dal repo: 8 core veloci "a gruppo" (`../RISULTATO.md`, nf 8), 365-1.931 registri usati dalla corsia
  (`registri_corsia` nei `.json`); parola da 17 bit (16 + riporto C) nei banchi di N4 (`n4-memoria/a2/*.v`) e in
  `contratti/ISA.md`; BRAM -2 della VU47P a 637 MHz in READ_FIRST (Vivado, `vivado-licenza/RISULTATI.md` §3); motore
  a 250 MHz nel piano (`luce-giro4/RISULTATO.md` r. 68); istruzioni con fino a 4 registri letti (`a b c d`,
  `contratti/isa.csv`, `LUT`; `ADDC`, `SUBB`, `MUX`, `LST` con 3).
- **MISURATO dai revisori dei giri 1-6** (sonde in `/tmp`, da rifare qui con un programma salvato, passo 1): con i
  banchi per chi scrive, 1.134 arrivi vivi insieme sul Rocket a 6 core e 2.085 registri sulla FPGA 6 del Rocket a 64
  core (oltre 2.048: da qui i 4.096); sui calendari veri del piano B 1 e B 2 somma al più 2.085 su 4.096 e banco più
  pieno al più 159 su 256 (Rocket a 6 core, corsa lunga, B 2: 2.080 in tutto); inoltre: letture per ciclo
  fino a 25-29 (non "circa 16"); scritture fino a 8 dalle istruzioni + 8 dagli arrivi; sul Rocket piccolo il 54% degli
  archi corsia → corsia è letto esattamente Lf cicli dopo (serve l'inoltro); valori fissi (stato, costanti) 42% dei
  registri e fino a 19 letture su 26 in un ciclo; banchi per scrittore +6-11% di registri.
- **NON verificato (si misura qui):** tutto il resto, in particolare la frequenza.

## Cosa esiste già (cercato prima di proporre)

- `n4-memoria/a2/`: banchi da 2 scritture e 4 letture (copie, LVT, XOR, banco diviso) sintetizzati con Yosys 0.72
  (`sintesi_a2.sh`). Metodo riusato (copiato qui). Yosys reinstallato in `/home/claude/strumenti/venv-yosys` con
  `pip install --only-binary :all: yowasp-yosys==0.72.0.0.post1310` (stessa versione di N4; `yowasp-yosys -V` → 0.72).
- `vivado-licenza/`: prova Vivado su AWS m7i lanciata da Mirco in CloudShell (0,85 € STIMATO), Vivado 2025.2 con
  licenza per la VU47P; involucri che registrano ingressi e uscite; `prova.tcl` fuori contesto. Si riusa copiato.
- `contratti/ISA.md` v2 §2 punto 5: i registri sono già divisi per chi scrive (rd ≥ R − Rn solo per gli arrivi di
  `SEND`); l'host scrive fra due Vcycle (valori iniziali, ingressi, scambi). È la base della regola nuova (sotto).
- Nessun RTL del motore o del core veloce nel repo (`grep -rl "^module"`: solo N4, prove di N5, involucri): la fase 3
  non è partita, quindi il percorso dei dati della corsia si scrive qui, come prova, non come core vero.
- Nessun banco da 8 scritture e molte letture nel repo. Vivado gratis qui: no (rete rifiuta i siti AMD, serve un
  account, il livello gratuito non ha le Virtex UltraScale+: `n4-memoria/RISULTATI-A4-A2.md` §A2): la frequenza
  MISURATA chiede la macchina AWS, quindi il sì di Mirco con il costo, quando i file sono pronti.

## Idea da provare

Ogni valore scritto **durante** il Vcycle ha un solo nodo che lo scrive: un'istruzione della corsia, uno `scrivi`, o
un arrivo di `invio` / `copia`. Il compilatore mette ogni valore nel banco di chi lo scrive, e i banchi sono
**intervalli fissi di indirizzi** (come Rn nella ISA v2), così il banco si ricava dall'indirizzo (4 bit alti) e non serve
un campo in più per il banco:
- **8 banchi dei posti** (banco i = posto i della corsia, 1 scrittura per ciclo);
- **8 banchi degli arrivi** (banco j = porta d'arrivo j, 1 arrivo per porta per ciclo): il calendario sceglie la
  porta di ogni invio verso la corsia (oggi accetta nf = 8 arrivi per ciclo senza porta, `Regole.arrivi`). Le porte
  d'arrivo ricevono da tutti i core normali che mandano alla corsia (169 sul Rocket a 6 core, sonda del giro 3);
  l'incrocio fra i core normali e le 8 porte, e l'unione con la porta del toro in ogni core normale (stesso
  contatore di arrivi nel calendario), restano NON verificati in questa prova: si contano e si stima il costo;
- **valori scritti dall'host:** costanti al caricamento (ISA §2.1), ingressi e scambi fra FPGA (`xinvio`, F > 1) fra
  due Vcycle (§2.4): le porte di scrittura sono libere, quindi stanno in qualsiasi banco, scelto **prima** del
  calendario;
- **stato e copie:** sono letti prima che chi li scrive sia in calendario (`calendario.py` r. 143-152: lo `scrivi`
  dopo le letture, la `copia` dopo l'ultima lettura). Il loro banco si fissa **prima** del calendario (posto dello
  `scrivi`, porta d'arrivo della `copia`), e il calendario poi rispetta quella scelta.

**Banchi (deciso da Mirco il 19/12):** la corsia ha **4.096 registri**, 16 banchi da 256 indirizzi: **gli 8 banchi
degli arrivi negli indirizzi 0-2.047** (porta d'arrivo = bit 10-8 dell'indirizzo), perché il `SEND` dei core normali
ha `rd` da 11 bit (`isa.csv`; `ISA.codifica(..., rd=2048)` dà errore, prova del giro 6); gli 8 banchi dei posti negli
indirizzi 2.048-4.095; i valori dell'host riempiono i posti liberi. I campi dei registri delle istruzioni dei core veloci sono
da 12 bit (le loro memorie di programma sono a parte, quindi la codifica dei core normali non cambia; la codifica dei
core veloci si scrive nel passo 2, con i campi che con 12 bit non stanno più in 64 bit, per esempio `LUT` con 5
registri e `f`). Perché: con 2.048 registri e i banchi per chi scrive il revisore del giro 5 ha misurato 1.134 arrivi
vivi insieme sul Rocket a 6 core (più di 8 × 128) e 2.085 registri sulla FPGA 6 del Rocket a 64 core (più di 2.048).
Ogni banco ha un tetto di 256 registri, misurato al passo 1. Con 256 × 17 bit una copia sta in LUTRAM (12 RAM64M8 + 17
LUT6 + 4 LUT3 = 117 LUT con Yosys 0.72, prove dei giri 5 e 6: 64 copie 7.488 LUT) o in un RAMB18: si sintetizzano
tutte e due (per il RAMB18 con `(* ram_style = "block" *)`: senza, Yosys la mette in LUTRAM, prova del giro 4). La
LUTRAM si legge senza clock e va bene con il contratto di tempo del passo 2. Il RAMB18 ha la lettura registrata:
l'indirizzo del ciclo X + 1 si registra sullo stesso fronte in cui si scrive il valore del ciclo X, e la lettura dà il
valore vecchio (prova del revisore esterno, giro 6, Verilator: scritto al ciclo 2, letto 0 al ciclo 3 e il valore
giusto al 4). Con il RAMB18 servono quindi anche l'inoltro a distanza Lf + 1 e quello degli arrivi al primo ciclo
utile (8 porte d'arrivo × 32 porte di lettura), contati nelle celle e nella frequenza.

**Tetto dei banchi nel calendario:** il calendario sceglie il posto (e la porta d'arrivo) fra quelli il cui banco ha un
registro libero per tutta la vita del valore, tenendo una riserva di registri per banco per i valori già pronti; se un
nodo non trova posto, il calendario si ferma con un errore (niente VCPL) e si riprova con una riserva più grande. Si
scrive quante volte succede e con che riserva.

**Letture:** una porta di lettura è (posto s, campo k), con k = a, b, c, d (32 porte). Ogni banco ha **4 copie, una
per campo**: il campo k di tutti gli 8 posti legge la copia k. Vincolo: fra gli 8 posti, per ogni campo k, al più
**un indirizzo diverso per banco per ciclo** (più posti con lo stesso indirizzo vanno bene). Un'istruzione da sola in
un ciclo rispetta sempre il vincolo (i suoi 4 campi leggono 4 copie diverse), quindi il calendario non si blocca mai:
al più ritarda. Il calendario si ferma con un errore se un nodo non si emette (guardia contro il giro senza fine di
`calendario_corsia.py` r. 309-310). Con 2 copie (campi a, c sulla copia 0, b, d sulla 1) un'istruzione che legge due
indirizzi diversi dello stesso banco in a e c non si emetterebbe mai: per questo la base è 4 copie, e le 2 copie si
misurano solo come variante, con un'istruzione di copia in un altro banco come via d'uscita (contata in nodi).

**Indirizzo di ogni copia:** l'OR degli indirizzi del campo k degli 8 posti che puntano a quel banco, **solo dei campi
che per quel codice operativo sono registri** (maschera ricavata da `isa.csv`: le costanti `#k`, `#lo`, `#w`, `#core`,
`#slot`, `#base`, `#v`, `#n` stanno nei campi dei registri, ISA §7, e senza maschera entrerebbero nell'OR: controesempio
del revisore esterno, giro 3, `SHL rd, 200, #5` e `ADD rd, 2, 300` → 5 OR 2 = 7). La maschera è un decodificatore nel
ciclo di emissione e si sintetizza con il resto. Ogni porta prende l'uscita della copia k del banco del suo indirizzo.

**Regole della ISA che la corsia cambia:** 4.096 registri e campi da 12 bit nei core veloci (§1 e §7: 2.048 e 11
bit); L diversa per i core veloci (§1: L uguale per tutti);
fino a 8 arrivi per ciclo, uno per porta (§4: uno per core); banchi per chi scrive al posto delle due parti pipeline /
rete (§2.5); vincolo delle letture per campo. Il modello di riferimento della prova Verilator segue queste regole.

## Passi (stima da senior, lavoro per lavoro)

1. **Porte misurate dai calendari veri** (`porte.py`, usa `calendario_corsia.py` da fuori; 2,5 h). Corse:
   PicoRV32 k 16, Rocket piccolo k 64, Rocket grande k 128, Rocket a 6 core k 256 (`br6_k256_Lf2_s2` e la corsa lunga
   `br6_k256_Lf2_s2_lungo` con le opzioni LUNGO di `rifai.sh`, quella del 2,01×), gruppo:isa, nf 8, **calendario
   finale del piano B 2**; Rocket a 64 core, FPGA 6 e 3 (le più piene: 1.931 e 1.920 registri), con il piano B 1 come
   nei `.json` (il B 2 lì non c'è) (quello delle forchette 2,01-2,84×; i calendari non sono nei `.json`, quindi si rifanno con
   le stesse opzioni di `rifai.sh` e il programma si ferma se il VCPL rifatto ≠ VCPL del `.json`; `affina` e
   `migliora` non usano numeri a caso). Il 2,84× è con 16
   core veloci: un banco per 8 non lo copre, e si scrive. Regola per ogni tipo di nodo — letture, per **campo fisico**
   dell'istruzione presa dalla codifica di `compila.py` (tabella nodo → campi, usata da calendario, `porte.py` e
   `verifica`): `op` (campi `legge` nell'ordine a, b, c, d), `scrivi` (`OR rd, n, n`: legge n nei campi a **e** b,
   `compila.py` r. 73, mentre il nodo ha un solo `legge`), `invio`, `copia`, `xinvio`; scritture: `op`, `scrivi`, arrivi di `invio` e `copia`; host:
   costanti, ingressi, scambi. Arrivi per ciclo e core normali da cui arrivano; partenze (`invio`, `copia`, `xinvio`) per ciclo e core
   normali a cui vanno. Misure: per ciclo, letture (totali e indirizzi diversi per banco e campo), scritture per tipo; istruzioni che
   leggono due o più valori dallo stesso banco; archi corsia →
   corsia per distanza (quanti chiedono l'inoltro); registri per banco con il riuso del compilatore dentro il banco,
   somma contro 4.096 e massimo per banco contro 256; indirizzi diversi per banco e per campo per ciclo, con un'assegnazione dei posti e
   delle porte d'arrivo scelta per abbassarli. Secondo conto indipendente dai nodi del grafo (stesse somme).
2. **Percorso dei dati della corsia in Verilog** (`corsia_*.v`, 4 h), parametri: posti S (8 o 4), Lf (2 o 4), banchi
   e copie r, porte di lettura 4 × S, porte d'arrivo A (8). Varianti: (a) replica piena (una copia per porta di lettura, nessun vincolo:
   riferimento); (b) LVT completo (riferimento); (c) banchi per scrittore con 4 copie per campo, maschera dei campi e OR degli indirizzi
   (sopra; copie in LUTRAM e in RAMB18), e la variante a 2 copie; (c2), solo se al passo 1 un banco supera 256:
   banchi di dimensione scelta dal compilatore, con copie profonde 512 (24 RAM64M8 per copia, o un RAMB18), 16 registri
   di confine caricati all'inizio, e per ogni porta il confronto con i confini e l'indirizzo dentro il banco
   (indirizzo − base, una sottrazione da 12 bit nel ciclo di emissione, sintetizzata e cronometrata); (d) piano B: due
   gruppi da 4, ognuno con i suoi 2.048 registri in 8 banchi da 256 (4 dei posti, 4 degli arrivi), 4 copie per campo, 4 porte d'arrivo, SEND fra i gruppi. Ogni variante con **inoltro** (le scritture a distanza Lf, misurate al passo 1, prese
   dai risultati prima che siano nel banco) e con un'ALU per posto che fa le operazioni della corsia di `isa.csv`
   (tranne `LLD`/`LST`, che restano nei core normali; `MUL`/`MULH` nei DSP). Contratto di tempo: per Lf 2,
   lettura del banco nel ciclo di emissione, ALU nel ciclo dopo, scrittura nel banco al ciclo t + 2 e inoltro per chi
   legge al ciclo t + 2; per Lf 4 uno stadio in più prima e dopo l'ALU; un arrivo scritto al ciclo t + L + h si legge
   dal ciclo t + L + h + 1 (ISA §4, `durata` del calendario), senza inoltro. Prova con Verilator contro un modello
   semplice della ISA: programmi a caso che rispettano i vincoli, con istruzioni a costante (`SHL`, `SLICE`, `SEND`,
   `SET`...) nello stesso ciclo di letture dello stesso banco, letture a distanza esatta Lf, Lf + 1 e più lontane,
   scrittura all'ultimo ciclo del Vcycle (t + Lf = VCPL), scritture dell'host su tutte e 4 le copie, arrivi alle 8
   porte nello stesso ciclo e letti al primo ciclo utile, un `SEND` da un core normale verso un indirizzo
   d'arrivo, `scrivi` che legge in a e b. Verilator si chiama dopo
   `. /home/claude/strumenti/ambiente.sh` (5.054).
3. **Celle con Yosys** (`sintesi.sh`, 0,5 h): BRAM, LUT, LUTRAM, FF, DSP per variante; quanti core normali costa ogni
   variante per FPGA con il conto di N4 (`conti_a2.sh`: minimo fra BRAM, URAM, LUT e LUTRAM, non solo BRAM). Si
   contano anche le parti che non sono percorso dei dati: 8 memorie di programma (P = 4.096 istruzioni per posto, ISA §1;
   con i campi da 12 bit `LUT` chiede 4 + 5 + 5 × 12 = 69 bit, quindi ≤ 72 bit e 1 URAM288 da 4K × 72 per posto: circa
   8 URAM, STIMATO; se il passo 2 sceglie più di 72 bit, il doppio), 8 decodificatori, 8 copie della tabella delle funzioni di `LUT`. I
   collegamenti diretti corsia ↔ core normali (fino a k core → 8 porte d'arrivo e 8 partenze → fino a k core, con k
   fino a 256, a `salto` cicli; più gli `xinvio` della corsia verso lo scambio fra FPGA) restano NON verificati in
   questa prova: si scrive quanti core sono davvero (passo 1) e si stima il costo dei due incroci da 17 bit in LUT
   (STIMATO) sul numero misurato.
4. **Vincolo nel calendario e prova da capo a fondo** (7 h + corse): file nuovo che estende il calendario a lista con posto e porta d'arrivo scelti
   all'emissione, banco di stato, copie, costanti e ingressi fissato prima, "al più un indirizzo diverso per banco
   per campo per ciclo" (campi fisici, sopra), al più un arrivo per porta per ciclo e tetto di 256 registri per banco (regola sopra); VCPL rimisurato
   con 4 copie (e con 2 come variante, e con i banchi a dimensione scelta se un banco supera 256), con `migliora` e `affina` come nel §3 di
   `../RISULTATO.md` (i banchi dei valori fissi si rifanno a ogni passo di `affina`). `verifica` estesa in un file
   nuovo, indipendente dal calendario: ogni valore nel banco di chi lo scrive, un indirizzo per banco per campo per
   ciclo, un arrivo per porta per ciclo, al più 256 registri per banco. Piano B: due gruppi da 4 (forma nuova del calendario accanto a `gruppo` e `separati`: 4 posti e 4 porte d'arrivo
   per gruppo, banchi come in (d), SEND fra i gruppi con il salto fra core veloci), VCPL sulle stesse corse.
   **Prova da capo a fondo** (2 h, dopo il calendario vincolato): il calendario vincolato del piano B 2 della corsia
   di PicoRV32 k 16 (827 istruzioni nella corsia senza vincolo, `m1_k16_Lf2_s2.json`), con registri per banco, maschera
   e OR, rigiocato in Verilator sul Verilog del passo 2 con un valore a caso per ogni scrittura: ogni lettura deve dare
   il valore del registro logico giusto (riferimento scritto dal calendario, non dall'hardware).
5. **Frequenza** (1 h di file + la corsa di Mirco): involucri e `prova.tcl` copiati, periodo 4 ns (250 MHz) e un
   secondo periodo più stretto per il margine. Chiede il sì di Mirco (circa 1 €, STIMATO sul costo della prova del
   19/12). Senza il sì: la frequenza resta NON verificata e si scrive cosa la decide (celle e livelli di logica di Yosys).
6. **Documento e revisione** (4 h): `RISULTATI.md`, gstack `review` completa + revisore esterno fino a PULITO.

Totale STIMATO 19 ore di lavoro (somma dei passi: 2,5 + 4 + 0,5 + 7 + 1 + 4), più le corse e le attese (la versione 1 diceva 9-11: non contava
inoltro, ALU, vincolo certo e porte d'arrivo).

## Piani B

- Banco per scrittore troppo caro o vincolo che alza troppo il VCPL: due gruppi da 4 (passo 4), poi core separati (già
  misurati: 1,65-1,87× contro il migliore di oggi).
- Un banco oltre 256: variante (c2) (passo 2), con gli arrivi sempre sotto 2.048. Somma oltre 4.096: banchi da 512
  (8.192 registri, campi da 13 bit, e anche il `SEND` dei core normali con `rd` più largo; si propone a Mirco con i
  numeri), oppure core separati.
- Lf 2 che non chiude a 250 MHz: Lf 4 (già misurato nel calendario: tabella del §3 di `../RISULTATO.md`).
- Vivado non usabile: Yosys dà le celle; la frequenza si dice NON verificata con il motivo.

## Revisione del piano

**Giro 1.** plan-eng-review: NON PULITO, 0 critici, 4 ALTI (porte misurate sul piano B 1 invece che sul B 2; valori
fissi senza regola; nessun tetto sui 2.048 indirizzi; frequenza del banco senza inoltro né contratto di tempo), 2 MEDI
(vincolo da tenere sempre; costo in core solo dai BRAM), 3 BASSI (letture o indirizzi diversi; citazione r. 68;
controllo del VCPL rifatto). Revisore esterno: NON PULITO, 1 ALTO (inoltro non misurato: 54% degli archi a distanza
Lf), 2 MEDI (letture fino a 25 e istruzioni a 4 operandi: 32 porte; valori senza scrittore nel Vcycle: costanti,
ingressi, porta dell'host). Correzioni: tutte, in questa versione.

**Giro 2.** plan-eng-review: NON PULITO, 1 ALTO (stato e copie letti prima che lo scrittore sia in calendario: il
banco va fissato prima; misurato 110 su 110 letture di stato e 254 su 254 di copie prima dello scrittore, Rocket
piccolo k 64), 2 MEDI (arrivi e partenze non nel Verilog né nel costo: fino a 8 per ciclo, 64 core che mandano alla
corsia; memoria di programma non contata), 4 BASSI (Yosys non installato; somma delle ore 15, non 17-20; scritture
dell'host senza gli scambi e con le costanti al caricamento; regole della ISA cambiate non elencate). Revisore
esterno: NON PULITO, 1 ALTO (arrivi senza uno scrittore per banco: fino a 7 arrivi da 7 core diversi in un ciclo su
PicoRV32), 2 MEDI (logica che sceglie la copia nel ciclo che decide la frequenza; costo senza memoria di programma),
1 BASSO (`FSHR` legge 2 registri). Correzioni: tutte, in questa versione (8 banchi degli arrivi con porta scelta dal
calendario; gruppi fissi di porte al posto della scelta della copia; banco dei valori letti prima fissato prima del
calendario; Yosys reinstallato; regole della ISA elencate).

**Giro 3.** plan-eng-review: NON PULITO, 2 ALTI (con i gruppi di porte legati al posto, un'istruzione con due operandi
dello stesso banco non si emette mai: 305, 640 e 1.079 istruzioni così su PicoRV32, Rocket piccolo e Rocket a 6 core;
l'OR degli indirizzi prende anche le costanti nei campi dei registri), 5 MEDI (numerazione delle porte non scritta;
incrocio degli arrivi sottostimato, 169 core e non 64; Rocket a 64 core, dove i 2.048 si superano, non misurato;
dimensione dei banchi non scritta; nessun controllo indipendente dei vincoli nuovi), 2 BASSI (VCPL con `migliora` e
`affina`; prove al confine del Vcycle, scritture dell'host, arrivi). Revisore esterno: NON PULITO, 1 ALTO (lo stesso OR
con le costanti, con un programma che lo mostra), 1 MEDIO (le stesse porte e il blocco con r = 1). Correzioni: tutte,
in questa versione (porta = posto e campo, 4 copie una per campo, maschera dei campi da `isa.csv`, 16 banchi da 128,
guardia contro il nodo mai emesso, Rocket a 64 core nel passo 1, `verifica` estesa, prove nuove).

**Giro 4.** plan-eng-review: **PULITO**, 0 critici, 0 alti, 3 MEDI (lo `scrivi` legge in a e b ma il nodo ha un solo
`legge`: controesempio 5 OR 2 = 7; manca una prova da capo a fondo su un calendario vero; partenze dalla corsia non
contate e "64 → 8" rimasto), 4 BASSI ("per gruppo di porte" rimasto; senza `ram_style` Yosys mette la copia in LUTRAM;
tempo degli arrivi non nel contratto; due gruppi da 4 non definiti). Revisore esterno: **PULITO**, 0 critici, 0 alti,
2 MEDI (incrocio contato su 64 invece che sul numero misurato, partenze mancanti; banchi a dimensione scelta senza
passo né ore). Correzioni: tutte, in questa versione (tabella nodo → campi fisici; prova da capo a fondo su PicoRV32;
incroci nei due sensi sul numero misurato; variante (c2); forma "due gruppi da 4" definita; ore 19).

**Giro 5.** Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO (variante c2 senza profondità dei banchi né
calcolo dell'indirizzo dentro il banco: con Yosys 0.72 una copia 128 × 17 è 6 RAM64M8 + 17 LUT3, una 256 × 17 è 12
RAM64M8 + 17 LUT6), 1 BASSO (la prova da capo a fondo del passo 2 ha bisogno del calendario vincolato del passo 4).
plan-eng-review: **NON PULITO**, 0 critici, **1 ALTO**: con i banchi per chi scrive i 2.048 registri non bastano già
oggi. Rocket a 6 core k 256: gli arrivi da tenere vivi insieme sono 630 invii + 504 copie di stato = 1.134, più degli
8 × 128 = 1.024 dei banchi degli arrivi; Rocket a 64 core, FPGA 6: posti 573 + arrivi 1.136 + host 376 = 2.085,
più di 2.048 (oggi il compilatore ne usa 1.931 perché posti e arrivi si dividono gli stessi registri in momenti
diversi). La variante c2 sposta i confini ma non aggiunge registri, e la regola "emetti solo se il banco ha un posto"
può fermare il calendario anche quando una soluzione esiste (esempio giocattolo: 16 nodi su 47). 2 MEDI (profondità
di c2: a 2.048 righe 34.816 LUT, circa 64 core; prova da capo a fondo prima del passo 4), 2 BASSI (il calendario del
piano B 2 di PicoRV32 k 16 ha 827 istruzioni nella corsia, non 718; Verilator si trova solo dopo
`. /home/claude/strumenti/ambiente.sh`).

**Fermo dopo 5 giri (regola di CLAUDE.md).** Proposta di correzione, approvata da Mirco il 19/12 alle 16:14 UTC: la corsia ha **4.096 registri**
(16 banchi da 256), con campi dei registri da 12 bit solo nelle istruzioni dei core veloci (hanno le loro memorie di
programma, quindi la codifica dei core normali non cambia); il tetto di 256 per banco lascia margine sui numeri
misurati (1.134 / 8 = 142 in media nei banchi degli arrivi); il calendario tiene una riserva di registri per banco e,
se si ferma, lo dice con un errore. Costo STIMATO: le copie in LUTRAM raddoppiano (64 copie da 256 × 17: 768 RAM64M8,
circa 6.100 LUT contro 3.000). Poi la prova da capo a fondo va dopo il passo 4, con il calendario del piano B 2
(827 istruzioni), e Verilator si chiama dopo `ambiente.sh`.

**Versione 6** (dopo il sì di Mirco del 19/12 16:14 UTC alla proposta del giro 5): 4.096 registri e campi da 12 bit nei
core veloci; tetto di 256 per banco con la regola del calendario e l'errore se si ferma; (c2) con profondità 512 e
sottrazione per porta; prova da capo a fondo spostata nel passo 4, sul calendario vincolato (827 istruzioni); Verilator
con `ambiente.sh`.

**Giro 6.** plan-eng-review: **PULITO**, 0 critici, 0 alti, 1 MEDIO (banchi degli arrivi da mettere negli indirizzi
0-2.047: il `SEND` dei core normali ha `rd` da 11 bit), 3 BASSI (`LUT` con campi da 12 bit chiede 69 bit, sta in un
URAM da 72; le copie in LUTRAM sono 117 LUT l'una, 7.488 in tutto, non 6.100; il Rocket a 6 core ha due corse, va
nominata la lunga). Misura del revisore sui calendari veri (piano B 1 e B 2, VCPL e registri uguali ai `.json`):
somma al più 2.085 su 4.096 (51%), banco più pieno al più 159 su 256 (62%), Rocket a 6 core lungo B 2 2.080 (più di
2.048). Revisore esterno: **PULITO**, 0 critici, 0 alti, 1 MEDIO (con le copie in RAMB18 la lettura registrata dà il
valore vecchio a distanza Lf + 1 e agli arrivi: provato con Verilator), 1 BASSO (lo stesso `rd` da 11 bit del
`SEND`). Correzioni: tutte, in questa versione 7.

**Rilettura della versione 7** (revisore esterno nuovo): **PULITO**, 0 critici, 0 alti, 0 medi, 2 BASSI (intestazione
ancora alla versione 6; sezione in cima senza le misure dei giri 5 e 6). Correzioni: tutte e due.

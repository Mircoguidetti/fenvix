# Quanti riporti spezzano i calendari pubblicati della corsia (23/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
Piano: `PIANO.md`. Programmi e uscite: `lab/rtl-fpga/riporti-corsia/`. Costo 0 €, circa 2 ore. Nessun file di `corsia-calendario/`, del compilatore o del motore è cambiato, e nessun numero pubblicato è stato corretto o rimisurato.

Un `ADDC`, un `SUBB` o un `GETC` legge il riporto lasciato da un'altra istruzione: è un **legame**. Se le due stanno in core diversi il valore passa con un `SEND`, che azzera il riporto: il legame è **spezzato** e il conto può uscire
sbagliato. Il compilatore tiene insieme le catene; la corsia spostava le istruzioni una a una.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** i legami e le catene spezzati in tutti i calendari pubblicati con la corsia di PicoRV32 (k 16 e k 4) e di Rocket piccolo (k 64), anche con i banchi: 14 corse rifatte con lo stesso programma, tutte uguali al pubblicato (§5). Se le tre verifiche esistenti li vedono. Se un ciclo del chip viene davvero sbagliato, con stati a caso.
- **MISURATO, solo sul primo calendario ("A lista", invio `isa`):** 16 PicoRV32, Rocket grande e Rocket a 6 core (§1, seconda tabella). Vale anche per il piano B 1, che cambia i tempi e non la divisione delle istruzioni.
- **NON verificato:** di questi tre chip, il piano B 2 dove è diverso dal B 1 (aggiunge istruzioni alla corsia, il conto può cambiare) e il B 3, tranne la forma scelta (contata dopo); il Rocket a 64 core, non contato. Quanto cambierebbe il VCPL con le catene intere, tranne la forma scelta sui tre Rocket (rifatta dopo, `RIMISURA.md`: 694, 783, 1.851). Se gli stati a caso che danno un risultato sbagliato
  si presentano in un programma vero: per dirlo serve eseguire il programma compilato con la corsia, che non c'è.

## In breve

1. **Non è zero.** Sul Rocket piccolo **tutti** i calendari pubblicati con la corsia hanno riporti spezzati: **6 legami su 108** (5 catene su 51) con 8 posti, 13 con 16 posti, fino a 8 e 15 con i core separati (MISURATO).
2. **PicoRV32: k 16 ha 0** in ogni calendario (le sue catene non entrano nella corsia): 155 e 160 restano validi. **k 4 ne ha 1 su 16** a gruppo e 2 a core separati.
3. **Anche il Rocket grande e il Rocket a 6 core con Lf 2 sono colpiti,** nei calendari a lista, B 1 e in ogni B 2 uguale al B 1, tra cui 1.831 e 1.902 del 6 core (§2): 13 su 299 (k 128), 2-3 su 299 (k 64), 4 su 2.118 (6 core, Lf 2), nella forma a gruppo. **0** per 16 PicoRV32 e per il 6 core con Lf 4.
4. **Sbaglia davvero i conti:** sul Rocket piccolo, in 26 cicli del chip su 200 con stato a caso il risultato è diverso da quello giusto (MISURATO).
5. **Nessuna delle tre verifiche lo vede,** nemmeno la prova in Verilator (§3).
6. **La correzione di lr10 (`con_catene`: la catena entra intera nella corsia) basta per la forma scelta, un gruppo solo** (0 spezzati su lr10, MISURATO). **Non basta per i core separati né per i due gruppi da 4** (il piano C):
   lì il programma divide ancora la catena fra i gruppi della corsia (separati: 3 legami sul Rocket piccolo, 7 con 16 posti, 1 sul PicoRV32 k 4; due gruppi: 1 sul Rocket piccolo).
7. **La raccomandazione sulla corsia non cambia.** I numeri di lr10 (2.200 e 1.933 cicli) vengono dalla corsia a gruppo con le catene intere, 0 riporti spezzati in tutti i calendari (`../corsia-lr10/RISULTATI.md`). La scelta di Lf 4 è
   per il margine di frequenza (0,399 ns contro 0,087), che non cambia; il confronto "alla pari" nel calendario, fatto prima, usa in parte numeri colpiti (674 e 693; 1.902, 1.831, 1.924 e 1.840). Se un giorno servono due corsie da 4 posti (il piano B di lr10), prima va
   scritta l'assegnazione per catene.

## 1. Il conto (MISURATO)

| Corsa | Forma | VCPL (a lista / B 1 / B 2) | Legami spezzati | Catene spezzate | Direzione | Cicli sbagliati |
| --- | --- | --- | --- | --- | --- | --- |
| PicoRV32 k 16, Lf 2 | gruppo:isa | 200 / 200 / 155 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2 | gruppo:fuso | 171 / 163 / 152 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2 | separati:isa | 282 / 266 / 266 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2 | separati:fuso | 267 / 259 / 253 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2, banchi (4) | gruppo | 200 / 200 / 160 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2, banchi (2) | gruppo | 200 / 200 / 173 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2, due gruppi da 4 | due gruppi | 207 / 207 / 179 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 16, Lf 2, da capo | gruppo | 200 / 200 / 160 | 0 di 16 | 0 di 9 | - | non serve (0 spezzati) |
| PicoRV32 k 4, Lf 2 | gruppo:isa | 227 / 226 / 226 | 1 di 16 | 1 di 9 | 1 normale → corsia | 0 di 1.000 |
| PicoRV32 k 4, Lf 2 | gruppo:fuso | 226 / 226 / 226 | 1 di 16 | 1 di 9 | 1 normale → corsia | 0 di 1.000 |
| PicoRV32 k 4, Lf 2 | separati:isa | 391 / 391 / 391 | 2 di 16 | 2 di 9 | 1 corsia → corsia, 1 normale → corsia | 0 di 1.000 |
| PicoRV32 k 4, Lf 2 | separati:fuso | 391 / 391 / 391 | 2 di 16 | 2 di 9 | 1 corsia → corsia, 1 normale → corsia | 0 di 1.000 |
| Rocket piccolo k 64, Lf 2 | gruppo:isa | 997 / 869 / 668 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2 | gruppo:fuso | 921 / 834 / 646 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2 | separati:isa | 1075 / 955 / 908 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2 | separati:fuso | 1055 / 909 / 881 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2, meno giri | gruppo:isa | 997 / 900 / 702 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2, meno giri | separati_da_gruppo:isa | 913 / 889* | 8 di 108 | 5 di 51 | 2 corsia → corsia, 2 corsia → normale, 4 normale → corsia | 30 di 200 |
| Rocket piccolo k 64, Lf 2, 16 posti | gruppo:isa | 781 / 730 / 557 | 13 di 108 | 13 di 51 | 13 normale → corsia | 24 di 200 |
| Rocket piccolo k 64, Lf 2, 16 posti | gruppo:fuso | 836 / 705 / 527 | 13 di 108 | 13 di 51 | 13 normale → corsia | 24 di 200 |
| Rocket piccolo k 64, Lf 2, 16 posti | separati:isa | 1057 / 942 / 942 | 15 di 108 | 15 di 51 | 2 corsia → corsia, 13 normale → corsia | 37 di 200 |
| Rocket piccolo k 64, Lf 2, 16 posti | separati:fuso | 1061 / 912 / 912 | 15 di 108 | 15 di 51 | 2 corsia → corsia, 13 normale → corsia | 37 di 200 |
| Rocket piccolo k 64, Lf 4 | gruppo:isa | 929 / 880 / 676 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 4 | gruppo:fuso | 928 / 828 / 675 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 4 | separati:isa | 1089 / 1054 / 1046 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 4 | separati:fuso | 1042 / 969 / 969 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2, banchi (4) | gruppo | 999 / 871 / 666 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2, due gruppi da 4 | due gruppi | 1012 / 880 / 693 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 2, da capo | gruppo | 999 / 871 / 666 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |
| Rocket piccolo k 64, Lf 4, da capo | gruppo | 948 / 880 / 674 | 6 di 108 | 5 di 51 | 2 corsia → normale, 4 normale → corsia | 26 di 200 |

"Forma": gruppo = 8 core veloci con i registri in comune, la forma scelta; separati = ognuno con i suoi. Il conto è lo stesso per il calendario a lista e per i piani B 1 e B 2 e per l'invio `isa` e `fuso`: i pezzi della catena
finiscono nella corsia (o fuori) già nel primo insieme, e i passi dopo aggiungono altre istruzioni ma non chiudono la catena.
\* A lista / piano B 3. Il conto è fatto sul calendario del B 3; quello a lista (913) usa la stessa divisione delle istruzioni fra i core, quindi ha gli stessi legami spezzati.
Nelle righe "da capo" è pubblicato solo il B 2.
"Cicli sbagliati": cicli del chip con risultato diverso su 200 (Rocket) o 1.000 (PicoRV32), stato, ingressi e memorie a caso.

**PicoRV32 k 4:** nessun ciclo sbagliato su 1.000 a caso, ma cercando con parole più estreme (tutte 0, tutte 1, pochi 1) se ne trovano 8 su 20.000 a gruppo e 166 su 20.000 a core separati (`risultati/trova-danno-m1-k4.txt`).
Uno solo basta a dire che il calendario non fa lo stesso conto del chip; se quello stato si presenta in un programma vero non è verificato.

**Gli altri chip, solo il primo calendario** (`conta_primo.py`, `risultati/primo.txt`; stesso VCPL "A lista" pubblicato; Rocket piccolo e PicoRV32 k 4, rifatti così, danno il conto della tabella sopra):

| Chip | Gruppo: spezzati | Cicli sbagliati | Con `con_catene` | Separati: spezzati | Con `con_catene` |
| --- | --- | --- | --- | --- | --- |
| 16 PicoRV32 k 128, Lf 2 e Lf 4 | 0 di 256 | - | 0 | 0 | 0 |
| Rocket grande k 128, Lf 2 e Lf 4 | 13 di 299 | 30 di 200 | 0 | 14 | 4 |
| Rocket grande k 64, Lf 2 | 3 di 299 | 10 di 200 | 0 | 4 | 5 |
| Rocket grande k 64, Lf 4 | 2 di 299 | 10 di 200 | 0 | 2 | 2 |
| Rocket a 6 core k 256, Lf 2 | 4 di 2.118 | 17 di 200 | 0 | 4 | 3 |
| Rocket a 6 core k 256, Lf 4 | 0 di 2.118 | - | 0 | 0 | 0 |

## 2. Quali numeri pubblicati sono colpiti

Descrivono un programma che sbaglierebbe dei conti. Non sono ritirati: vanno rifatti con le catene intere prima di usarli.

**La regola:** è colpito ogni numero calcolato da un VCPL con la corsia del Rocket piccolo o di PicoRV32 k 4, e da un VCPL del Rocket grande o del Rocket a 6 core con Lf 2 a lista, B 1 o B 2 uguale al B 1 (sotto). Dove stanno quelli contati fino in fondo:

| Dove | Colpiti |
| --- | --- |
| `../corsia-calendario/RISULTATO.md` §3, tabella | le 14 righe del Rocket piccolo e le 4 di PicoRV32 k 4: colonne "A lista", "Piano B 1", "Piano B 2", "Limite (B 2)" (tra cui 668, 646, 676, 908, 889, 557; 226 e 391), con i loro guadagni (2,48×, 2,97×, 2,73×, 1,58×...) |
| stesso file, "Migliore di oggi" | Rocket piccolo: 2,84×, 1,74×, 1,78×; con l'invio fuso 2,69× e 1,61× |
| stesso file, §4 e §6 | gli estremi del Rocket piccolo: 1,78× a lista, 2,48×, 2,97×, 2,37×, 2,84×, 2,39× (fuso), 3 dei 5 confronti in cui il fuso è più alto, 11,4% dal limite, 637 cicli di attesa su 997; il 2,7× del PicoRV32 |
| `../corsia-calendario/registri/RISULTATI.md` | Rocket piccolo: 668, 666 (2,49×), 693, **674 con Lf 4, la forma scelta (2,46×)**; i confronti Lf 4 / Lf 2 (1,012, +4,5%, +2,6%) e Lf 4 / due gruppi (+2,8%), i µs per Vcycle (2,817, 2,696, 2,772); porte e registri della corsia; le letture e le uscite delle due prove in Verilator, e le 5.564 letture sbagliate della prova con il riuso anticipato |

**Non colpiti:** le colonne "VCPL oggi" (senza corsia: 0 spezzati), tutto PicoRV32 k 16, la sintesi e la frequenza della corsia, i numeri di lr10. Il "Modello giro 4" non è un calendario e non è stato guardato.

**Rocket grande e Rocket a 6 core con Lf 2.** Il piano B 1 cambia i tempi e non la divisione; dove il B 2 non migliora, il programma rende il calendario del B 1. Quindi (elenco completo in `risultati/b2.txt`):

- **Colpiti:** tutte le colonne "A lista" e "Piano B 1", con e senza banchi, tranne la riga del piano B 3, e i B 2 uguali al B 1: Rocket a 6 core **1.885, 1.902, 1.831** a gruppo, 1.924 e 1.840 a due gruppi, 2.009 e 1.919 separati; Rocket grande 988, 975, 1.085, 1.053, 1.298 separati e
  1.168 a gruppo con l'invio fuso. Con loro ogni guadagno e confronto che ne viene (tra cui 2,12× in `registri/RISULTATI.md` r. 46, 2,06× e 2,03× del 6 core, 1,87× del 6 core separati, 1,65× e 1,53× del Rocket grande separati; Lf 4 / Lf 2 +8,6%, +4,6% e +6,7%; le incertezze 3,9% e 4,6%).
  Il 1.831 è citato anche in `../o8-memorie/RISULTATI-O8.md` r. 228 e in `../lr10-fnxir/RISULTATI-LR10.md` r. 199.
- **Non contati, da trattare come dubbi:** i B 2 diversi dal B 1 (tra cui 737, 747, 779, 760 del Rocket grande, 789 rifatto dopo: 783, e 1.787, cioè 2,18×, del 6 core): partono da una divisione con riporti spezzati e aggiungono istruzioni. E il B 3 del Rocket grande (1.058 a lista, 999).

**Rocket a 6 core con Lf 4 e 16 PicoRV32:** a lista e B 1 a posto; il B 2 dove è diverso dal B 1 (tra cui 1.838 e 409) non contato, tranne il 1.851 della forma scelta: contato dopo, 0 (`RIMISURA.md`). **Rocket a 64 core:** non contato.

**Di quanto cambierebbero:** nella forma scelta poco: 674 → 694, 789 → 783, 1.851 uguale (`RIMISURA.md`). Per le altre forme non lo so, e non lo indovino. Gli altri dati vicini sono due, tutti e due con pochi riporti spezzati, quindi non si estendono: PicoRV32 k 4 a gruppo resta 226 (MISURATO, `con_catene`, `risultati/prova-k4.txt`), lr10 FPGA 5 con 315 core passa da 2.029 a
2.027 cicli (MISURATO).

## 3. Le verifiche di oggi lo lasciano passare (MISURATO)

| Verifica | Cosa guarda | Cosa dice sui calendari con 6 legami spezzati |
| --- | --- | --- |
| `verifica` (`calendario_corsia.py`) | tempi, posti, rete, arrivi | 0 errori, su tutti |
| `verifica_banchi` (`calendario_vincolato.py`) | banchi, posti, porte, registri | 0 errori, su tutti |
| `prova_da_capo.py` (la corsia in Verilator) | ogni lettura, scrittura e `SEND` della corsia | "diverse 0" sul Rocket piccolo, Lf 2 e Lf 4, rifatta sullo stesso calendario contato |

La terza non può vederlo per costruzione: non esegue le istruzioni del chip ma altre con le stesse letture, e si aspetta riporto 0 da ogni valore che arriva da un altro core. L'hardware della corsia fa quello che il calendario dice; è il calendario che
chiede una cosa sbagliata.
**Rimedio, già scritto:** la voce "riporto" di `lab/rtl-fpga/corsia-lr10/ricontrolla.py`, che ferma una corsa se un riporto e chi lo legge stanno in core diversi. Quando si riapre quel programma va in `misura_fpga`, accanto a ogni chiamata di `verifica` (che da
sola non riceve le istruzioni del chip e non può vedere i riporti).

## 4. La rimisura più piccola che serve (**fatta il 23/12: `RIMISURA.md`**, 694, 783 e 1.851)

**Un passo solo:** rifare la forma scelta (un gruppo, invio `isa`, banchi, Lf 4) con `con_catene`, contando i legami sul calendario finale. Rocket piccolo circa 6 minuti, Rocket grande 9, Rocket a 6 core 21 (STIMATO dai tempi pubblicati,
una corsa alla volta). Costo 0 €. Un gruppo solo con `con_catene` non lascia legami spezzati nel primo calendario di nessuno dei chip contati (tabella sopra).

- **Tutti e tre i chip vanno rifatti:** il conto veloce dice già che Rocket piccolo e Rocket grande sono colpiti; il 6 core con Lf 4 parte da 0, ma il suo B 2 non è contato, e la stessa corsa lo dice: se ridà tutti i numeri pubblicati (non solo 1.851), era a posto.
- **Si fa da fuori,** senza toccare i file di `corsia-calendario/`, come per lr10. I chip si rifanno con la ricetta di `lab/rtl-fpga/riporti-corsia/README.md` (il convertitore di oggi li rifiuta).
- **16 PicoRV32:** con i banchi non è mai stato misurato; si fa solo se serve.
- **Lf 2, 16 posti, core separati e due gruppi da 4** non servono a nessuna decisione aperta: basta la nota che sono colpiti. Prima di rifare separati o due gruppi serve che `assegna_separati` e `assegna_da_gruppo` diano la catena intera a un solo
  gruppo di posti.

## 5. Prove che il conto è giusto

- **Stesso calendario:** 11 corse ridanno tutti i numeri pubblicati (VCPL a ogni passo, nodi, istruzioni, limiti, registri); le 3 prove da capo ridanno il testo pubblicato parola per parola. Le impronte dei due chip sono uguali.
  Degli 88 calendari, 6 (a lista e B 1 delle prove da capo) non hanno un numero pubblicato con cui confrontarli.
- **Caso noto:** sul vecchio calendario di lr10 trova i 2 legami spezzati già noti su 879, su quello corretto 0; 3 guasti messi apposta, trovati (`risultati/prova-conto.txt`).
- **Secondo conto** in awk (`conta.sh`): uguale su 88 calendari (`risultati/conto-awk.txt`). È indipendente nel conto, non nei dati: istruzioni e core li scrive lo stesso Python.
- **Conto veloce:** 22 calendari a lista, 16 dei tre chip nuovi, tutti con il VCPL pubblicato; il conto in awk è uguale su tutti (ultima colonna di `risultati/primo.txt`).
- **Il ciclo del chip** usato per dire "sbagliato" è uguale all'interprete della fase 1 su 220 cicli a caso, 0 valori diversi (`risultati/prova-esegui.txt`).

## 6. Revisioni

| Giro | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1, piano | 0 CRITICO, 1 ALTO, 4 MEDIO, 3 BASSO | 0 / 0 / 2 / 3 | corretti tutti |
| 2, piano | 0 / 1 / 0 / 0 | 0 / 0 / 1 / 2 | corretti tutti; rilettura della correzione da un revisore nuovo: 0 / 0 / 0 / 1 (gli errori di `verifica_banchi` non si stampavano; ora sì), senza rapporto a parte |
| 3, risultati e programmi | 0 / 0 / 3 / 4 | 0 / 0 / 1 / 3 | corretti tutti; il conto rifatto da tutti e due con un programma loro: uguale su 88 calendari |
| 4, correzioni | 0 / 0 / 0 / 2 | 0 / 0 / 2 / 2 | corretti tutti; aggiunto il conto veloce sugli altri chip |
| 5, correzioni | 0 / 0 / 1 / 1 | 0 / 0 / 1 / 2 | stesso rilievo medio: dove il B 2 è uguale al B 1 i numeri sono colpiti, non dubbi; corretti tutti |
| 6, correzioni | 0 / 0 / 0 / 2 | 0 / 0 / 0 / 2 | **pulito per tutti e due**; bassi corretti, prove automatiche rifatte |

I rapporti sono in `gstack/`: 01-04 il piano, 05-12 i risultati (4 giri).

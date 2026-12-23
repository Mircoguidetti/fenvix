# Corsia veloce con il calendario vero (19/12/2026)

Richiesta: Mirco, 19/12 07:45 UTC ("Falli partire"), sul passo 3 di `luce-giro4/RISULTATO.md` §7: costruire il
calendario vero con latenza per core, in un file separato che usa il compilatore della fase 2 da fuori, e misurare
quanto del guadagno della corsia veloce resta su PicoRV32 e Rocket; se possibile anche il Rocket a 64 core su 8 FPGA.
Costo: 0 €. Nessun file del motore, del compilatore, dell'interprete o del giro 4 è cambiato: tutto è in
`lab/rtl-fpga/corsia-calendario/` (README lì) e li usa da fuori. **Nota del 23/12/2026:** i numeri con la corsia segnati in `riporti-corsia/RISULTATI.md` §2 vengono da calendari che spezzano riporti o che non sono stati contati; quelli validi della forma scelta sono in `riporti-corsia/RIMISURA.md` (cartella `../riporti-corsia/`).

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo),
DICHIARATO (venditore).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** calendari veri a lista con latenza per core (VCPL in cicli del motore) su PicoRV32 (1 e 16), Rocket
  piccolo e grande a 1 core, Rocket grande a 6 core (Parendi 3×3), Rocket a 64 core su 8 FPGA (§5); ogni calendario
  ricontrollato da una funzione indipendente (zero errori su tutte le corse); con la corsia vuota il calendario ridà
  gli stessi tempi del compilatore, nodo per nodo, in ogni corsa; il compilatore di oggi al suo meglio (più k, con e
  senza spostamento di alberi); i file dei chip sono gli stessi del giro 4 (sha256 uguali).
- **STIMATO:** niente nei numeri del calendario. La velocità vera è f / VCPL: le frequenze restano quelle del giro 4
  (STIMATO, NON verificate).
- **NON verificato:** che un core veloce (latenza 2-4) giri alla frequenza dei core a 14 stadi (sintesi, fase 3);
  che una corsia "a gruppo" (8 core veloci che condividono i registri: 365-1.931 registri misurati, 8 risultati e
  circa 16 letture per ciclo) si possa fare su FPGA alla frequenza piena (sintesi, fase 3); il programma vero del
  motore con la corsia (qui si costruisce il calendario, non le istruzioni né la memoria dei registri).

## 1. Cosa c'è di nuovo rispetto al giro 4

Il giro 4 contava un **limite** con un modello (trovato 2,2-3,0× sui Rocket, prudente 1,4-2,2×). Qui il calendario
è **costruito**, con le regole vere del compilatore:
- l'insieme dei nodi veloci è quello del giro 4 (stesso programma `corsia.py`, non modificato);
- le loro istruzioni (tranne LLD/LST, che restano nel core della loro memoria) vanno nella corsia e il grafo si rifà
  con `calendario.pianifica` vero: invii, copie delle parole di stato e scritture nascono dalle regole del
  compilatore;
- il calendario è quello a lista del compilatore (stessa priorità, un nodo per ciclo per core, rete del toro con
  collegamenti e arrivi), con latenza Lf nei core veloci; un valore che passa fra corsia e core normali è un'istruzione
  SEND (ISA di oggi: parte dopo la latenza del produttore e arriva dopo L o Lf + salto + 1), un arrivo per ciclo per
  core;
- due forme di corsia: **gruppo** (8 core veloci che condividono i registri: un core largo 8, come conta il modello)
  e **separati** (8 core veloci da 1 posto, ognuno con i suoi registri: un valore fra due core veloci è un SEND);
- due forme di invio: **isa** (ISA di oggi) e **fuso** (un SEND parte il ciclo dopo il suo produttore: cambia
  l'hardware, quindi si confronta con oggi rifatto anche lui con l'invio fuso).

**Cosa il modello del giro 4 non vedeva (trovato leggendo il codice e misurato qui):** un valore che passa da un core
normale alla corsia costa nel modello L + salto (16 cicli con salto 2); con l'ISA di oggi è un SEND: L + L + salto + 1
(31 cicli). E il calendario a lista, con latenze corte, si allontana dal suo limite (già visto nel giro 4, E1).

## 2. Controlli (MISURATO)

- Corsia vuota → stessi tempi del compilatore, nodo per nodo (`controllo_senza_corsia: ok` in ogni `.json`;
  `assert` sempre acceso).
- `verifica` ricontrolla da capo ogni calendario: ogni arco, posti per ciclo e per core, collegamenti del toro, arrivi,
  VCPL. Zero errori su tutte le corse (`tabella.py` si ferma se uno non è zero, anche per oggi rifatto con il piano B 1
  e con l'invio fuso). `prova_verifica.py`: su calendari
  veri zero errori, e 4 rotture fatte apposta (arco, posti, collegamento, VCPL) trovate tutte
  (`risultati/prova-verifica.txt`). Il revisore gstack ne ha provate altre 2 (troppi nodi nella corsia, due arrivi
  nello stesso ciclo): trovate.
- `limite`: sotto quel VCPL nessun calendario di quel grafo con quelle regole può scendere (cammino più lungo con le
  latenze vere; regola di Jackson per i core da 1 posto; per la corsia a gruppo testa minima + ⌈n/8⌉ − 1 + coda
  minima). In ogni corsa VCPL ≥ limite: `assert` sul calendario a lista e (aggiunti dopo il giro 3, quando le corse
  erano già fatte) sui piani B 1, 2 e 3; i `.json` li rispettano tutti (ricontrollato dai revisori del giro 3).

## 3. Risultato sui chip che stanno in una FPGA

Tabella scritta da `tabella.py --md` dai `.json` (completa con tutte le varianti in `risultati/tabella.txt`).
Guadagno = VCPL di oggi / VCPL con la corsia, stesso chip e stesso k; per i piani B contro oggi rifatto con lo stesso
piano B (oggi non migliora quasi mai: il calendario di oggi a L 14 è già vicino al suo limite); `fuso` contro oggi
rifatto con l'invio fuso. "A lista" = calendario del compilatore com'è; piano B 1 = priorità corretta sulla catena
critica (`migliora`); piano B 2 = nodi veloci scelti con il calendario vero (`affina`); limite = sotto il quale non si
scende con l'insieme del piano B 2.

<!-- tabella: python3 lab/rtl-fpga/corsia-calendario/tabella.py --md -->
| Chip, k, Lf/salto, nf | Variante | VCPL oggi | Modello giro 4 | A lista | Piano B 1 | Piano B 2 | Limite (B 2) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Rocket grande 6 core, k 256, 2/2, 8 | gruppo:isa | 3889 | 2.69× | 2308 (1.69×) | 1885 (2.06×) | 1885 (**2.06×**) | 1593 (2.44×) |
| Rocket grande 6 core, k 256, 2/2, 8 | separati:isa | 3889 | 2.69× | 2355 (1.65×) | 2009 (1.94×) | 2009 (**1.94×**) | 1595 (2.44×) |
| Rocket grande 6 core (corsa lunga: piano B 1 con 30 giri), k 256, 2/2, 8 | gruppo:isa | 3889 | 2.69× | 2308 (1.69×) | 1805 (2.15×) | 1787 (**2.18×**) | 1536 (2.53×) |
| Rocket grande 6 core (corsa lunga: piano B 1 con 30 giri), k 256, 2/2, 8 | separati:isa | 3889 | 2.69× | 2355 (1.65×) | 1919 (2.03×) | 1919 (**2.03×**) | 1595 (2.44×) |
| Rocket grande 6 core, k 256, 4/4, 8 | gruppo:isa | 3889 | 2.63× | 2274 (1.71×) | 1904 (2.04×) | 1838 (**2.12×**) | 1660 (2.34×) |
| Rocket grande 6 core, k 256, 4/4, 8 | separati:isa | 3889 | 2.63× | 2326 (1.67×) | 2036 (1.91×) | 2012 (**1.93×**) | 1710 (2.27×) |
| Rocket piccolo 1 core, k 64, 2/2, 8 | gruppo:isa | 1656 | 2.97× | 997 (1.66×) | 869 (1.91×) | 668 (**2.48×**) | 630 (2.63×) |
| Rocket piccolo 1 core, k 64, 2/2, 8 | gruppo:fuso | 1545 | 2.97× | 921 (1.68×) | 834 (1.85×) | 646 (**2.39×**) | 583 (2.65×) |
| Rocket piccolo 1 core, k 64, 2/2, 8 | separati:isa | 1656 | 2.97× | 1075 (1.54×) | 955 (1.73×) | 908 (**1.82×**) | 770 (2.15×) |
| Rocket piccolo 1 core, k 64, 2/2, 8 | separati:fuso | 1545 | 2.97× | 1055 (1.46×) | 909 (1.70×) | 881 (**1.75×**) | 738 (2.09×) |
| Rocket piccolo 1 core (corsa con meno giri, per il piano B 3), k 64, 2/2, 8 | separati_da_gruppo:isa (piano B 3: B 1 sul calendario dei separati assegnati dal gruppo) | 1656 | 2.97× | 913 (1.81×) | 889 (**1.86×**) | - | 763 (2.17×) |
| Rocket piccolo 1 core (corsa con meno giri, per il piano B 3), k 64, 2/2, 8 | gruppo:isa | 1656 | 2.97× | 997 (1.66×) | 900 (1.84×) | 702 (**2.36×**) | 630 (2.63×) |
| Rocket piccolo 1 core, k 64, 2/2, 16 | gruppo:isa | 1656 | 3.44× | 781 (2.12×) | 730 (2.27×) | 557 (**2.97×**) | 544 (3.04×) |
| Rocket piccolo 1 core, k 64, 2/2, 16 | gruppo:fuso | 1545 | 3.44× | 836 (1.85×) | 705 (2.19×) | 527 (**2.93×**) | 513 (3.01×) |
| Rocket piccolo 1 core, k 64, 2/2, 16 | separati:isa | 1656 | 3.44× | 1057 (1.57×) | 942 (1.76×) | 942 (**1.76×**) | 779 (2.13×) |
| Rocket piccolo 1 core, k 64, 2/2, 16 | separati:fuso | 1545 | 3.44× | 1061 (1.46×) | 912 (1.69×) | 912 (**1.69×**) | 779 (1.98×) |
| Rocket piccolo 1 core, k 64, 4/4, 8 | gruppo:isa | 1656 | 2.88× | 929 (1.78×) | 880 (1.88×) | 676 (**2.45×**) | 655 (2.53×) |
| Rocket piccolo 1 core, k 64, 4/4, 8 | gruppo:fuso | 1545 | 2.88× | 928 (1.66×) | 828 (1.87×) | 675 (**2.29×**) | 623 (2.48×) |
| Rocket piccolo 1 core, k 64, 4/4, 8 | separati:isa | 1656 | 2.88× | 1089 (1.52×) | 1054 (1.57×) | 1046 (**1.58×**) | 901 (1.84×) |
| Rocket piccolo 1 core, k 64, 4/4, 8 | separati:fuso | 1545 | 2.88× | 1042 (1.48×) | 969 (1.59×) | 969 (**1.59×**) | 869 (1.78×) |
| Rocket grande 1 core, k 128, 2/2, 8 | gruppo:isa | 1626 | 2.56× | 1083 (1.50×) | 934 (1.74×) | 737 (**2.21×**) | 724 (2.25×) |
| Rocket grande 1 core, k 128, 2/2, 8 | gruppo:fuso | 1548 | 2.56× | 1075 (1.44×) | 907 (1.71×) | 723 (**2.14×**) | 710 (2.18×) |
| Rocket grande 1 core, k 128, 2/2, 8 | separati:isa | 1626 | 2.56× | 1166 (1.39×) | 988 (1.65×) | 988 (**1.65×**) | 880 (1.85×) |
| Rocket grande 1 core, k 128, 2/2, 8 | separati:fuso | 1548 | 2.56× | 1134 (1.37×) | 975 (1.59×) | 975 (**1.59×**) | 861 (1.80×) |
| Rocket grande 1 core (corsa con meno giri, per il piano B 3), k 128, 2/2, 8 | separati_da_gruppo:isa (piano B 3: B 1 sul calendario dei separati assegnati dal gruppo) | 1626 | 2.56× | 1058 (1.54×) | 999 (**1.63×**) | - | 919 (1.77×) |
| Rocket grande 1 core (corsa con meno giri, per il piano B 3), k 128, 2/2, 8 | gruppo:isa | 1626 | 2.56× | 1083 (1.50×) | 978 (1.66×) | 782 (**2.08×**) | 757 (2.15×) |
| Rocket grande 1 core, k 128, 4/4, 8 | gruppo:isa | 1626 | 2.45× | 1088 (1.49×) | 1011 (1.61×) | 760 (**2.14×**) | 756 (2.15×) |
| Rocket grande 1 core, k 128, 4/4, 8 | gruppo:fuso | 1548 | 2.45× | 1067 (1.45×) | 978 (1.58×) | 750 (**2.06×**) | 741 (2.09×) |
| Rocket grande 1 core, k 128, 4/4, 8 | separati:isa | 1626 | 2.45× | 1192 (1.36×) | 1085 (1.50×) | 1085 (**1.50×**) | 1010 (1.61×) |
| Rocket grande 1 core, k 128, 4/4, 8 | separati:fuso | 1548 | 2.45× | 1173 (1.32×) | 1053 (1.47×) | 1053 (**1.47×**) | 962 (1.61×) |
| Rocket grande 1 core, k 64, 2/2, 8 | gruppo:isa | 1970 | 2.18× | 1552 (1.27×) | 1178 (1.67×) | 1051 (**1.87×**) | 970 (2.03×) |
| Rocket grande 1 core, k 64, 2/2, 8 | gruppo:fuso | 1887 (B 1864) | 2.18× | 1539 (1.23×) | 1156 (1.61×) | 1071 (**1.74×**) | 958 (1.95×) |
| Rocket grande 1 core, k 64, 2/2, 8 | separati:isa | 1970 | 2.18× | 1627 (1.21×) | 1320 (1.49×) | 1307 (**1.51×**) | 1149 (1.71×) |
| Rocket grande 1 core, k 64, 2/2, 8 | separati:fuso | 1887 (B 1864) | 2.18× | 1621 (1.16×) | 1298 (1.44×) | 1298 (**1.44×**) | 1112 (1.68×) |
| Rocket grande 1 core, k 64, 4/4, 8 | gruppo:isa | 1970 | 2.16× | 1594 (1.24×) | 1206 (1.63×) | 1083 (**1.82×**) | 1001 (1.97×) |
| Rocket grande 1 core, k 64, 4/4, 8 | gruppo:fuso | 1887 (B 1864) | 2.16× | 1573 (1.20×) | 1168 (1.60×) | 1168 (**1.60×**) | 1025 (1.82×) |
| Rocket grande 1 core, k 64, 4/4, 8 | separati:isa | 1970 | 2.16× | 1712 (1.15×) | 1485 (1.33×) | 1382 (**1.43×**) | 1117 (1.76×) |
| Rocket grande 1 core, k 64, 4/4, 8 | separati:fuso | 1887 (B 1864) | 2.16× | 1681 (1.12×) | 1451 (1.28×) | 1324 (**1.41×**) | 1063 (1.75×) |
| 16 PicoRV32, k 128, 2/2, 8 | gruppo:isa | 659 | 1.69× | 444 (1.48×) | 444 (1.48×) | 409 (**1.61×**) | 404 (1.63×) |
| 16 PicoRV32, k 128, 2/2, 8 | gruppo:fuso | 583 | 1.69× | 397 (1.47×) | 388 (1.50×) | 382 (**1.53×**) | 377 (1.55×) |
| 16 PicoRV32, k 128, 2/2, 8 | separati:isa | 659 | 1.69× | 555 (1.19×) | 555 (1.19×) | 494 (**1.33×**) | 473 (1.39×) |
| 16 PicoRV32, k 128, 2/2, 8 | separati:fuso | 583 | 1.69× | 512 (1.14×) | 499 (1.17×) | 466 (**1.25×**) | 452 (1.29×) |
| 16 PicoRV32, k 128, 4/4, 8 | gruppo:isa | 659 | 1.68× | 442 (1.49×) | 438 (1.50×) | 420 (**1.57×**) | 408 (1.62×) |
| 16 PicoRV32, k 128, 4/4, 8 | gruppo:fuso | 583 | 1.68× | 399 (1.46×) | 389 (1.50×) | 387 (**1.51×**) | 380 (1.53×) |
| 16 PicoRV32, k 128, 4/4, 8 | separati:isa | 659 | 1.68× | 545 (1.21×) | 523 (1.26×) | 506 (**1.30×**) | 477 (1.38×) |
| 16 PicoRV32, k 128, 4/4, 8 | separati:fuso | 583 | 1.68× | 492 (1.18×) | 487 (1.20×) | 487 (**1.20×**) | 485 (1.20×) |
| PicoRV32, k 16, 2/2, 8 | gruppo:isa | 658 | 4.42× | 200 (3.29×) | 200 (3.29×) | 155 (**4.25×**) | 154 (4.27×) |
| PicoRV32, k 16, 2/2, 8 | gruppo:fuso | 544 | 4.42× | 171 (3.18×) | 163 (3.34×) | 152 (**3.58×**) | 152 (3.58×) |
| PicoRV32, k 16, 2/2, 8 | separati:isa | 658 | 4.42× | 282 (2.33×) | 266 (2.47×) | 266 (**2.47×**) | 259 (2.54×) |
| PicoRV32, k 16, 2/2, 8 | separati:fuso | 544 | 4.42× | 267 (2.04×) | 259 (2.10×) | 253 (**2.15×**) | 243 (2.24×) |
| PicoRV32, k 4, 2/2, 8 | gruppo:isa | 620 (B 617) | 2.74× | 227 (2.73×) | 226 (2.73×) | 226 (**2.73×**) | 226 (2.73×) |
| PicoRV32, k 4, 2/2, 8 | gruppo:fuso | 604 (B 597) | 2.74× | 226 (2.67×) | 226 (2.64×) | 226 (**2.64×**) | 226 (2.64×) |
| PicoRV32, k 4, 2/2, 8 | separati:isa | 620 (B 617) | 2.74× | 391 (1.59×) | 391 (1.58×) | 391 (**1.58×**) | 391 (1.58×) |
| PicoRV32, k 4, 2/2, 8 | separati:fuso | 604 (B 597) | 2.74× | 391 (1.54×) | 391 (1.53×) | 391 (**1.53×**) | 391 (1.53×) |

**Contro il compilatore di oggi al suo meglio** (rilievo del revisore esterno, giro 1): il migliore di oggi su tutti
i k provati, con e senza spostamento di alberi (`oggi_migliore.py`, `risultati/oggi/`), contro la migliore corsia
(`tabella.py`, ultima parte):

<!-- python3 lab/rtl-fpga/corsia-calendario/tabella.py (ultima parte) -->
```
Migliore di oggi (tutti i k provati, con e senza spostamento di alberi, con e senza piano B 1; per fuso: oggi con invio fuso) contro migliore con la corsia
Rocket grande 6 core   isa  oggi 3598 (k 128, spostamento no);  gruppo:isa 1787 (2.01×, br6_k256_Lf2_s2_lungo);  separati:isa 1919 (1.87×, br6_k256_Lf2_s2_lungo)
Rocket grande 6 core   fuso oggi 3166 (k 128, spostamento no)
Rocket piccolo 1 core  isa  oggi 1581 (k 32, spostamento sì);  gruppo:isa 557 (2.84×, sr1_k64_Lf2_s2_nf16);  separati:isa 908 (1.74×, sr1_k64_Lf2_s2);  separati_da_gruppo:isa 889 (1.78×, sr1_k64_Lf2_s2_dagruppo)
Rocket piccolo 1 core  fuso oggi 1416 (k 128, spostamento no);  gruppo:fuso 527 (2.69×, sr1_k64_Lf2_s2_nf16);  separati:fuso 881 (1.61×, sr1_k64_Lf2_s2)
Rocket grande 1 core   isa  oggi 1626 (k 128, spostamento no);  gruppo:isa 737 (2.21×, br1_k128_Lf2_s2);  separati:isa 988 (1.65×, br1_k128_Lf2_s2);  separati_da_gruppo:isa 999 (1.63×, br1_k128_Lf2_s2_dagruppo)
Rocket grande 1 core   fuso oggi 1495 (k 256, spostamento no);  gruppo:fuso 723 (2.07×, br1_k128_Lf2_s2);  separati:fuso 975 (1.53×, br1_k128_Lf2_s2)
16 PicoRV32            isa  oggi 659 (k 128, spostamento no);  gruppo:isa 409 (1.61×, m16_k128_Lf2_s2);  separati:isa 494 (1.33×, m16_k128_Lf2_s2)
16 PicoRV32            fuso oggi 583 (k 128, spostamento no);  gruppo:fuso 382 (1.53×, m16_k128_Lf2_s2);  separati:fuso 466 (1.25×, m16_k128_Lf2_s2)
PicoRV32               isa  oggi 608 (k 8, spostamento no);  gruppo:isa 155 (3.92×, m1_k16_Lf2_s2);  separati:isa 266 (2.29×, m1_k16_Lf2_s2)
PicoRV32               fuso oggi 541 (k 8, spostamento no);  gruppo:fuso 152 (3.56×, m1_k16_Lf2_s2);  separati:fuso 253 (2.14×, m1_k16_Lf2_s2)
```

## 4. Cosa vuol dire (giudizio con i dati)

**Sì, una buona parte del guadagno resta, ma solo con un calendario migliore e con la corsia "a gruppo".**

1. *Con il calendario a lista di oggi ne resta poco.* Sui Rocket a 1 core il calendario del compilatore com'è dà
   1,24-1,78× (gruppo, isa, 8 core veloci), contro 2,2-3,0× trovati dal modello (MISURATO). Due cause, misurate: la priorità del
   calendario a lista ("cammino fino alla fine") non vede quando un nodo diventa pronto, e i nodi della catena critica
   aspettano un posto nei core normali (sul Rocket piccolo, 637 dei 997 cicli della catena critica sono attese nei core normali dopo
   che il nodo era pronto, 649 contando anche le 12 nella corsia: 552 per un posto di un core normale, 85 di invii che aspettano un posto o la rete,
   `risultati/diagnosi-sr1-k64.txt`); e ogni valore che passa fra core normali e corsia costa un SEND vero (31 cicli invece di 16).
2. *Con i due piani B torna quasi tutto, sulla corsia a gruppo.* Piano B 1 (priorità corretta sulla catena critica) e
   piano B 2 (nodi veloci scelti con il calendario vero) portano i Rocket a 1 core con 8 core veloci a **1,82-2,48×** (isa; con l'invio fuso da 1,60×)
   allo stesso k, e il Rocket a 6 core a **2,06-2,18×** (2,18× nella corsa lunga, con 30 giri del piano B 1); con 16 core veloci il Rocket piccolo arriva a **2,97×**
   (MISURATO). Il calendario finale (isa) sta a 0,5-8,4% dal suo limite sui Rocket a 1 core (11,4% nella corsa `_dagruppo`, fatta
   con meno giri; con l'invio fuso 1,2-14,0%) e a 11-18% sul Rocket a 6 core. Contro il compilatore di oggi al suo meglio (tutti i k, con
   spostamento di alberi e con lo stesso piano B 1): Rocket piccolo 2,37× (8 core veloci) e 2,84× (16), Rocket grande
   2,21×, Rocket a 6 core 2,01× (MISURATO).
3. *Con 8 core veloci separati (ognuno con i suoi registri, quello che si costruisce con i core di oggi) resta meno:*
   1,43-2,03× allo stesso k, 1,65-1,87× contro il migliore di oggi (isa; con l'invio fuso da 1,41× e da 1,53×) (MISURATO). Il piano B 3 (core assegnati dal
   calendario a gruppo) non cambia quasi niente (contro il migliore di oggi: Rocket piccolo da 1,74× a 1,78×, Rocket
   grande da 1,65× a 1,63×). Qui il collo è che ogni valore fra due core
   veloci diversi è un SEND.
4. *L'invio fuso non serve:* contro oggi rifatto con l'invio fuso il guadagno della corsia è quasi sempre uguale o
   più basso che con l'ISA di oggi (Rocket piccolo 2,39× contro 2,48×; in 5 confronti su 66 (stessa corsa, colonne a lista,
   piano B 1 e piano B 2) il fuso è più alto di 0,01-0,05×). L'invio fuso aiuta il motore senza corsia quasi quanto
   quello con la corsia: non è una leva della corsia.
5. *PicoRV32:* da solo 2,7-4,3× (gruppo) ma lì la corsia prende metà del chip (giro 4); 16 PicoRV32 1,5-1,6×.

Quindi sui Rocket a 1 core la previsione del giro 4 si conferma nella forchetta prudente-trovato di ogni corsa, e
sul Rocket a 6 core resta poco sotto il suo prudente (2,18× contro 2,22 a Lf 2; 2,12× contro 2,17 a Lf 4; 2,01× contro
il migliore di oggi), **a due condizioni**: (a) un calendario
migliore di quello a lista di oggi (fatto qui: piani B 1 e 2, a 0 €, fuori dal compilatore); (b) la corsia a gruppo,
cioè 8 core veloci che leggono e scrivono gli stessi registri (365-1.931 registri da 16 bit misurati, contati sul
calendario del piano B 1 con l'insieme del giro 4: il piano B 2 ne mette di più e non è contato; 8 scritture e circa
16 letture per ciclo). La (b) è un banco di registri a molte porte su FPGA: è il punto da verificare con la
sintesi (fase 3), NON verificato. Sui core separati, che non chiedono hardware nuovo oltre all'inoltro, il guadagno
misurato è 1,65-1,87× (isa) contro il migliore di oggi sui Rocket.

Frequenza: tutti i numeri sono in cicli del motore. La velocità vera è f / VCPL, e il core veloce deve tenere la
frequenza dei core a 14 stadi (punto aperto del giro 4, NON verificato).

## 5. Rocket a 64 core su 8 FPGA

Il giro 4 non riusciva a farlo (sistema fermato a 6,6 GB). Qui sì: `corsia.py` ora analizza ogni FPGA subito, e il
calendario vero si fa dentro la compilazione di ogni FPGA (picco 7.044 MiB, circa 7,4 GB, MISURATO, `memoria_max_mb`). Corsa
`r64_f8_k256_Lf2_s2` (k 256, Lf 2, salto 2, 8 core veloci per FPGA, piano B 1 con 10 giri, senza piano B 2: con
267.000-284.000 nodi per FPGA il piano B 2 costa molte ore, e sul Rocket a 6 core ha dato da 0 a 3,6% in più:
1.885 → 1.885 a Lf 2, 1.805 → 1.787 a Lf 2 nella corsa lunga, 1.904 → 1.838 a Lf 4). Una corsa precedente con più corse
insieme è stata fermata dal sistema per memoria (`dmesg`, tetto della sessione circa 14,3 GB): rifatta da sola, 1 ora e 51 minuti.

Il VCPL di un chip su 8 FPGA è quello della FPGA più lenta (`compila_fpga.py`, come per il compilatore; lo scambio fra
FPGA a fine ciclo non è contato qui, ed è uguale con e senza corsia):

| | Oggi (compilatore) | Oggi + piano B 1 | Corsia gruppo, a lista | gruppo + piano B 1 | Corsia separati + piano B 1 | Limite gruppo del chip (FPGA 4) |
| --- | --- | --- | --- | --- | --- | --- |
| FPGA più lenta (MISURATO) | 3.394 (FPGA 3) | 3.334 | 2.474 | 2.242 | 2.538 | 1.437 |
| Guadagno contro oggi + piano B 1 | | | 1,35× | **1,49×** | **1,31×** | 2,32× |

Per FPGA (tabella sotto, da `tabella.py --md`): le altre 7 FPGA passano da 2.520-2.664 (oggi + piano B 1) a 1.926-1.986
cicli (gruppo, piano B 1, 1,30-1,35×); la FPGA 3, la più lenta, da 3.334 a 2.242 (1,49×). Il guadagno è più basso che
sul Rocket a 6 core in una FPGA (2,06× con lo stesso Lf 2 e il solo piano B 1 con 10 giri; 2,15× con 30 giri). Il perché non l'ho stabilito: non è il
piano B 2 mancante (sul Rocket a 6 core a Lf 2 aggiunge da 0 a 1%); i giri del piano B 1 contano (sul Rocket a 6 core da 1.885 con 10 a 1.805 con 30, il 4%), ma non spiegano tutta la distanza; anche il modello del giro 4 dà meno su queste FPGA
(trovato 2,05-2,18× sulle 7 FPGA normali e 2,65× sulla FPGA 3, contro 2,69× sul Rocket a 6 core). Il limite (1.437,
2,32×) dice che il margine c'è; la prova per capire dove si perde è `diagnosi.py` su una FPGA del Rocket a 64 core. Il compilatore di oggi a k diversi da 256 non è stato
provato su 8 FPGA (ogni compilazione di questo chip chiede circa 7 GB e mezz'ora).

| Chip, k, Lf/salto, nf | Variante | VCPL oggi | Modello giro 4 | A lista | Piano B 1 | Piano B 2 | Limite (B 2) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Rocket 64 core FPGA 0, k 256, 2/2, 8 | gruppo:isa | 2580 | 2.05× | 2140 (1.21×) | 1986 (1.30×) | - | - |
| Rocket 64 core FPGA 0, k 256, 2/2, 8 | separati:isa | 2580 | 2.05× | 2244 (1.15×) | 2047 (1.26×) | - | - |
| Rocket 64 core FPGA 1, k 256, 2/2, 8 | gruppo:isa | 2583 (B 2581) | 2.07× | 2130 (1.21×) | 1971 (1.31×) | - | - |
| Rocket 64 core FPGA 1, k 256, 2/2, 8 | separati:isa | 2583 (B 2581) | 2.07× | 2303 (1.12×) | 2134 (1.21×) | - | - |
| Rocket 64 core FPGA 2, k 256, 2/2, 8 | gruppo:isa | 2550 (B 2549) | 2.10× | 2077 (1.23×) | 1926 (1.32×) | - | - |
| Rocket 64 core FPGA 2, k 256, 2/2, 8 | separati:isa | 2550 (B 2549) | 2.10× | 2182 (1.17×) | 2032 (1.25×) | - | - |
| Rocket 64 core FPGA 3, k 256, 2/2, 8 | gruppo:isa | 3394 (B 3334) | 2.65× | 2474 (1.37×) | 2242 (1.49×) | - | - |
| Rocket 64 core FPGA 3, k 256, 2/2, 8 | separati:isa | 3394 (B 3334) | 2.65× | 3018 (1.12×) | 2538 (1.31×) | - | - |
| Rocket 64 core FPGA 4, k 256, 2/2, 8 | gruppo:isa | 2657 (B 2656) | 2.11× | 2246 (1.18×) | 1971 (1.35×) | - | - |
| Rocket 64 core FPGA 4, k 256, 2/2, 8 | separati:isa | 2657 (B 2656) | 2.11× | 2426 (1.10×) | 2130 (1.25×) | - | - |
| Rocket 64 core FPGA 5, k 256, 2/2, 8 | gruppo:isa | 2612 (B 2609) | 2.10× | 2124 (1.23×) | 1958 (1.33×) | - | - |
| Rocket 64 core FPGA 5, k 256, 2/2, 8 | separati:isa | 2612 (B 2609) | 2.10× | 2207 (1.18×) | 2050 (1.27×) | - | - |
| Rocket 64 core FPGA 6, k 256, 2/2, 8 | gruppo:isa | 2734 (B 2664) | 2.18× | 2118 (1.29×) | 1976 (1.35×) | - | - |
| Rocket 64 core FPGA 6, k 256, 2/2, 8 | separati:isa | 2734 (B 2664) | 2.18× | 2199 (1.24×) | 2069 (1.29×) | - | - |
| Rocket 64 core FPGA 7, k 256, 2/2, 8 | gruppo:isa | 2521 (B 2520) | 2.06× | 2080 (1.21×) | 1928 (1.31×) | - | - |
| Rocket 64 core FPGA 7, k 256, 2/2, 8 | separati:isa | 2521 (B 2520) | 2.06× | 2168 (1.16×) | 2037 (1.24×) | - | - |

## 6. Prossimi passi (a 0 €, con il piano B)

1. **Corsia a gruppo in hardware (il punto che decide fra 1,65-1,87× e 2,01-2,84× contro il migliore di oggi, isa).** Prova a 0 €: sintesi di un banco di
   registri da 2.048 × 16 bit con 8 porte di scrittura e 16 di lettura sulla VU47P con Vivado (o, se Vivado non c'è
   gratis, Yosys + nextpnr su una FPGA simile, come stima). Piano B: due gruppi da 4 (meno porte per banco), da
   misurare con lo stesso programma (un valore fra i due gruppi è un SEND); piano C: core separati (1,65-1,87×, già
   misurato).
2. **Il calendario dei piani B dentro il compilatore della fase 2** (oggi sono fuori, in questa cartella): serve per
   il programma vero del motore. Il piano B 1 migliora anche il calendario di oggi su qualche chip (Rocket a 6 core da
   3.820 a 3.598 cicli a k 128, Rocket piccolo da 1.617 a 1.586): vale anche senza corsia.
3. **Core separati più vicini al gruppo:** il limite dei separati è 1,61-2,44× allo stesso k (tabella, colonna limite); la strada è
   un'assegnazione dei nodi ai core veloci che tenga insieme le catene (per esempio KaHyPar sul grafo della corsia,
   già nel repo).

## Revisione

Ogni giro: skill gstack `review` completa (full review, tutti gli specialisti), eseguita da un'istanza di Claude
(gli specialisti applicati uno dopo l'altro, perché quell'istanza non ha lo strumento per lanciarne altre; Codex non
c'è; saltati i passi che chiedono un diff o una PR, il log e la telemetria: elenco nei rapporti) + revisore esterno
nuovo, un'altra istanza di Claude con solo i file e la domanda.

**Giro 1** (codice). gstack: 0 critici e 0 alti; 1 MEDIO (`rifai.sh` dava "fine" e uscita 0 anche su una corsa
fallita, provato con un programma finto), 3 BASSI (campo `cammino` del `.json` sbagliato dopo `migliora`: 228 contro
212; errore quando la corsia resta vuota; riga di `tabella.py` tagliata senza `--migliora`), più due frasi dei
docstring. Revisore esterno: **PULITO**; 1 MEDIO: la base "oggi" era il compilatore allo stesso k e senza
spostamento di alberi (sul Rocket piccolo con lo spostamento 1.617 invece di 1.656; PicoRV32 608 a k 8 invece di 658
a k 16), 1 BASSO (lo stesso `cammino`). Correzioni: tutte fatte; in più `oggi_migliore.py` e la parte "migliore di
oggi" di `tabella.py`. Durante le corse ho trovato e corretto io un errore di `affina` (il controllo finale falliva
perché la partenza era rifatta con meno giri di `migliora`: 922 contro 909), poi la fermata di `affina` confrontava
calendari fatti con giri diversi (sul Rocket grande a k 64 il piano B 2 non partiva mai): corretta, e tutte le corse
rifatte con il codice finale.

**Giro 2** (correzioni + piano B 3). Tutti e due **NON PULITO** per lo stesso rilievo **ALTO**, provato: nella parte
"migliore di oggi" le varianti con invio fuso erano divise per oggi con l'ISA di oggi, non per oggi rifatto con
l'invio fuso (PicoRV32: 4,00× invece di 3,58×). gstack anche 2 BASSI: `--da-gruppo` senza le opzioni che gli servono
(errore a fine corsa o piano saltato in silenzio); colonna "VCPL oggi" della riga del piano B 3 diversa dalla base
del guadagno. Correzioni: `oggi_migliore.py` misura anche oggi con il piano B 1, con l'invio fuso e con tutti e due
(sullo stesso grafo del compilatore, con il controllo che ridà il suo VCPL); `migliori()` confronta ogni variante con
oggi sullo stesso hardware; `--da-gruppo` controlla le opzioni; riga del piano B 3 con la sua base.

**Giro 3** (codice, misure e questo documento). Revisore esterno: **PULITO**; ha rifatto le tabelle (identiche) e
una corsa (identica). 3 MEDI: i registri della corsia a gruppo erano scritti "fino a circa 1.400" ma i `.json` dicono
fino a 1.931 (Rocket a 64 core; 1.771 sul Rocket a 6 core); la spiegazione "sul Rocket a 64 core manca il piano B 2"
non regge (sul Rocket a 6 core a Lf 2 il piano B 2 non aggiunge niente); "la previsione si conferma nella forchetta"
non vale sul Rocket a 6 core (2,06× contro il prudente 2,22). 3 BASSI: 11,4% nella corsa `_dagruppo`; 5 eccezioni
all'"uguale o più basso" del fuso; forchetta del §6 punto 1. gstack: 0 critici e 0 alti; gli stessi 2 medi
(registri, piano B 2) e 6 bassi: i tre sopra, "637 cicli di attesa di un posto" (552 sono di un posto, 85 di invii che
possono aspettare la rete), `assert` VCPL ≥ limite solo sul calendario a lista e `tabella.py` che non controllava le
verifiche di oggi rifatto, `oggi_migliore.py` che con `except Exception` avrebbe nascosto un controllo fallito (0 casi
nei dati). Correzioni: tutte. Frasi del §3, §4, §5 e §6 riscritte con i numeri dei `.json`; `assert` VCPL ≥ limite
aggiunti sui piani B 1, 2 e 3 (le corse erano già fatte: una corsa di prova su PicoRV32 con il codice nuovo dà
numeri identici); `tabella.py` controlla anche le verifiche di oggi rifatto e segna nella tabella le corse
`_dagruppo`; `oggi_migliore.py` ferma solo gli errori del compilatore ("k che non sta").

**Giro 4** (correzioni del giro 3). Revisore esterno: **PULITO**; ha rifatto le tabelle (identiche), tre corse
(identiche, anche il piano B 3 con i nuovi `assert`) e i conti del testo; 0 critici, 0 alti, 0 medi, 3 BASSI: nodi
per FPGA 267.184-283.621 (non 268.000-283.000); lo 0,5-8,4% dal limite vale solo per l'ISA (con l'invio fuso fino al
14,0%); la forchetta 1,24-1,78× è con 8 core veloci. gstack: **PULITO**, 0 critici, 0 alti, 0 medi, 4 BASSI: gli
stessi due primi, "637 cicli di attesa" (637 nei core normali, 649 in tutto), arrotondamenti del §5 (3,6% e non 3,5%;
7.044 MiB sono circa 7,4 GB). Correzioni: tutte. In più è finita la corsa lunga del Rocket a 6 core
(`br6_k256_Lf2_s2_lungo`, piano B 1 con 30 giri, 1 ora e 23 minuti dal log): gruppo 1.787 (2,18× allo stesso k, 2,01× contro
il migliore di oggi), separati 1.919 (2,03× e 1,87×). Tabelle rifatte con `tabella.py` e numeri del §4, §5 e §6
aggiornati; in `tabella.py` la riga della corsa lunga ha il suo nome.

**Giro 5** (correzioni del giro 4 e corsa lunga). Revisore esterno: **PULITO**, 0 critici, 0 alti, 0 medi, 2 BASSI;
gstack: **PULITO**, 0 critici, 0 alti, 0 medi, 2 BASSI. Tutti e due hanno rifatto tabelle (identiche), corse brevi
(identiche) e conti. Rilievi: le forchette del §4 punti 2 e 3 e del §6 valgono per l'ISA (con l'invio fuso i minimi
sono 1,60×, 1,41× e 1,53×); il limite 1.437 del §5 è quello del chip (FPGA 4; la FPGA 3 ha 1.414); la corsa lunga
è durata 1 ora e 23 minuti dal log (1 ora e 20 è il tempo del solo calendario). Correzioni: tutte, nel testo.
Rilettura di queste correzioni da un revisore esterno nuovo: **PULITO**, 0 rilievi.

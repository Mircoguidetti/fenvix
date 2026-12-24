# 22. plan-eng-review: memorie da file e memorie più grandi di 64 KiB (24/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 3 medi, 2 bassi. Le date dei tre lavori sono giuste e nessuna data finale si sposta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con una prova:** `calendar.py` e `calendar.awk` sui due elenchi (uguali ai file salvati); le dipendenze cambiate una alla volta; il rifiuto di `legalizza.py`; un prototipo della divisione, fuori dal repo, confrontato nell'interprete della fase 1.
- **Verificato leggendo:** `legalizza.py`, `dividi.py`, `in_fila.py`, `anticipa.py`, `dividi4.py`, `o8.py`, la richiesta (`lavori-lanciabili/CONTROLLO-24-12-memorie.md`) e il vecchio Piano B per O7 (`controllo-piano/CONTROLLO.md` r. 260-263).
- **NON verificato:** la durata vera (nessuno ha ancora fatto il lavoro); la velocità di un chip con memorie divise (serve la divisione fra core con KaHyPar, che in questo ambiente non c'è); la divisione su OpenTitan; il prototipo con 2 FPGA e con immagini.
- **Skill:** `plan-eng-review`. Saltati, come chiesto: avvio, telemetria, domande e voce esterna. Il revisore esterno va lanciato a parte. Nessuna decisione è stata presa al posto di Mirco.

## Risposte
1. **MF senza attese: giusto.** Lavora in copia, in cartelle nuove.
2. **MJ dopo MF, R2 e A3: giusto**, ma mancano H1 e BM (rilievi 1 e 4). Aggiungerli non sposta nessuna data.
3. **BM dopo MF e A3: giusto per il lavoro in copia**, non per i file veri (rilievo 1).
4. **C2 può smettere di aspettare D1: sì.** C2 confronta uscite, registri e memorie a ogni ciclo sul modello, non usa l'host. `$display` non cambia nessun valore (`PIANO-v1-due-lettori.md` r. 272) e `$finish` nel confronto non fa niente (r. 558). D1 aspetta ancora un sì di Mirco: lasciarlo davanti a C2 bloccherebbe C2 senza motivo. Provato: rimettendo D1 non cambia nessuna data.
5. **Sposta date? No.** C2 comincia a 19,3 invece di 20 e finisce sempre il 22/01 (13/02 con intoppi). Lancio 06/03 e 21/04, come prima.
6. **3 giorni, 6 con intoppi: regge, ma 3 è il caso buono.** La stima di prima, per dividere una memoria fra due core, era 3-5 giorni.

## Strade guardate
| Strada | Esito |
| --- | --- |
| Dividere nel FNX-IR, in parti da 16 bit e in blocchi da 32.768 righe | **Consigliata.** Flash da 131.072 × 76 bit: 20 memorie, 20 letture, 20 scritture, 77 istruzioni, accettata da `legalizza.py`. Su 64 × 39 bit divisa in 12: 0 cicli diversi su 1.500, per 3 semi, anche dopo `anticipa.py` |
| Alzare soltanto il limite di `legalizza.py` | **No: errore silenzioso** (rilievo 2) |
| 4 URAM per core | Non basta: 128 KiB per core, la flash ne vuole ancora 10. In più `#base` ha 15 bit (`ISA.md` r. 187), quindi cambia il formato |

I numeri di `opentitan/PIANO.md` tornano: 131.072 × 5 / 32.768 = 20 core; 32.768 × 3 / 32.768 = 3. Valgono dividendo anche in larghezza; per sole righe intere la flash ne vuole 21.

## Rilievi
### 1. MEDIO (confidenza 9/10): 04/01 è la data in copia, non nei file veri
**Prova.** `calendar.txt`: BM finisce il 04/01 (10/01), MJ il 10/01 (21/01). La flash di OpenTitan è grande **e** riempita da un'immagine: prima di MJ i file veri non sanno riempirla. BM e MJ toccano inoltre la stessa catena del compilatore. Con `MJ` dopo `MF R2 A3 BM H1` nessuna data cambia; BM può allora durare fino a 11 giorni senza spostare C2 (a 12 C2 va al 23/01), e il lancio si sposta oltre i 33.

**Testo nuovo**, `works.csv` e `works-late-use.csv`:
```
MJ,2,2,MF R2 A3 BM H1,memories filled from files and memories above 64 KiB: joined to the real files one owner at a time; the translator opens last
BM,3,3,MF A3,memories above 64 KiB split among more cores: built and tested in copies (OpenTitan has 1 MiB of flash and 128 KiB of SRAM)
```
`TABELLA-DI-MARCIA.md`, riga delle memorie grandi, colonna della data: `in copia 04/01, o 10/01; nei file veri con le memorie da file, 10/01 o 21/01`. Fine della riga: `Stimato 3 giorni, 6 con intoppi: può arrivare a 11 senza spostare le altre prove, e la data del lancio si sposta solo oltre i 33 (calendar.py)`.

`PROVA-300-CHIP.md`, riga C2: `memorie riempite da file e memorie più grandi di 64 KiB, tutte e due nei file veri (10/01, o 21/01)`.

`opentitan/PIANO.md`, riga O2: `memorie più grandi di 64 KiB (in copia 04/01, o 10/01; nei file veri 10/01, o 21/01, STIMATO)`.

### 2. MEDIO (9/10): manca la prova che chiude BM, e c'è una scorciatoia che sbaglia in silenzio
**Prova.** `legalizza.py`, `indirizzo`: `a0 = A[0] if dentro is None else ...`, cioè solo i 16 bit bassi. Alzato il limite in una copia, una memoria da 131.072 righe si compila senza avviso, ma l'indirizzo è nelle parole 7 e 8 e `LLD` usa solo la 7: le righe 0 e 65.536 diventano la stessa.

**Testo nuovo**, in fondo alla riga di `TABELLA-DI-MARCIA.md`: `È chiuso quando una memoria da 131.072 × 76 bit con un'immagine è uguale a Verilator dal ciclo 0, con 1 e con 2 FPGA, leggendo e scrivendo ai due lati di ogni confine fra i pezzi. Il limite di legalizza.py resta: alzarlo da solo fa perdere i bit alti dell'indirizzo senza avviso`.

### 3. MEDIO (8/10): l'effetto sulla velocità non è scritto
**Prova.** Una memoria da 4.096 × 76 bit, che sta in un core: 13 istruzioni, 28 con la lettura anticipata. Quella da 131.072 × 76 divisa in 20 pezzi: 77 e 108. Se si divide **prima** delle letture anticipate i registri anticipati sono 20 invece di 1: sono valori che possono dover passare fra FPGA. Dividere **dopo** ne lascia 1, ma tiene tutta la memoria su una FPGA. È una scelta da misurare, non un motivo per cambiare i 3 giorni.

**Testo nuovo**, `TABELLA-DI-MARCIA.md`, stessa riga: `Quanto rallenta il chip non è misurato: il lavoro lo misura, provando la divisione prima e dopo le letture anticipate`.

### 4. BASSO (9/10): MJ non nomina il programma host
**Prova.** Il pezzo 6 dell'innesto è `runtime-host/`, di chi fa H1. Oggi H1 finisce prima (13 contro 14; 16 contro 23), ma il file non lo dice: se H1 tarda, il calendario non se ne accorge. **Testo nuovo:** già nella riga MJ del rilievo 1.

### 5. BASSO (9/10): la stima precedente non è citata
**Prova.** `controllo-piano/CONTROLLO.md` r. 262-263: "una memoria divisa fra due core nel compilatore (oggi non c'è: 3-5 g, STIMATO". **Testo nuovo**, `TABELLA-DI-MARCIA.md`: `Stimato 3 giorni, 6 con intoppi (la stima di prima, per due core, era 3-5)`.

## Rischio e prove
| Che cosa può rompersi | Come si vede |
| --- | --- |
| confine fra due pezzi, indirizzo fuori misura | prova del rilievo 2 |
| immagine data per nome quando la memoria ha 20 pezzi | prova con immagine del rilievo 2; il nome di prima deve valere ancora |
| pezzi che non stanno nei core con memoria | errore già presente in `o8.py` e `dividi4.py`: si ferma |

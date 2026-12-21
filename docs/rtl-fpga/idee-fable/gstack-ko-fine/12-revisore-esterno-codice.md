# Revisore esterno sul codice del knock-out fine (giro 1 del codice), 21/12/2026

Cosa ho controllato: `lab/rtl-fpga/idee-fable/ko_fine.py`, `test_ko_fine.py` e `ko_fine_conto.sh` confrontati con
`PIANO-KO-FINE.md` (passi 2-6 e regole di decisione). Ho letto anche le funzioni di `knockout.py`, `risveglio.py`,
`due_rocket.py`, `base_stesso_compilatore.py` e `fase1/fnxir/interprete.py` che il codice usa. Ho usato i dati della
corsa in `/home/claude/dati`, che era ancora in corso: tracce, `varianti.json`, `varianti/*.fnx` e i file `*-corsa.txt`.
Non ho lanciato corse pesanti e non ho modificato file del repo.

## Comandi eseguiti

- `python -I test_ko_fine.py`: **tutto passato** (exit 0).
- `bash ko_fine_conto.sh /home/claude/dati`: le operazioni senza `const` contate dal testo dei `.fnx` sono **uguali**
  a quelle di `costruisci-corsa.txt` per tutte e 13 le varianti. Esempi: intero 29.399, intero_F2 29.329, Sp 26.741,
  F_provato_F1 26.137, B1_tutto_F2 12.573.
- Script piccolo fuori dal repo (`/tmp/rev12/cono.py`), descritto sotto al punto 3.
- Confronto delle radici di `Sp` con quelle di `Sp_vecchia` in `varianti.json`, descritto sotto al punto 2.

## Cosa torna (verificato)

- `traccia`: usa `it._fn` come `Interprete.valuta`, che è lo stesso codice (`interprete.py` r. 49-56). Prende i
  valori a ogni ciclo da K a N compresi, cioè gli stessi cicli su cui lavora `knockout.confronta`.
- Le costanti di S' (`cost1`) e quelle nuove (`cw`) non si sovrappongono. I candidati escludono S', il banco, le
  `const` e le `memr`.
- Il punto fisso degli ingressi è a posto. Alla fine `rad` è uguale a `rad0` più il bordo della logica tolta.
  Il controllo "tolto solo nella regione" guarda l'insieme finale (r. 252-254). La visita è uguale a quella di
  `knockout.knockout` (r. 255-257). La regola per le `memr` è quella del piano.
- Le 5 istanze svegliate da un solo carico sono giuste: ptw, fpmu, wrapped_error_device, TLBroadcastTracker_1 e
  intsource (controllato da `risveglio.json`).
- Il lascia-uno-fuori impara da 10 carichi e conta le rotture istanza per istanza. C8 è tenuto fuori da `cw`.
- `cmd_conto` dà la base giusta a ogni variante: F2 contro intero_F2, le altre contro intero. Il conto della soglia è
  quello di `base_stesso_compilatore.py`.
- `cmd_compila` prova anche k - 1 quando la variante sta al k più piccolo. Prova (b) del passo 1: intero M1 k = 12
  dà VCPL 3.954 (`compila-corsa.txt`), uguale a `risveglio-base.json`.

## Errori trovati

### 1. MEDIO: una divergenza nei confronti non ferma niente e il conto non la guarda

Il piano (passo 4) dice: "Se C0-C7 divergono: errore e ci si ferma". Dice anche: "Se C8 diverge: si scrive 'non regge
sul carico tenuto fuori'".

Nel codice, `cmd_confronta` (r. 360-375) scrive `primo_diverso` nel JSON e lo stampa, ma non dà nessun errore.
`grep -n "confronti\|raise" ko_fine.py` lo mostra: nessun `raise` legato ai confronti. `cmd_conto` (r. 403-428) non
legge `confronti/*.json`. Quindi se una variante fosse sbagliata, il suo guadagno uscirebbe in `conto.json` come buono.

Oggi non cambia i numeri: i confronti già finiti danno tutti `None` (`confronta-corsa.txt`). Ma il blocco va fatto a
mano, leggendo i 11 file `confronti/*.json` prima di usare `conto.json`.

### 2. BASSO: la regola nuova conta `reset` come ingresso per l'host (+1 bit)

`ingressi_di` (`knockout.py` r. 175-176 e r. 190) non conta gli ingressi della cima, perché l'host li ha già. La
regola nuova invece li conta: in `costruisci_variante` (r. 242-244) manca il filtro su `f.ingressi`.

Prova, dalle radici in `varianti.json`: Sp ha 215 radici, Sp_vecchia 214. L'unica differenza è `%0`, cioè `reset`.
`Sp.fnx` ha in più la riga `out __ingresso_host0 %0`. Per questo Sp ha 1.235 bit per ciclo e Sp_vecchia 1.234, e lo
stesso bit in più c'è in tutte le varianti con la regola nuova.

L'errore va nel verso prudente: un bit e un'uscita in più, quindi il guadagno può solo scendere, di pochissimo.

### 3. BASSO: il controllo del cono di B1 non filtra quasi niente

Il piano chiede: ogni operazione di B1 tolta fuori da S' e W deve stare nel cono di una costante di B1. Il cono però
attraversa i `next` dei registri e le scritture delle memorie (r. 198-208), quindi copre quasi tutto il chip.

Misura con `/tmp/rev12/cono.py`: per B1_provato il cono contiene 34.477 valori su 34.569. Dei valori nati fuori da
S' e W, 28.624 su 28.691 (99,8%) sono nel cono. Quindi il controllo non può fermare quasi nulla.

I numeri non cambiano, ho controllato perché leggendo il codice. Un valore fuori da S' e W può morire solo in tre
casi:

- è a monte di una costante: è giusto toglierlo;
- è letto da S': allora sta in `ingr1` e resta radice;
- era già morto nell'intero: non conta.

Quindi oggi non c'è logica tolta per sbaglio, ma il controllo come è scritto non lo dimostra.

## Note (non sono errori)

- `test_ko_fine.py` non prova `traccia()`. Se `traccia()` sbagliasse, se ne accorgerebbero i confronti sui carichi da
  cui le costanti sono imparate.
- `ko_fine_conto.sh` si ferma con una divisione per zero se la base (intero o intero_F2) non è ancora compilata.
- `Sp_vecchia` non passa nei confronti, ma ha le stesse operazioni di `Sp` (26.741). Le radici cambiano solo per `%0`.

## Verdetto

**PULITO**: zero CRITICI, zero ALTI provati. Restano 1 MEDIO (i confronti non bloccano il conto) e 2 BASSI (reset come
ingresso per l'host, +1 bit; controllo del cono di B1 che non filtra). Nessuno dei tre gonfia il guadagno.

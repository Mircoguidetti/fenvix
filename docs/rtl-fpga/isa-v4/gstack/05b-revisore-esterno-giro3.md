# Revisore esterno, giro 3: contratto ISA v4 (22/12/2026)

**Esito: NON PULITO.** 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO.

Letti: `ISA-v4.md`, `isa-v4.csv`, `lab/rtl-fpga/isa-v4/`, i file di contesto (per intero o nelle parti che servivano). Lavoro in copia in
`/tmp/rev3-esterno`; le prove stanno in `/tmp/rev3-esterno/esp_*.py` (fuori dal repo: spariscono con la macchina, i
passi per rifarle sono scritti qui).

**Indipendenza:** non ho aperto nessun file di `isa-v4/gstack/`; ne ho visto solo i nomi. Un mio `ps` ha stampato per
sbaglio un comando di un altro revisore (un elenco di guasti da provare). Non l'ho usato: i rilievi 1-4 erano già provati.

## Rilievi

### 1. ALTO: il numero di corsa di una FPGA appena caricata non è scritto da nessuna parte; la macchina si blocca

- **Testo.** §5.6: il numero di corsa "lo dà l'host e va sempre avanti, anche dopo un ripristino". §5.1: si confronta per
  differenza modulo 2^16, perché "un lotto è sempre a pochi Vcycle da chi lo riceve". Una FPGA che non è ancora partita
  decide se un lotto è "vecchio" (lo butta) o "della corsa dopo" (aspetta) con il **suo** numero. Ma l'elenco di quello che
  l'host scrive (§6.1) e l'ordine del ripristino (§6.4) hanno j e non hanno il numero di corsa. Su una FPGA nuova o
  ricaricata quel numero può essere lontano da quello dell'host: il lotto buono sembra vecchio, si butta, e chi lo aspetta
  resta fermo per sempre.
- **Prova 1, caso minimo** (`esp_f.py`: 1 FPGA, un `XRCV`, un lotto di ingresso, partenza ritardata fino a 50 cicli):

  | Numero nella FPGA | Prima corsa dell'host | Esito |
  | --- | --- | --- |
  | 0 | 1 o 32.767 | ok |
  | 0 | 32.768 o 40.000 | `macchina bloccata: (('corsa', 0, 0),)` |
  | 10 | 1 (host riavviato, FPGA no) | `macchina bloccata` |
  | 10 | 11 | ok |

- **Prova 2, ripristino di §6.4 in una macchina nuova** (`esp_a.py`: semi 0-59, V = 1 e 2, solo F > 1: 86 programmi, partenze
  sfalsate fino a 300 cicli). Con l'host a 1, 100 o 32.766 corse già fatte: 86 su 86 giusti. Con 32.767, 40.000 o 60.000:
  **0 su 86**, 80 bloccati e 6 con un lotto "fuori ordine". Scrivendo il numero dell'host in ogni FPGA prima di partire: 86 su 86
  in tutti i casi.
- **Perché le prove del repo non lo vedono:** `prove_v4.py` r. 48-50 mette a mano il numero in ogni FPGA
  (`g.corsa_n = m.corsa_n`). È proprio il passo che manca nel contratto.
- **Quanto è lontano:** servono 32.768 corse, ma con un banco che interviene a ogni ciclo una corsa è un Vcycle (§5.5).
  Il caso dell'host riavviato non ha bisogno di tante corse.
- **Correzione proposta:** caricamento e ripristino scrivono in ogni FPGA, prima della prima corsa, l'ultimo numero di
  corsa usato dall'host; aggiungerlo a §6.1, §6.4 e §5.6. Nelle prove, farlo con un comando dell'host e non a mano, più un
  guasto che lo toglie.

### 2. MEDIO: il caricamento di un programma nuovo non dice di rimettere j = 0; lo stato esce sbagliato senza errore

- **Testo.** §2.1: j "continua fra una corsa e l'altra". §5.6 parla di "caricare un programma nuovo" e chiede solo il
  trasporto vuoto. §6.4 scrive j, ma solo nel ripristino. Che i valori iniziali siano S(0), quindi nella copia di j = 0, si
  ricava solo da una parentesi di §8 ("valore di S(0)").
- **Prova** (`esp_e.py`: 118 programmi, semi 0-59, 3 Vcycle, macchina appena caricata con il j lasciato dal programma
  prima). Con j = 0: 118 giusti. Con j = 1: **57 su 118 con lo stato diverso dall'RTL, nessun errore del modello**.
- **Voto:** MEDIO e non ALTO perché §8 lo fa capire.
- **Correzione proposta:** un punto "Caricamento" in §6: programma, tabella, costanti, registri, cassetta, memorie a 0,
  j = 0 e il numero di corsa del rilievo 1.

### 3. MEDIO: un posto di stato doppio va scritto a ogni Vcycle, ma il contratto non lo dice e il modello non lo controlla

- **Testo.** §2.4 mette S(k) nel fisico b + (k mod 2). Quindi un registro RTL che non cambia, se è in un posto doppio, va
  riscritto a ogni Vcycle; in un posto singolo no. La regola non c'è. In più `modello_v4.py` dice in testa "Ogni regola
  stretta violata è un `ErroreV4`", con la sola eccezione della `LUT`.
- **Prova** (`esp_b.py`): registro `q` nel posto doppio 10, valore iniziale 5, nessuna istruzione che lo scrive. Il modello
  accetta il programma e, dopo 0, 1, 2, 3 e 4 Vcycle, `q` vale **5, 0, 5, 0, 5**, con V = 1 e con V = 2. L'RTL dà sempre 5.
- **Causa nel modello:** in `_esegui`, `fisso` è vero per ogni posto di stato non scritto, anche doppio.
- **Voto:** MEDIO perché il compilatore di oggi emette una scrittura per ogni parola di stato (`calendario.py`, nodo `scrivi`):
  il caso nasce solo se quello nuovo la toglie.
- **Correzione proposta:** scrivere la regola in §2.4 (ogni posto doppio di stato o di uscita si scrive a ogni Vcycle) e
  aggiungere il controllo statico, con la sua prova.

### 4. BASSO: due numeri MISURATI in cima sono sbagliati

- **Testo.** "856 programmi a caso (399 con un Vcycle in volo, 457 con due...)" e "Tutti i 457 programmi con due Vcycle
  hanno istruzioni nei due stadi".
- **Prova** (`esp_d.py`, conta le compilazioni di `prova_rete` e `prova_caso`): V = 1 sono **398**, V = 2 sono **458**; con
  istruzioni nei due stadi 457, cioè **uno non le ha**. I 4 non compilati sono i semi 2 e 331, ognuno con V = 1 e V = 2,
  come dice il testo stesso più sotto: 400 − 2 = 398 e 460 − 2 = 458.

### 5. BASSO: il risultato "84 controlli tolti, 77 visti" non ha un'uscita salvata

- Il testo dice "uscite in `risultati/`", ma `risultati/guasti.txt` finisce con "guasti delle regole: 72 presi su 72":
  `grep -rn "controlli tolti\|non visto" risultati` non trova niente. C'è solo la metà `--parte regole`.
- **Il numero è vero:** l'ho rifatto, 84 controlli, 7 non visti (r. 333, 335, 412, 482, 515, 528, 620 del modello). Manca solo il file.

## Cosa ho controllato e torna

- `prove_v4.py` rifatto: stesse righe di `risultati/prove.txt`, 50 s.
- In più, 140 programmi con semi nuovi (2000-2069, V = 1 e 2), letture anticipate, coda per mittente, ritardi fino a 200 cicli,
  partenze sfalsate fino a 500, 8 corse l'uno con veleno fra una e l'altra: registri e uscite uguali all'interprete.
- Regole contro i blocchi (§5.1, §5.4, §5.5), apertura dei lotti, pausa di hmax, copie dei posti doppi, due posti per la
  fermata: rifatte a mano, nessun controesempio oltre al rilievo 1.
- Codifica: `LUT` usa 64 bit su 64; `u` nel bit 0 e nel 15 di `LLD` non tocca altri campi; codice 25 libero nella v2.
- Conti: `conti_v4.py` e `conti_v4.awk` uguali fra loro e a `risultati/conti.txt`. La FPGA 1 è davvero quella che riceve più
  parole (2.666) nella matrice di A2. VCPL e t_x come in `RISULTATI-A2.md`. Totali di §10: 13 e 6 giorni.
- Righe citate di `PIANO-v4.md` (296-297, 302, 406, 409, 585, 759) e `CONTROLLO.md` §N1: dicono quello che il testo riporta.
- Lotus: il PDF citato dice "two versions, for even and odd cycles" (letto con uno strumento che riassume la pagina).
- `derivati` (§6.3, §8) è coerente con `anticipa.py`: valore iniziale 0, 0 fuori dalla profondità, catene in ordine.

## Cosa NON ho verificato

- Che Manticore fermi tutto il clock (§5.3): la pagina di arXiv ha solo il sommario, che non ne parla, e il PDF è
  bloccato dalla rete di questa macchina (403).
- I 72 guasti delle regole: ho letto l'uscita salvata, non li ho rifatti.
- RTL, sintesi e chip veri: non ci sono, e il contratto lo dichiara.
- Il conto dei controlli tolti è durato 3 min 44 s con 2 processi, più dei "due minuti" chiesti.

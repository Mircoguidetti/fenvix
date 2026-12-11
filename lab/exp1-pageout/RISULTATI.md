# Esperimento 1: Linux comprime davvero la memoria di ZGC?

11 dicembre 2026. Richiesto dal revisore esterno come primo traguardo, prima di modificare il garbage collector.

## Domanda

Una JVM **normale**, senza modifiche (OpenJDK 21.0.13, ZGC generazionale), tiene in memoria circa 3 GB di dati vivi. Un programma esterno chiede a Linux di espellere le pagine dell'heap (`process_madvise(MADV_PAGEOUT)`) verso zram (lz4).
- Le pagine finiscono davvero compresse?
- Quanta **DRAM fisica netta** si libera, contando la memoria della JVM e quella usata da zram?

## Come

- **Dati:** 12 milioni di record (payload da 120 a 319 byte), circa 3,2 GB di heap vivo. Il 10% dei record è "caldo" e viene letto di continuo, il resto mai.
- **Tre tipi di dati:**
  - `random`: incomprimibili;
  - `text`: record testuali simili a metadati di file (percorsi, utenti, date, numeri casuali). Sono sintetici, ma non banali;
  - `zeros`: quasi tutti zeri, come nelle vecchie prove sbagliate.
- **Due disposizioni:**
  - `mixed`: i record caldi sono sparsi tra i freddi, come in una JVM normale;
  - `segregated`: i record caldi sono contigui, il che emula la separazione che farebbe il prodotto. Qui la classificazione è nota in anticipo.
- **Fasi:**
  - **A:** caricato;
  - **B:** subito dopo l'espulsione;
  - **C:** dopo 20 s di letture solo sui record caldi;
  - **D:** dopo un ciclo completo del garbage collector (`jcmd GC.run`).
- **DRAM netta** = RSS della JVM (anonima + heap condiviso) + `mem_used_total` di zram. Controllata anche con la variazione della memoria usata da tutto il sistema.
- **Niente spazio libero nell'heap:** con `-Xms256m -XX:ZUncommitDelay=1` ZGC restituisce le pagine libere prima della misura, quindi in zram finisce solo memoria in uso.
- **Codice:** `PageoutLab.java`, `pageout.c`, `run_exp1.py`. Dati grezzi in `results/`.
- **Macchina:** 4 CPU, 16 GB, kernel 6.18. Ogni configurazione è stata eseguita **una volta sola**.

## Risultati: DRAM fisica netta (MB)

| Dati | Disposizione | A caricato | B dopo espulsione | C solo letture calde | D dopo GC completo |
|---|---|---|---|---|---|
| random | mescolati | 3.459 | 3.307 | 3.998 (+16%) | 3.459 (0%) |
| random | separati | 3.495 | 3.343 | 3.359 (−4%) | 3.495 (0%) |
| text | mescolati | 3.309 | 1.949 | 4.227 (+28%) | 3.304 (0%) |
| **text** | **separati** | **3.306** | **1.943** | **2.082 (−37%)** | **3.258 (−1%)** |
| zeros | mescolati | 3.525 | 691 | 3.204 (−9%) | 3.524 (0%) |
| zeros | separati | 3.524 | 682 | 967 (−73%) | 3.524 (0%) |

Rapporto di compressione lz4 (dati originali / compressi):
- random circa 1,05;
- text circa 1,95;
- zeros circa 9.

## Cosa dimostra

1. **Linux espelle e comprime la memoria di ZGC.** Tutto l'heap mappato è stato espulso senza errori: 2,9-3,2 GB in 5-13 s, cioè circa 230-650 MB/s su un solo thread. Il memfd condiviso di ZGC non è un ostacolo. Dopo l'espulsione la JVM ha continuato a funzionare e ha completato un ciclo completo del garbage collector.
2. **Con dati comprimibili e caldi separati dai freddi, la DRAM netta scende del 37%** (text, fase C), senza che il garbage collector lavori.
3. **Con dati incomprimibili il risparmio è nullo (−4%).** zram non basta: per questi dati serve NVMe.
4. **Senza separazione non si risparmia, anzi si spende di più (+16% / +28%).** Basta leggere il 10% dei record, sparsi in quasi tutte le pagine, per riportare in RAM l'80% dell'heap. In più zram non restituisce subito la memoria delle pagine tornate in RAM.
5. **Il garbage collector normale annulla tutto (fase D: 0%).** Durante la marcatura ZGC legge l'intestazione di ogni oggetto vivo (`zMark.cpp:447` e `454`) e riporta in RAM tutte le pagine. È la prova misurata che la modifica al garbage collector serve: le pagine fredde chiuse non devono essere percorse.
6. **I vecchi dati a zeri gonfiavano il risparmio di circa 2 volte** (−73% contro −37% con text).
7. **Leggere i dati caldi è più veloce se sono separati:** 116-143 milioni di letture in 20 s contro 80-87 milioni con i dati mescolati. Una parte della differenza viene dalle pagine riportate in RAM durante la prova.

## Cosa non dimostra

- **Il prodotto.** La separazione è stata fatta "a mano", con la classificazione nota, e il garbage collector non è stato modificato.
- **Dati reali.** "text" è sintetico. Il rapporto di compressione dei dati veri, per esempio i metadati della NameNode, va misurato.
- **Ritardi.** Non sono stati misurati i tempi delle singole richieste, ma solo il numero di letture.
- **Ripetibilità.** Ogni configurazione è stata eseguita una volta sola.
- **Memoria di zram.** zram tiene occupata la memoria delle pagine tornate in RAM finché non la compatta (vedi le righe "mescolati"). In un sistema vero la compattazione va attivata o messa in conto.

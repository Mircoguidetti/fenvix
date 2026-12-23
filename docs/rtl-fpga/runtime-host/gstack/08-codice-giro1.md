# Codice del nucleo, giro 1 (23/12/2026, commit a3f801f5)

Skill gstack `review` (gstack 1.113.3.0, skill 1.0.0) completa, tutti gli specialisti; revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non c'è).
Voti critici / alti / medi / bassi: **gstack 0 / 0 / 2 / 7 PULITO**, **esterno 0 / 0 / 1 / 4 PULITO**. Ci sono medi: corretti, e si rifà il giro.

Sezioni della skill non fatte: 4.8 voce esterna (Codex non c'è, l'ha sostituita il revisore esterno), PR e `git fetch` (niente PR, niente rete), registro e telemetria (sola lettura).

## Rilievi e correzioni
| Chi, voto | Rilievo (provato) | Correzione |
| --- | --- | --- |
| gstack M1 | in "da rimettere" e dopo un'apertura fallita alcune funzioni non erano provate: 5 guasti messi apposta non presi | `sequenze.py` le chiama in "da rimettere"; `prova_programmi` le chiama tutte dopo quattro aperture fallite |
| gstack M2 | "manca un ingresso" provato solo con tutti mancanti: una libreria che ne dimentica uno passava | a caso si danno tutti gli ingressi meno uno e si pretende l'errore con il suo nome |
| esterno M1 | cinque promesse senza una prova: memoria di chi legge già sporca, deposito di una parte di un derivato, cono che legge una parte di un derivato dopo, `derivato` di una parte, `esito` NULL | una prova per ognuna, e i cinque guasti sono in `MIRATI` di `guasti.py` |
| gstack B1, B2 | nome di prova sbagliato dava verde; si poteva provare una libreria vecchia | errore; `prove.py` lancia `make` |
| gstack B3 | nomi tagliati a 100 caratteri nei testi: nel repository ce ne sono da 129 | 300 |
| gstack B4, esterno B2 | una cartella al posto del file dava "memoria finita" | `FNXRT_EFILE`, con la prova |
| gstack B5, esterno B3 | `LEGGIMI.md` rimandava a un file che non c'era | scritto `RISULTATI-runtime.md` |
| gstack B6 | il massimo di parole per chiamata non era scritto per chi fa una strada | `FNX_NEL_GRUPPO` in `fnx_strada.h` |
| gstack B7 | scrittura della fotografia fallita a metà non provata | prova con `/dev/full` |
| esterno B1 | la strada non poteva dire "il programma viola il contratto" | `FNXRT_EPROGRAMMA` ammesso da `programma()` |
| esterno B4 | divisione larghissima in un cono: tempo con il quadrato della larghezza (MISURATO 0,255 s a 65.536 bit) | nodi dei coni fino a 65.536 bit, oltre `FNXRT_ENONADATTO` |
| gstack, osservazione | `json_*` e `sha256_*` senza prefisso nella libreria | tutti i nomi cominciano con `fnx`, e `prova_forma` lo controlla |

## Che cosa hanno provato loro e regge (RIPORTATO dai due rapporti)
- **Il nucleo sopra il modello di riferimento del contratto** (`isa-v4/modello_v4.py`, V = 1, con cassette, lotti e più FPGA), con due programmi scritti separatamente: 2.673 programmi e 19.834 corse
  (gstack), 449 programmi e 11.855 cicli (esterno), 0 differenze. Limite: solo V = 1, parole da 16 bit. I programmi sono in `08-prove/` (`v4vero.py`, `v4vera.py`): servono alla parte rimandata.
- Una macchina e un riferimento dell'esterno, senza `finta.py` (`08-prove/fuzz.py`): 940 sequenze, 0 differenze; più di 2^32 cicli fatti davvero, fermi e a flusso.
- Un controllore dei programmi riscritto da capo dal contratto (`08-prove/parita.py`): 18.000 documenti rotti, 0 giudizi diversi. Altri 36.500 documenti ostili e 3 milioni di testi JSON sotto AddressSanitizer: nessun errore.

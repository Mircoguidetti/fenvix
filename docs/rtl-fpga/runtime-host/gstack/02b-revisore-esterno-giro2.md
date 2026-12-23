# Revisore esterno sul piano ridotto al nucleo, giro 2 (23/12/2026)

**0 critici / 0 alti / 4 medi / 5 bassi. PULITO.** Un'altra istanza di Claude, solo i file e la domanda. Rapporto accorciato da Claude: i rilievi ci sono tutti.

| | Rilievo | Prova | Esito |
| --- | --- | --- | --- |
| M1 | il riporto C (bit 16 della parola di un registro) non è nominato: letto alla lettera, il piano dà un falso errore | `ADD` 65535 + 1: parola della porta 0x10000, valore 0; nei 199 programmi di `genera_v4` il caso non esce mai | corretto, §3 e §6 |
| M2 | un errore del banco su un gruppo chiesto in anticipo rovina una corsa che si ferma prima | N 10.000, stimoli per 1.000 cicli, fermata a 990: stato buono con anticipo 0 e 4, perso con 16 e 64 | corretto, §3 |
| M3 | fotografia con gruppi in coda: non c'è modo di rimetterli | generatore a caso, 3 gruppi in coda: dopo il ripristino i gruppi sono altri, senza errore | corretto, §3: la fotografia porta la coda |
| M4 | "uguali con la strada B" è falso per le uscite della v2 | 2 FPGA: uscita vera 10, 11, 12, letta da fermo 11, 12, 13 | corretto, §1: condizione scritta |
| B1 | rifiuta costanti che non hanno bisogno di larghezza | `ops.py` chiamato senza larghezze | corretto, §5 |
| B2 | `anticipa.py` non dà la lista `derivati` | torna solo i nomi | corretto, §6 |
| B3 | i pezzi non hanno una fonte; i derivati non si confrontano con il riferimento | `impacchetta.py`, `anticipa.py` | corretto, §6 |
| B4 | il file della fotografia non ha l'impronta del suo contenuto | §3 contro §7 | corretto, §3 |
| B5 | eccezioni Python nelle funzioni chiamate dal C | `cb.py` con AddressSanitizer | corretto, §6 |

**Trovato giusto:** contenitore, durate, stima; posti della porta; ordine di depositi e derivati; ripristino; divisione delle corse; le tre domande bastano con V = 1. **Non controllato:** compilatore vero su 2 o più
FPGA (manca `kahypar`), JSON di lr10, tempi di GitHub Actions.

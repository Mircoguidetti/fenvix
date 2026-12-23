# Giro 6, revisore esterno (un'altra istanza di Claude): piano del compilatore v4 (23/12/2026)

Letto: `PIANO-compilatore-v4.md`, i contratti ISA v2 e v4, il codice e i risultati citati. Non letti: `gstack/` e
`lab/rtl-fpga/compilatore-v4/`. Prove in `/tmp/rv-es6` (non nel repository).

**Conto: 0 critici, 0 alti, 1 medio, 1 basso. PULITO (zero critici e alti).**

## MEDIO 1. P5 non guarda il riporto: una catena di somma spezzata fra due core passa senza errori
**Dove.** §4, P5: "ogni registro porta il **nome del valore** che contiene", e l'elenco (1)-(6). Il riporto non c'è, e nemmeno nei guasti
di P6. Ma un registro tiene due cose, V e C (ISA §1), e `SEND` consegna solo V, con C = 0 (ISA §4). Se `ADD` sta nel core 0 e la sua
`ADDC` nel core 1, il registro arrivato ha il nome giusto e il riporto sbagliato.

**Perché conta qui.** Oggi lo evita solo la regola dei gruppi interi (`dividi.py` r. 50-53, `sposta.py`). Il §3.6 fa riscrivere proprio il pezzo che sposta
istruzioni ("spostando insieme chi calcola una parola di stato e chi la legge") e non nomina quella regola.
`calendario.pianifica` accetta una catena spezzata senza errori: fa il `SEND` del riporto come di un valore qualunque.

**Prova** (`riporto.py`, `quanto.py`, `quanto2.py`). Ho scritto un controllo per nomi seguendo il testo di P5, sui programmi v2 di `compila_v2.alloca_v2`.
- Somma a 32 bit, `ADDC` spostata nell'altro core: controllo per nomi **0 errori**; il modello v2 della fase 3 gira senza fermarsi e il registro è
  diverso dall'interprete in 105 cicli su 200 (al primo ciclo 0xb41c0a3f invece di 0xb41d0a3f).
- 40 circuiti a caso di `test_anticipa.circuito` con almeno un riporto, un'istruzione che lo legge mandata in un altro core:

| Chi guarda | Presi su 40 |
| --- | --- |
| controllo per nomi, come nel testo di P5 | **0** |
| esecuzione per 25 cicli contro l'interprete (come P2) | **11** |
| controllo per nomi con la regola del riporto | **40** |

- Controprove: sui 40 programmi sani tutti e due i controlli danno 0 errori; con un operando sbagliato quello di P5 ne prende 40 su 40.
- Hanno un riporto solo 48 circuiti su 300 del generatore (`gen.py`), quindi P2 può vederlo, ma non è una garanzia. P5 è l'unico controllo che
  gira a ogni compilazione.

**Limite della prova.** Il guasto l'ho messo io: non dico che il compilatore lo farà. Parte dei 29 casi non visti eseguendo può essere innocua in quei cicli.

**Correzione.** In P5 (2) aggiungere: "il riporto: chi lo legge (`ADDC`, `SUBB` nel campo `c`, `GETC` in `a`) deve trovare il registro scritto nello stesso core
dall'istruzione che lo fa; `SEND` e `OR x, x` portano il valore ma non il riporto". In P6 il guasto "catena di riporto spezzata fra due core", preso
da P5 da solo. Nel §3.6: "si spostano gruppi interi di `dividi.Grafo`, quelli con una memoria mai".

## BASSO 1. P5 dice "`LLD`/`LST` solo nei core con memoria", non "nel core di quella memoria"
**Prova** (`riporto.py`, caso `memoria`): due memorie nel core 0, la `LLD` della seconda messa nel core 1, N = 1 (tutti i core hanno memoria). La `#base` è
giusta, le `LLD` vengono prima delle `LST`: per il testo di P5 0 errori. Eseguito, il registro è diverso in 185 cicli su 200. È basso perché qui
l'esecuzione lo vede subito.
**Correzione.** In P5 (1): "ogni `LLD` e `LST` nel core che la mappa `memorie` dà a quella memoria"; `#base` si legge insieme al core.

## Controllato e giusto
- **`lista.cpp`:** 250 circuiti a caso, tori 2 × 1, 3 × 2, 4 × 2, 5 × 3 e 12 × 8, L 3 e 14, 23.625 nodi: stessi tempi di `calendario.py`, 0 calendari diversi.
- **KaHyPar con vertici fermi:** 8 casi (tutti fermi, quasi tutti, metà, sbilanciati; 5-400 vertici, k 4 e 96): nessuna fermata, nessun vertice
  fermo spostato.
- **Posti delle memorie:** su 12 × 8 e 18 × 18 con N 4 la forma dà esatti 24 e 81 core; `posti_memoria` con N = 1 dà `KeyError`, come dice il piano. Per
  gli altri N può mancare o avanzare un posto, e `posti_memoria` lo aggiusta già.
- **Regole:** `LLD` prima delle `LST` e `LST` in ordine sono quelle di `calendario.pianifica` e `legalizza`; costanti nella parte della rete permesse (ISA §2.5: l'host scrive
  ovunque); `scrivi_file` controlla il documento e non i tempi; parole tolte e mappa delle copie vanno d'accordo con il modello v2.
- **Tori:** con la regola di oggi k = 96 dà 10 × 10; quelli elencati in P1 sono giusti e 12 × 8 non esce.
- **Numeri ritrovati nei file:** 31.918 e 2.607; 3.601 (e 3.781 = +5 %); 2.570, 2.843 e 2.568 (275 cicli); 645 e 234; 3.713 e 4.031 contro 2.666; 6.196; 5.001-5.072 e
  4.679-4.696; 217 compilazioni; `FnxRocket.scala` r. 71 e l'unica uscita `io_vivo` in `rocket.fnx`; somme della stima 9 + 7,5 = 16,5.
- **Generatore:** 0 circuiti su 300 hanno registri sopra 32 bit: il caso a mano a 3 parole di P2 serve davvero, e c'è.

**Non controllato:** le compilazioni grandi (64 core, lr10) non rifatte, per il limite di 1 minuto e 1 GB; i 341-350 registri di rete citano `gstack/01`, che non
ho letto.

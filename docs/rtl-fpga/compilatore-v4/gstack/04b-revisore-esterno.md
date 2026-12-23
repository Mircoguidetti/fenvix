# Revisore esterno, giro 4, sul piano del compilatore v4 (23/12/2026)

Domanda: se si esegue il piano così com'è, il compilatore è corretto, le prove se ne accorgono se non lo è, fatti e numeri sono veri?
Ho letto il piano, il codice e i risultati citati; non ho letto gli altri file di `gstack/`. Prove mie in `/tmp/rv-es4` (non nel repo).

**Esito: 0 critici / 0 alti / 1 medio / 1 basso. PULITO.**

## MEDIO 1. Il controllo a parte (P5) non guarda i valori di fine Vcycle né l'ordine di `LLD` e `LST`
P5 chiede "il valore giusto in ogni **lettura**: ogni **registro** letto". Restano fuori due cose che danno risultati sbagliati:
- quello che resta nei registri a **fine Vcycle** (padroni, copie, uscite): li legge l'host dalla mappa, non un'istruzione;
- l'**ordine in memoria**: ogni `LLD` prima di ogni `LST` della stessa memoria, e le `LST` nell'ordine del FNX-W. "Letture in volo"
  prende solo la `LLD` che cade entro L cicli dalla `LST`, non quella che viene dopo.

Prova (`p5.py 200`): ho scritto P5 come dice il piano (scritture in volo, effetti entro VCPL, valore giusto in ogni registro letto, in più
`LLD` con `LST` in volo). L'ho passato su 200 circuiti a caso di `test_anticipa.circuito`, F = 1, 1-4 core, L 3 e 14, con un guasto alla
volta in una copia di `calendario.py`; poi ho eseguito i programmi in `modello_rif` contro l'interprete, 40 cicli.

| Guasto nel compilatore | Programmi sbagliati che il modello **non** ferma (uscite o stato diversi) | Di questi, puliti per P5 | Con le due aggiunte |
| --- | --- | --- | --- |
| nessuno | 0 | — (200 puliti) | 200 puliti, nessun falso allarme |
| registro di un'uscita riusato prima della fine | 50 | **50** | 0 |
| `LLD` senza il vincolo "prima della `LST`" | 3 | **3** | 0 |
| due `LST` della stessa memoria senza ordine | 12 | **12** | 0 |

Col primo guasto P5 lascia passare anche 4 programmi che il modello poi ferma con un errore.

Perché medio e non alto: P2, P3, P7 e P8 **eseguono** i programmi, e lì questi guasti si vedono. Ma P5 è l'unica prova che il §3.9 fa girare
a **ogni** compilazione, cioè sui chip che non si eseguono contro l'interprete.

**Correzione:** aggiungere a P5 (1) a fine Vcycle ogni padrone e ogni copia nella FPGA contiene il `next` della sua parola, e ogni uscita il suo
valore; (2) per ogni memoria tutte le `LLD` prima della prima `LST`, e le `LST` nell'ordine del FNX-W. In P6 un guasto per ognuna, che
P5 deve prendere da solo. Provato: circa 15 righe (`p5b.py`), risultati nell'ultima colonna.

## BASSO 1. N è "un parametro", ma `posti_memoria` di O8 è definita solo per 2, 4 e 8
Prova (`var.py`): `o8.posti_memoria(96, 12, 8, N)` dà 48, 24 e 12 core con N 2, 4 e 8; con N 3, 5, 6 e 16 si ferma con `KeyError`
(`o8.py`, `PASSO = {2: 1, 4: 2, 8: 3}`). Il piano dice che manca solo N = 1 (§3.4). Non esce un programma sbagliato, ma un errore di Python.
**Correzione:** scrivere "N 1, 2, 4 o 8, il resto si rifiuta con un messaggio".

## Controllato, e torna
- **Numeri del piano, contro i file:** 3.601 → 3.781 (`periodo-meglio.txt`; 3.601 × 1,05 = 3.781,05); 275 cicli su 2.570 (2.843 e 2.568); al più 645
  e 234 registri (tutti i `*-k331-N4-*.json` di lr10sm); 31.918 e 2.607 a 320 core; 217 compilazioni; 5.001-5.072 e 4.679-4.696; 3.713-4.031
  (`rtl-a*-X2666.txt`: 4.031, 3.889, 3.713) e 6.196 con X = 4.000; mezza giornata contro 18 g; somme 9 + 7,5 = 16,5 e 13-14 g.
- **Fatti sul codice:** `vivo` costante unica uscita (`FnxRocket.scala` r. 71, e nel FNX-IR del 64 core una sola riga `out`); k = 96 dà 10 × 10 con 4
  posti vuoti; 18 × 18 e 12 × 8 con N 4 danno 81 e 24 core con memoria, senza ripieghi; O8 si ferma su una memoria senza `LLD` né `LST`;
  `scrivi_file` non guarda i tempi; `registri.ripara` guarda un totale solo; `togli_non_lette` accorcia la lista e `unisci` numera per posizione.
- **Divisione in due passi su circuiti piccoli:** 152 circuiti, F 2-4, k 2, 4, 6 (456 corse), con la regola dei casi piccoli del piano: KaHyPar non si
  ferma mai e i vertici fermi restano fermi, anche quando sono tutti urgenti.
- **Il generatore copre le parole tolte:** su 699 circuiti (F 2-4) 55 hanno parole `x:` non lette e in 7 casi manca quella bassa ed è letta quella
  alta, il caso del guasto "numero dalla posizione". Registri da 3 parole non ne fa (0 su 1.000): il caso a mano del piano serve davvero.
- **Stato morto:** 52 circuiti su 1.000 non hanno stato vivo e saranno rifiutati: ne restano abbastanza, basta generarne di più.
- **Costanti nella parte della rete:** permesso da ISA v2 (§2 punto 5: l'host scrive ovunque), dalla porta del core (`CL.md` §1) e da ISA v4 §2.5.
- **Scelta FPGA per FPGA ottima con lo scambio a fine Vcycle:** vero, il VCPL di una FPGA non dipende dalle altre una volta fissate le caselle.

## Non verificato
- Che P7 stia sotto 3.781 con N 4, toro 12 × 8 e i due tetti: servono compilazioni oltre 1 minuto e 2 GB. È quello che P7 deve misurare.
- I rilievi dei giri prima citati dal piano (341-350 registri, 8 programmi su 400): stanno in `gstack/`, che non dovevo leggere.

# plan-eng-review: `PIANO-misura.md` (sovrapposizione, S3 Parte 0 e 1), 16/12/2026

Skill: gstack `plan-eng-review` 1.111.7.0 (commit `c2a5f2a`), avvio 13:59 UTC (`gstack-skill-start`, SESSION_ID
407-1797428753). Bersaglio: piano scritto (scelta B del menu, nominato dal sì di Mirko). Sezioni seguite a mano come
nei rapporti precedenti; punti di approvazione: raccomandazione scelta, "deciso da Claude, da rivedere".

## Scope Challenge

- **Cosa esiste già.** Coni chiusi e padroni: `copia_d.Pozzi`, `copia_d.Schema`, `copia_d.dividi_m2`; ribilanciamento:
  `ribilancia_d.py`; circuito: `prova_divisore.circuito`; cammino critico compilato: `fase2/risultati/m-gen.txt`.
  Il programma nuovo importa questi, non li cambia.
- **Minimo che risponde.** Un solo programma (`ricorrenze.py`) più le prove. Niente compilatore modulare.
- **Complessità.** 1 file nuovo di codice, 1 file di prove, 1 rapporto. Sotto la soglia: niente riduzione.
- **Ricerca.** Ciclo di media massima: algoritmo di Karp (1978), esatto, O(V·E); alternativa Howard (più veloce in pratica,
  esatto anch'esso; scelto Karp per la semplicità della prova); ricerca binaria con Bellman-Ford come secondo modo. Scelta: Karp + binaria [Layer 1].

## 1. Architettura

```
 FIRRTL gen-default-prova2 ──> circuito() ──> Pozzi (coni)
                                   │
          dividi_m2 + ribilancia ──┴─> padroni (Parte 0: controlli 18,6% / 1,178 / 17.885)
                                   │
              cammini più lunghi d(u,v) ──> G (nodi: registri e memorie; archi con d e "attraversa")
                                   │
            per L, δ: pesi ──> SCC ──> Karp  ┐
                                   └──> binaria + Bellman-Ford ┘ devono coincidere ──> P_min, velocità
```

**Due forme.** (A) RecMII su G (limite basso dello schedule modulare). (B) simulare nel tempo due cicli sovrapposti
con uno schedule a lista su 8 FPGA e core. B dà un numero "raggiungibile" ma dipende da euristiche e da quanti core:
è lavoro da compilatore. Scelta A (deciso da Claude, da rivedere): risponde alla domanda di Fable, costa poco, e il
rapporto dichiara che è un limite basso. B resta come seguito, se A dice che vale la pena.

Bandiere: nessuna (un modulo solo, importa i coni da un posto solo; d e "attraversa" calcolati in un punto solo).

**Errori che il piano deve gestire (trovati qui, aggiunti):**
- **E1.** Ingressi del modulo nel cono: non sono stato, non fanno archi. Il programma li salta e lo conta.
- **E2.** Registro che legge se stesso (anello di un arco): RecMII ≥ d(u,u)·δ, senza L. Va tenuto.
- **E3.** Memoria con più scritture: d verso la memoria = massimo sulle terne.
- **E4.** Componente senza cicli (registro di sola uscita): non entra in RecMII.
- **E5.** Precisione: tempi in frazioni esatte o interi (δ in picosecondi), per non dipendere dagli arrotondamenti nel
  confronto fra i due modi.

## 2. Qualità del codice

Riuso di `copia_d` senza copiarne la logica. `ribilancia_d.py` non espone i padroni: la ricerca è un ciclo dentro
`main()`. Si estrae quel ciclo in una funzione `ribilancia(...)` che `main()` chiama (stesso comportamento), e la
Parte 0 rilancia `ribilancia_d.py` per provare che i numeri non cambiano (revisore giro 2, B2).

## 3. Prove (da scrivere prima del codice)

| prova | cosa prende |
|---|---|
| grafo a mano 1: due registri su due FPGA, d noti | RecMII = (d1+d2)·δ/2 + L |
| grafo a mano 2: anello di un arco più un ciclo lungo | il massimo è quello giusto, non il primo trovato |
| PicoRV32 in 2 pezzi, sottografo ≤ 12 nodi, enumerazione di tutti i cicli semplici | Karp = binaria = enumerazione |
| d(u,v) in due modi: in avanti da u e all'indietro da v | stessi valori su PicoRV32 |
| guasto: un attraversamento tolto | il risultato deve cambiare (la prova se ne accorge) |
| Parte 0 | 18,6%, 1,178, 5.085-5.090, 17.885 |

## 4. Prestazioni

Nodi circa 2.000 (1.917 registri e 87 memorie su Rocket grande, MISURATO in `conti_velocita.py`). Archi non noti:
fino a qualche centinaio di migliaia (STIMATO). Karp in numpy: V iterazioni su vettori lunghi E, circa 10⁹ operazioni
semplici per combinazione nel caso peggiore: secondi. Cammini d: una visita in avanti per registro, circa 2.000 × 5.000
nodi (STIMATO): sotto il minuto. Memoria: matrice di Karp V × V di interi a 64 bit = 32 MB. Va bene.

## Rilievi del revisore interno sul piano

- **R1 (MEDIO).** Il "controllo a mano" dice già che a 10 µs lo scambio si nasconde nel modello: il programma conferma o
  smentisce, ma la domanda vera diventa "per quale δ e quale L smette". Il rapporto deve dare la soglia: δ massimo per
  L = 10 e L massimo per δ misurato. **Aggiunto al piano.**
- **R2 (MEDIO).** P_min è un limite basso: il rapporto non deve presentare 4,30× come risultato, ma come tetto del
  modello, con l'elenco di cosa manca (schedule modulare vero, doppia copia dello stato). **Già nel piano, da tenere.**
- **R3 (BASSO).** δ dal cammino del chip intero: in D il cono chiuso di un elemento è lo stesso, quindi il cammino
  più lungo è lo stesso (correzione del revisore, B4). **Scritto.**

REALITY: premise-table pass premesse dal rapporto con file docs/rtl-fpga/sovrapposizione/PIANO-misura.md:12
REALITY: already-done pass nessuna misura di RecMII nel repo (grep "RecMII", "ricorrenz") docs/rtl-fpga/sovrapposizione/PIANO-misura.md:1
REALITY: surface-check pass comandi e file citati esistono lab/rtl-fpga/esecuzione-selettiva/copia_d.py:16
REALITY: binding-decisions pass sì di Mirko solo alla Parte 1; Parte 2 ferma docs/rtl-fpga/sovrapposizione/PIANO-misura.md:62
REALITY: numbers pass 125 istruzioni, 14 cicli, 25,06 µs con file lab/rtl-fpga/fase2/risultati/m-gen.txt:39
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/sovrapposizione/PIANO-misura.md:1
REALITY: pr-count pass nessuna PR, push sul ramo claude/agenti docs/rtl-fpga/sovrapposizione/PIANO-misura.md:3

## Revisore esterno

- **Giro 1: PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI). M1: δ tarato sul FNX-IR non bilanciato sbaglia i
  cammini fino a 3 volte: ora d si misura sul FNX-W bilanciato con δ = 29,47 ns, corretto nel piano. B1: 9,27 kHz da
  Parendi tab. 3, non da `tetti_fase2.py` (corretto nel piano; lo stesso errore in `conti_velocita.py` r. 14 resta,
  fuori da questo lavoro). B2: senza LUT scritto come scelta prudente. B3: due ipotesi aggiunte a "Cosa NON misura".
  B4: ragionamento di R3 corretto. Le correzioni passano a un revisore nuovo.
- **Giro 2: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI, 3 BASSI). Il revisore ha provato su PicoRV32 che gli archi fra stati
  del FNX-IR e del FNX-W bilanciato coincidono (3.468 e 3.468). BASSI: unità di d (FNX-W) corretta; padroni da
  `ribilancia_d.py` con una funzione estratta; Howard è esatto (motivazione corretta). Queste tre correzioni di testo si
  rileggono insieme alla review del codice.

# gstack `plan-eng-review` sul piano 3 (28/12/2026)

gstack 1.116.0.0, commit `0c2737435`, clonato in `~/.claude/skills/gstack`, non modificato. Avviata con `gstack-skill-start` (sessione 21250-1798455912-f044caf3). Oggetto: `../PIANO-3.md`. Le scelte sono "decise da Claude, da rivedere".

## Passo 0: la portata
**Che cosa c'è già:** i bit e il significato del passo (`rich_isa.py`), le prove con le parole nuove (`rich_circuits.py`), il confronto a ogni ciclo con il core di prima (`core_beside.py`), i conti dello spazio (`rich-instructions/space.py`). Il piano li riusa: di nuovo servono solo due programmi piccoli che puntano le prove ai file veri, e il banco del passo della FPGA.
**Complessità:** 2 file di circuito per il passo, 1 per il reset, 1 per `lv`; le liste seguono. Le classi nuove sono 0. Portata accettata com'è.
REALITY: premise-table pass 9 affermazioni, unverified=1 (che la bozza calcoli giusto: è lo scopo della prova 3) PIANO-3.md §2
REALITY: already-done pass nessun commit sul passo in `core-v4/rtl` dopo `5de344257`
REALITY: surface-check pass `rich_circuits.py --count --faults --only`, `core_beside.py --stages`, `space.py --lr10` esistono
REALITY: binding-decisions pass niente su `claude/agenti`, 4 macchine, nessuna sintesi: sono nel piano §5
REALITY: numbers pass 2.064 e 1.856 [measured: results/lr10-model.txt], 204 e 227 MHz [calcolo], LUT [estimated: Yosys]
REALITY: deferred-asks pass il foglio dell'incarico chiede circuito, prove, spazio, percorso, `lv`, lr10: tutti nel piano
REALITY: pr-count n/a nessuna pull request

## 1. Architettura
- `[CRITICAL] (confidence: 9/10) core-v4/rtl/fnx4_core.sv — q_high <= h_off[17];` Nella bozza questo registro e `high` esistono anche con 3 e 4 stadi: una lettura del programma con il bit 17 acceso darebbe 0 e non la parola. Il core a 3 e 4 stadi non sarebbe più quello di prima. **Accettato, corretto:** tutti e due legati a `SPLIT`; lo prova `same_core.py`.
- `[CRITICAL] (confidence: 8/10) core-v4/rtl/fnx4_core.sv — if (h_v) high <= ...` I bit alti aspettano la metà bassa della parola. Se un caricamento si rompe fra le due, restano lì: il reset non li tocca, perché il core non ha il reset. Il caricamento dopo, di un programma di oggi, comincia proprio dal programma (`carica4.py:305`, prima scrittura di ogni core) e la sua prima parola prenderebbe i bit alti di un altro programma. Valori sbagliati, nessun errore. L'host parte sempre da un reset (`host-v4/src/backend.c`), quindi basta che il reset li azzeri. **Accettato:** durante il reset la macchina manda a ogni core una lettura, che azzera `high` e non scrive niente. Nessun registro in più. Prova apposta e guasto apposta.
- `[INFORMATIONAL] (confidence: 9/10) lane-circuit/rtl/fnx5_lane.sv — localparam int K = LF - 3;` Con `LF` = 3 non ci sono stadi. Il file diceva già "almeno 4", ma niente lo controllava. **Accettato:** un `$fatal`, come nel core.
- **Due forme prima di una:** il piano non aggiunge moduli. Per i bit alti le due forme sono: metà alta prima, con un registro (scelta), oppure un indirizzo per ogni metà come nella corsia. La seconda cambia gli indirizzi dei programmi di oggi. Resta la prima.

```
host 64 bit ──> bit 17 acceso: high (8 bit) ─┐
            └─> bit 17 spento: {high, 64} ───┴─> URAM 72 ─> coda ─> testa ─┬─> indirizzi ─> registri ─┐ t+1
                                                                           └─> quale, rot, maschera ──┴─> passo ─> v0..v3 ─> ALU t+2
```

## 2. Qualità del codice
- `[INFORMATIONAL] (confidence: 9/10) clock-250/space_step.py` I pezzi già misurati si tengono da parte con l'impronta dei file: una misura non si rifà. Nessun rilievo.
- `[INFORMATIONAL] (confidence: 8/10) lane-circuit/faults5.py:'fields: ADDC without c'` cerca righe che la bozza cambia (`5'd3, 5'd5, 5'd20: fields`, `a1[s]`, `opnd[s*4+3]`, `v1[s] &&`). Il piano lo dice già al punto 8, ma tardi: **accettato, spostato prima delle prove dei guasti.** Nessun guasto si toglie.

## 3. Prove
```
CORE   parola di oggi, 5-14 stadi ........ core_beside.py [★★★]     3-4 stadi ........ same_core.py [★★★]
       passo su a, b, c, bit del MUX ..... rich_circuits.py [★★★]   guasti ............ [GAP] righe da riscrivere
       bit alti dopo un reset ............ [GAP] prova nuova        rilettura dei bit alti dall'host .. [GAP] prova nuova
CORSIA parole con e senza passo .......... rich_circuits.py, prove5.py [★★★]
       LF 4, 5, 6 ........................ prove5.CONF [★★★]
PASSO  lv: uguale a ogni ciclo ........... [GAP] banco nuovo, con avvii rotti a metà, agenda da 0, 1, 2 e 256 voci, Q da 1 a 4
lr10   1.856 cicli sul circuito .......... [GAP] [→E2E] prova 5
```
- `[CRITICAL] (confidence: 8/10) PIANO-3.md §4 riga 7` "Fianco a fianco" non dice quali agende. I casi in cui una lettura in anticipo sbaglia sono le agende corte: con 1 voce la voce dopo è lei stessa, con 0 non c'è. **Accettato:** casi scritti nel piano.
- `[INFORMATIONAL] (confidence: 7/10) PIANO-3.md §4 riga 5` Il programma con le istruzioni nuove non è salvato nel repository: va compilato (circa 67 minuti, 8 GB). Accettato, si parte appena la porta dello spazio è passata. *Aggiornato dopo:* con uno scambio di 2.600, non di 1.919.

## 4. Velocità
- `[INFORMATIONAL] (confidence: 8/10) PIANO-3.md §1` Con la cassetta nelle LUT il margine sotto il 90% sarà piccolo (circa 1 punto, stima dai pezzi già contati). La forma con la cassetta in Block RAM è a 90,0% di Block RAM. **Accettato:** nel risultato si scrivono tutte e due, senza chiamarle "comode".

## Modi di rompersi
| Dove | Come | Si vede? |
| --- | --- | --- |
| caricamento interrotto fra le due metà | la parola dopo prende bit alti non suoi | prova nuova |
| programma con il passo su un core a 3-4 stadi | il circuito ignora i bit alti, valori sbagliati | il modello e il compilatore rifiutano meno di 4; **a 4 no.** Il caricatore nuovo dovrà chiedere almeno 5: scritto nel piano §2 |
| agenda letta in anticipo con 1 voce | la stessa voce passa due volte | banco nuovo |

## Compiti
- [ ] **T1 (P1)** core: `high` e `q_high` legati a `SPLIT`. Verifica: `same_core.py`
- [ ] **T2 (P1)** macchina: il reset azzera i bit alti. Verifica: prova e guasto nuovi
- [ ] **T3 (P1)** liste dei guasti riscritte prima di usarle. Verifica: `fault_texts.py`
- [ ] **T4 (P2)** corsia: `LF` minimo controllato
- [ ] **T5 (P1)** banco del passo con le agende corte

**Fuori portata:** caricatore dell'host, sintesi, secondo clock. **TODOS.md:** nessuno. **Lavoro in parallelo:** passo e `lv` toccano file diversi, ma le prove lunghe sono le stesse: in fila.
**Riassunto:** 3 rilievi critici sul piano, 5 informativi, tutti accettati; decisioni aperte 0; punti ciechi senza prova né errore dopo le correzioni: 0. Approval readiness: PASS (T1-T5, scelte autonome permesse da CLAUDE.md).
**Voce esterna:** Codex non è installato; altra istanza di Claude, in `07-revisore-esterno-piano-3.md`.

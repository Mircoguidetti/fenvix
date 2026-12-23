# Giro 2, gstack: `plan-eng-review` e `review` completa sulle regole della corsia (C1), 23/12/2026

**Cosa vendiamo e a chi** (`PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

## Voti (critici / alti / medi / bassi)
| Skill | Su cosa | Voti |
| --- | --- | --- |
| `plan-eng-review` | `PIANO.md`, `CORSIA-v4.md` | 0 / 0 / 1 / 3 |
| `review`, tutti gli specialisti | `prova/`, `corsia-v4.csv`, diff dei quattro documenti | 0 / 0 / 1 / 3 |
| **Totale** | | **0 / 0 / 2 / 6** |

**Esito: NON PULITO** per i 2 medi. Le regole reggono: nessuna contraddizione trovata con l'ISA v4 o con `corsia.v`. I medi si chiudono con un registro in più nel §8 e 7 guasti in più in P5.

**Come:** testo delle skill seguito; ruoli degli specialisti fatti da me uno dopo l'altro. Saltati: telemetria, aggiornamenti, scritture fuori dal repo, ricerche sul web, voce esterna (la fa il revisore a parte; non ho letto il suo rapporto). Ai punti di scelta ho preso la raccomandazione: "deciso da Claude, da rivedere".
I miei guasti stanno in una copia in `/tmp`, non salvata; qui sotto c'è come rifarli.

## Medi

### M1. K1 chiede di confrontare le misure con il circuito, ma il §8 non dice dove leggerle (fiducia 8/10)
- `CORSIA-v4.md` r. 133: "le misure sono quelle del circuito costruito". Le misure nuove sono Lf, Sc, Pc, e se la corsia c'è.
- Il §8 fissa tutta la porta dell'host (r. 119-124), ma nessun posto per queste misure. Oggi `fnx4_macchina.sv` r. 219-221 ha i registri 18, 19 e 20: L, NX, NY, W, CP; CN, NLOT, NAG, XF, NRIGHE; NRAC, NCON, P, DT, DP. Nessuna delle nuove, e nel 19 e nel 20 non resta un bit libero.
- Perché conta: `PROGETTO-core-v4.md` r. 123-124 dice che una misura diversa "darebbe valori sbagliati senza nessun errore". Vale uguale per Lf e Sc: con Sc 5 nel circuito e 4 nel programma ogni valore arriva un ciclo dopo.
- **Correzione:** una riga nel §8: registro 21 della macchina, sola lettura: Lf [7:0], Sc [15:8], Pc [31:16]; 0 = nessuna corsia. Nel core di oggi il registro 21 rende già 0 (`default`, r. 222), quindi il caricatore rifiuta da solo un circuito senza corsia. Citarlo in K1 e nella riga C7 del §10.

### M2. P5 non prova metà di alcune regole: si tolgono e tutte le prove passano (fiducia 10/10)
`CORSIA-v4.md` r. 18: "ognuno dei 12 controlli del §9 prende il suo guasto". È vero per numero, non per regola. Ho cambiato `corsia_isa.py` in 41 modi, uno alla volta, e lanciato P1, P2 (3 semi), P4 e P5: 27 visti, **14 non visti**. Due dei 14 non cambiano niente (limite di 72 bit, `rd` < R: li ferma altro). I 12 veri:

| Regola tolta o cambiata | Controllo |
| --- | --- |
| **nessuna seconda scrittura con una in volo** (regola intera), e la stessa sbagliata di un ciclo | K9 |
| **toro e corsia contati insieme** su un core normale; salti del toro a 0; latenza dei core normali Lf invece di L | K8 |
| "**l'ultima** scrittura" del riporto: basta una somma qualsiasi prima | K10 |
| NX · NY ≤ 2.047; Lf ≥ 2; Sc ≥ 1; numero del core nella FPGA | K1 |
| durata del programma di un core normale | K3 |
| `lo` + `w` ≤ 16 | K2 |

- Il guasto di K9 che dovrebbe provare la riscrittura (`prove.py` r. 294) scatta per una **lettura** in volo: senza la regola delle scritture risponde ancora K9.
- K8 "toro e corsia insieme" è una regola nuova di questo contratto, ed è quella che serve alla C7 (c).
- **Il codice è giusto:** con i guasti qui sotto l'originale risponde sempre il numero giusto. Manca solo la prova, e C3 deve portare i controlli "con i loro guasti" (r. 153): erediterebbe il buco.
- **Correzione, provata:** 7 guasti in più in P5 (passa: 38 su 12 controlli) e 10 dei 12 cambi vengono visti:
  - K9: posto 5 con `SET` P(5,0), `NOP 2`, `SET` P(5,0) (distanza 3, uno meno di Lf);
  - K8: nel core 0 al posto di `NOP 30`: `NOP 19`, `SEND` core 1 rd 1.900, `NOP 10` (arriva a 22 + 14 + 1 = 37, come il `SEND` della corsia: 29 + 8);
  - K10: nel core 0 `NOP 1`, `OR` rd 10, `NOP 20`, `ADDC` con c = 10 (il 10 prima era di un `ADD`);
  - K1: NX 64 e NY 32; Lf 1; Sc 0. K3: `NOP 101` in fondo al core 1.
  - Restano due, da aggiungere: un core con numero ≥ NX · NY (K1) e in P1 una `SLICE` con `lo` 8 e `w` 9 (K2; `codifica` la rifiuta già).

## Bassi
| # | Dove | Rilievo e prova | Correzione |
| --- | --- | --- | --- |
| B1 | contratto r. 139, K7 | Verso un core normale si chiede che "il core c'è"; verso la corsia solo `#rd` < 2.048. In un programma con più FPGA una può non avere la corsia (r. 111: "al più una voce per FPGA"): lì un `SEND #(NX·NY)` rispetta K7 alla lettera e non arriva a nessuno | "verso la corsia: la FPGA ha la corsia, `#rd` < 2.048" |
| B2 | contratto §7 e §9 | Le regole del file della corsia non hanno un controllo: `init` senza doppioni e nei 4.096 registri, 32 voci di `tabella`, impronta, parole senza buchi. "Quelli della v4" guardano solo `core` (`modello_v4.py`, `for k in voci`), dove la corsia non c'è (r. 111) | una riga K13 "il file", con i suoi guasti |
| B3 | contratto r. 146 | "li fa tutti su una FPGA" non è vero. Un core con 5.002 parole (tetto 4.096) passa; Pc = 99.999 passa; una `OR` di un core normale che scrive il registro 1.900 passa, e questa regola della v4 non è nell'elenco di quelle non fatte | aggiungere all'elenco: parole dei core normali, parte della rete, misure del circuito |
| B4 | contratto r. 92-93 e §10 (e) | Per i lotti contare s + L è giusto. Per il **riempimento della coda** no: il valore della corsia entra L − Lf = 10 cicli prima. Con `_riempimento` di `carica4.py`, 1.014 `XSEND` e un passo su due: conta 509, veri 514 su 512. Il circuito lo segnala (errore 5), e su lr10 gli `XSEND` sono al più 4: per questo è basso | nella riga (e): "nel conto della coda l'arrivo della corsia va anticipato di L − Lf" |
| B5 | `prove.py` r. 261 | "di cui 2 visibili dalla sola parola" è un numero scritto a mano (`diretti = 2`): nessuna prova lo conta | contarli dal campo (`c` < 2.048 nella corsia, ≥ 1.792 in un core) o togliere la frase |
| B6 | contratto r. 19-20 | 1.751 e 2.181 parole sono giuste (rifatte qui), ma nel repo non c'è il programma che le conta né dove stanno i due calendari: li ho trovati fuori, in `project-files/corsia-lr10/salvati/`. CLAUDE.md chiede un programma salvato | salvare il conto in `prova/` e scrivere il percorso |

## Punti confermati
- **Prove:** P1-P5 rilanciate, 23 s, uscita identica a `risultati.txt`.
- **Contro `corsia.v`:** campi, maschere dei registri, `SET` spezzato in a e b, `#slot` in b e c, `wa` per i `SEND`, banchi, 4 copie, tempi (t + Lf dall'inoltro, arrivo dal ciclo X + 1). P2 copre 23 istruzioni su 23 (tutte tranne `NOP`, almeno 1.100 volte l'una), 9.735 letture a distanza Lf esatta e 6.557 arrivi letti al primo ciclo utile.
- **Contro l'ISA v4:** codici uguali, `SEND` verso NX · NY sta nei suoi 11 bit, 33 = 14 + 14 + 4 + 1, regola dei lotti con s + L, `Rd` e `Rnd` a 0, posti dell'host dentro i 18 bit della porta (al più 65.535).
- **Pausa:** formula uguale al minimo su 1.728 casi (tori da 1 × 1 a 6 × 6; L 3, 5, 14, 20; Lf 2, 4, 6; Sc 1, 4, 5, 12), quindi anche dove conta il termine Lf + Sc − L, che P3 non tocca. I posti dove oggi sta hmax elencati nel §10 ci sono tutti.
- **Riporti:** il compilatore legge riporti solo da somme e sottrazioni (`legalizza.py` r. 246-294): K10 non rifiuta programmi giusti.
- **Calendario** (§10, C2): posti, porte, banchi e un registro per campo ci sono davvero in `calendario_vincolato.py`; un `XSEND` per ciclo e i valori da fuori no, come scritto.
- **Numeri dei due calendari salvati, rifatti:** VCPL 2.027 e 2.541, stato 160 e 223, da fuori 109 e 27, 0 `SEND` da corsia a corsia.
- **Diff dei quattro documenti:** righe aggiunte uguali a quelle tolte (1/1, 18/18, 1/1, 1/1), quindi i numeri di riga non si spostano. Tutte le righe della tabella di `RIMISURA.md` §3 e le due note ci sono, niente altro. Nessun 674, 789, 10.427 o 5.212 rimasto. I valori tornano con `rimisura/frequenza.txt`.
- **Scelte 1-11 del piano:** confermate. I rilievi del giro 1 sono tutti chiusi nel testo.

## Uscite delle skill
**Portata:** accettata com'è. 7 file nuovi e 4 corretti, sopra la soglia di 8: tengo la disposizione, ogni file risponde a una voce di C1 (deciso da Claude, da rivedere).
**Due forme:** contratto a parte, o corsia dentro `ISA-v4.md`. Resta la prima: l'ISA v4 e i suoi programmi non cambiano.

```
core normale --SEND #NX·NY (t+19)--> porta j --> banco j --+--> posti 0-7 --> banco 8+s      host --> registri, programma, tabella
     ^                                                     |        |                              misure Lf, Sc, Pc: ? (M1)
     +------------- SEND #core (t+9) ----------------------+--------+--> XSEND, 1 per ciclo --> raccolta (coda: B4)
```

| Percorso | Prova | Cosa può andare storto | Si vede? |
| --- | --- | --- | --- |
| parola → `corsia.v` | P1, P2 | campo spostato | sì, 7 su 7 |
| corsia → core insieme al toro | nessuna (M2) | due arrivi nello stesso ciclo | solo se C3 copia bene K8 |
| pausa | P3 | pausa corta | sì |
| riporto spezzato | P4 | somma sbagliata | sì; con riscrittura in mezzo no (M2) |
| programma con Sc o Lf diversi dal circuito | nessuna (M1) | valori sbagliati in silenzio | no |

**Specialisti:** prove M2, B5; contratto M1, B1, B2; affidabilità B3, B4; manutenzione B6; velocità, sicurezza, semplificazione, dati, macchine a stati: nessun rilievo (niente rete, segreti, dati da spostare o stati di approvazione). **Prove indebolite nel diff:** nessuna, sono tutte nuove.
**Ordine:** M1, B1, B2, B3, B4 nel contratto; M2, B5, B6 in `prova/`; poi P1-P5 e `risultati.txt` da rifare. In fila, niente da dividere.
**Fuori da questo lavoro:** C2, C3, C7, V = 2, cassetta nella corsia.

## Aperti (già dichiarati nel contratto)
Un programma vero con la corsia; quanto costano i 33 cicli sul VCPL (C5b); la frequenza con gli incroci; la lettura dell'host, che in `corsia.v` non c'è. I ritardi t + 19 e t + 9 fra corsia e core sono una regola, non una misura: il collegamento non è ancora nel Verilog (C7).

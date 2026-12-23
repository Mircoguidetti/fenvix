# Piano della sintesi di prova, giro 1: gstack `plan-eng-review` completa (23/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 3 MEDI, 4 BASSI. Istanza di Claude separata, sul piano `f6c8a211`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il piano contro il codice del core, del ponte e di P10, e alcuni pezzi con Yosys.
- NON verificato: niente con Vivado (qui non c'è).
- **Di questo giro è rimasto l'elenco dei rilievi, non chi dei due revisori ha trovato quale:** la tabella vale per tutti e due (gstack 0/1/3/4, esterno `117` 0/1/3/1).

## Rilievi dei due revisori e cosa si è fatto
| Rilievo | Dopo |
| --- | --- |
| **ALTO, tutti e due:** con l'anello e la porta dell'host fra i pezzi comuni la regola del 95 % può dare 100 % per costruzione | classi prova e host fuori dal conto, più il conto severo (piano §4) |
| il credito delle righe per l'host torna con il numero che la riga porta: il caricatore ci mette quello globale | le prove scrivono il numero locale (§2) |
| la fermata non si può fare a specchio | programmi con una FPGA sola (§3) |
| la soglia delle BRAM scritta era già superata | 90 % delle 1.680 libere (§6) |
| le funzioni C dell'host non bastano per avvio e attesa della v4 | avvio e attesa nuovi nel banco (§3) |
| registri di DP e DT che diventano SRL; `read_verilog` non regge la v4; nomi `FSM_*`; `SENZA_MEM` al contrario di `MEM_MASK` | corretti in §2, §3 e nel codice |

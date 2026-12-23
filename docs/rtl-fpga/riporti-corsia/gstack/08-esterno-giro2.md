# Revisore esterno, giro 2 dei risultati (23/12/2026)

Letti solo i file indicati nella domanda, non la cartella `gstack/`. Prove mie in `/tmp/rip-rev4e`. Nessuna corsa sr1 intera rifatta.

## Rilievi

1. **MEDIO: `RISULTATI.md` §4, "Non serve contare prima gli altri chip: contare vuol dire rifare la corsa intera, quindi costa uguale". È falso.**
   Il §1 dello stesso file dice che i riporti si spezzano "già nel primo insieme". Per contarli lì bastano la compilazione, `insieme_veloce` e `divisione_con_corsia`, senza `migliora` né `affina`. Prova (`lista.py`, `lista2.py`):
   - Rocket piccolo Lf 4: 6 su 108, lo stesso conto del calendario finale, in **30 secondi** (la corsa: circa 6 minuti).
   - **Rocket grande k 128: 13 su 299 spezzati**, sia con Lf 4 (74 s) sia con Lf 2 (55 s); con `con_catene` 0 a gruppo, 4 a core separati.
   - Rocket a 6 core Lf 4: 0 su 2.118 nel primo insieme (8 minuti contro 21).
   Quindi anche i numeri a gruppo del Rocket grande k 128 a lista e B 1 sono colpiti, e oggi il documento li mette fra i "non contati". Sul B 2 non è provato: `affina` aggiunge istruzioni e in teoria può chiudere una catena; per lo stesso motivo lo 0
   del 6 core vale per la lista e il B 1, non per il B 2.
   *Correzione:* togliere la frase; scrivere il conto sul primo insieme (Rocket grande colpito, 6 core 0 nel primo insieme) e aggiornare "NON verificato" e §2.
2. **MEDIO: `RISULTATI.md` §4, "I due chip Rocket più grandi si rifanno come in `lab/rtl-fpga/corsia-calendario/README.md`". Così la rimisura non parte.**
   Quel README usa il convertitore di oggi. Prova: `prepara_rocket.sh BigRocket1CoreBusConfig` con i file di HEAD → "ERRORE: costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator ... head_combMem.Memory", nessun `.fnx`.
   Con i file del commit 670f5008 funziona e dà le impronte pubblicate: Rocket grande `7063d8547a2fc822`, 6 core `8a42bc609cba2f08`.
   *Correzione:* rimandare alla ricetta di `riporti-corsia/README.md` (`git archive 670f5008`), con BigRocket1CoreBusConfig → `/tmp/br1` e BigRocket3x3CoreMeshConfig → `/tmp/br6`, e le due impronte.
3. **BASSO: §2, "Il solo dato vicino è di lr10".** Ce n'è uno più vicino, in pochi secondi: PicoRV32 k 4 a gruppo con `con_catene` ridà 226 / 226 / 226 (`isa` e `fuso`; pubblicati 227 / 226 / 226 e 226 / 226 / 226); con i banchi 236 contro 235, 0 legami spezzati.
   *Correzione:* aggiungerlo, senza estenderlo al Rocket.
4. **BASSO: `corsia-lr10/RISULTATI.md` §6, nota.** "(Rocket piccolo sì, PicoRV32 k 16 no)" tace che PicoRV32 k 4 è colpito (1 su 16 a gruppo, 2 separati). *Correzione:* aggiungere "k 4 sì".

## Controllato e giusto

- **Conto:** rifatto con un programma mio sulle 88 tabelle: legami, spezzati, catene, catene spezzate e istruzioni nella corsia uguali ai `.json`, 88 su 88.
- **Tabella §1:** le 30 righe confrontate con i `.json`: VCPL, legami, direzioni e cicli sbagliati giusti. Nel k 16 nessuna catena entra nella corsia, in nessun calendario.
- **§2:** 14 righe del Rocket piccolo e 4 di PicoRV32 k 4 giuste; guadagni, 11,4%, 637 su 997, 5.564, µs e confronti Lf 4 ritrovati nelle fonti. Le citazioni O8 r. 228 e LR10 r. 199 sono giuste.
- **§3:** la prova in Verilator dà davvero 16 bit con riporto 0 a ogni arrivo (`prova_da_capo.py`, `valore(z.x, 16)`); `verifica` riceve solo nodi senza il nome dell'istruzione.
- **Correzione `con_catene`:** nessun riporto viene da una `SET` in PicoRV32 e Rocket piccolo, quindi non unisce catene diverse. La rimisura con banchi funziona da fuori (provata su PicoRV32 k 4, 0 errori di `verifica` e `verifica_banchi`).
- **Tempi §4:** 378, 556 e 1.247 s nei `.json` (6, 9 e 21 minuti). La raccomandazione su lr10 non dipende dai numeri colpiti.

0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO

NON PULITO (0 critici, 0 alti, 2 medi, 2 bassi)

# Revisore esterno, giro 3 del piano (23/12/2026)

**Verdetto: PULITO.** 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO. Letti `PIANO.md`, i tre programmi, le fonti; non letti gli altri rapporti in `gstack/`.
Prove rifatte con programmi miei in `/tmp/est3/` (fuori dal repo). Nessun file del repo cambiato, a parte questo.

## Confermati (MISURATO oggi)

1. **Il calendario fa i conti giusti.** Ho scritto un simulatore che non usa né il compilatore né `ricontrolla.py` (`/tmp/est3/sim.py`): assegna i registri
   (1.792 + 256 nei core normali, 256 per banco nella corsia), esegue ogni nodo al suo ciclo con valori a caso, riporto compreso, e confronta ogni operando,
   lo stato finale con le copie, le uscite, gli `XSEND` e le memorie con il programma W eseguito in ordine. Controlla anche le letture in volo, due effetti in volo sullo stesso
   registro e `LLD` con un `LST` in volo (ISA §2).
   - `p5` nuovo (2.027): **0 errori** con due serie di valori. `p6` vecchio (2.541): 0 errori.
   - `p5` vecchio (2.029): 1 riporto e 11 operandi sbagliati. È il difetto già noto: il simulatore lo vede.
2. **`con_catene` funziona:** FPGA 5, 879 letture di riporto, 0 catene spezzate, 3 istruzioni aggiunte alla corsia; nessun riporto viene da una `SET`.
3. **`ricontrolla.py`:** `p5` nuovo 0 errori, `p5` vecchio `{'riporto': 2}`, `p6` vecchio 0; 15 guasti su 15 presi, su `p5` nuovo e su `p6` vecchio. Registri uguali
   ai miei (597 / 126 / 175 per banco su `p5`).
4. **Regole che nessuno dei due programmi guarda, controllate a mano su questi calendari:** programma al più 1.915 parole su 4.096, memoria al più 32.768 parole su 32.768 in 78
   core, `XSEND` al più 47 per core su 512 e 0 nella corsia, registri in volo. Nessuna è violata.
5. **VCPL:** un terzo calendario, in C++ con i banchi (`/tmp/est3/s.cpp`), ridà su `p6` gli stessi 551.619 nodi e lo stesso 2.541.
6. **LUT:** con i core veri della FPGA 5 (207 mandano, 222 ricevono) la corsia costa 59.164 LUT e restano 313 core: "circa 315" regge. A 420 restano 2.446 LUT per core, come scritto.

## Da correggere

**M1 (MEDIO). La regola non dice quale numero decide, e lo scarto del calendario è più grande della soglia del 5%.** La regola 4 dice che ogni VCPL con la corsia è
un limite alto e che la FPGA che comanda "si rifà con `--migliora-affina 10`, e si riporta accanto". Non dice se il numero rifatto entra nelle regole 1-3, né cosa fare se dopo
comanda un'altra FPGA. Prova, stessa FPGA e stessa forma (315 core, seme 1), partendo dalla corsia del calendario salvato, con 10 giri per passo:

| FPGA | 2 giri per passo (la corsa) | 10 giri per passo | VCPL | velocità, t_x 2,74 (685 cicli) |
| --- | --- | --- | --- | --- |
| 5, calendario nuovo | 2.027 | **1.846** (39 passi) | −8,9% | **1,072** |
| 6, calendario vecchio | 2.541 | **2.465** (68 passi in due corse) | −3,0% | 1,024 |

- Il calendario da 1.846 è valido: `ricontrolla.py` 0 errori, `sim.py` 0 errori (`/tmp/est3/c/p5-k315-N4-s1.pkl`). Scendeva ancora quando l'ho fermato.
- Lo scarto cambia da una FPGA all'altra (7% e 2% di velocità). Quindi un "non serve" (sotto il 5%), o il confronto fra 420 e 315, può venire dal calendario e non dalla corsia.
- Non ho un caso in cui il verdetto si rovescia: sulla FPGA 6, contro 2.570, si passa da 1,009 a 1,033, sempre sotto il 5%. Per questo il voto è MEDIO e non ALTO.

*Correzione esatta, al posto dell'ultima frase della regola 4:* "Prima del verdetto si rifà con `--migliora-affina 10` la FPGA che comanda, a 315 e a 420 core e in ogni seme; se dopo
comanda un'altra FPGA si rifà anche quella, finché quella che comanda è già rifatta. **Nelle regole 1-3 entra il numero rifatto**, se è più basso; quello con 2 giri si riporta accanto. Un 'non serve'
si scrive 'non serve con questo calendario', con accanto la velocità che si avrebbe al `limite`." In "Tempo" va aggiunto il costo di queste corse.
*Modo veloce:* `/tmp/est3/s3.cpp` fa 39 passi da 10 giri della FPGA 5 in circa 85 secondi e meno di 1,5 GB, contro 21 minuti e 4,6 GB della corsa Python con 2 giri.
Parte da un calendario salvato (`exp.py`) e lo ridà nella forma di `ricontrolla.py` (`conv.py`). Se si usa, va copiato in `lab/` e rivisto come il resto.

**B1 (BASSO). `esegui.sh` non può fare la corsa della regola 4 né quella con `--nf 16`.** Non passa opzioni a `corsia_lr10.py`, che in quei casi aggiunge al nome
`-migliora_affina10` o `-nf16`; `esegui.sh` cerca e ricontrolla solo il nome senza aggiunta, quindi quel calendario resta senza ricontrollo.
*Correzione:* una variabile `OPZIONI` passata a `corsia_lr10.py` e una `CODA` (per esempio `-migliora_affina10`) aggiunta al nome, sia nel controllo "già fatta" sia nella riga di `ricontrolla.py`.

**B2 (BASSO). Il piano promette quanti core superano i registri, il programma non lo dice.** Il piano: "Se un core li supera, accanto al VCPL si scrive quanti core sono".
`ricontrolla.py` scrive solo `pipeline_max` e `rete_max`. Oggi non cambia niente: 597 e 126 sulla FPGA 5, 649 e 153 sulla 6.
*Correzione:* in `num` una voce `core_oltre_v2`, cioè i core con più di 1.792 registri di pipeline o più di 256 di rete, come in `o8-memorie/misura.py`.

## Aperti (non sono rilievi)

- Tutto è provato sulle FPGA 5 e 6 a 315 core, seme 1. Il `p6` nuovo non era finito; le altre FPGA e i 420 core non esistono ancora: vanno passati da `ricontrolla.py`, come dice il piano.
- Se in un'altra FPGA la corsia avesse degli `XSEND` (voce `xinvio` di `corsia_tipi`), la sua coda non è nel conto delle LUT. Qui sono 0.
- Frequenza con incroci e core normali insieme: il piano la dichiara già non verificata.

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

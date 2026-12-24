# Banco UVM di riferimento: criteri di scelta, scritti prima di cercare (24/12/2026)

**Cosa vendiamo e a chi (solo per questo obiettivo):** ore di simulazione RTL più veloci del simulatore che il cliente usa
oggi, ad aziende con chip grandi e test UVM che durano ore o giorni (`../obiettivo-uvm/OBIETTIVO.md`).

**A cosa serve il banco:** è il banco del test di riferimento della tappa 7: 8 ore in Verilator, lr10 o un chip della stessa
taglia, soglia 2,45× con UVM (Mirco, 24/12). Con lo stesso banco si misura quanto pesa il banco con 1, 4, 8 e circa 14-22 agenti.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le porte di lr10 e del 3×3 (lette nel Verilog pubblicato, commit 46cb8a77); quanti core hanno i chip della famiglia.
- **NON verificato (è il lavoro che segue):** se un banco pubblico rispetta i criteri. Questo file è salvato nel ramo prima della ricerca.

## Dove si collegano gli agenti (deciso da Claude, da rivedere)

lr10 ha solo due bus esterni, `mem_tl_0` (memoria) e `mmio_tl_0` (dispositivi). Per avere più di due agenti si entra nel
chip, sul confine fra ogni core e la rete: ogni core (`TilePRCIDomain`) ha una porta TileLink intera, 5 canali (A, B, C, D, E).

| Agente | Dove | Tipo |
| --- | --- | --- |
| 1 | `mem_tl_0` | attivo: fa la memoria |
| 2 | `mmio_tl_0` | attivo: riceve i risultati e "test finito" |
| da 3 in su | porta TileLink del core 0, 1, 2, ... | passivo: guarda e controlla, non pilota |

- **Perché passivi:** un agente attivo al posto di un core toglierebbe quel core, e il chip non sarebbe più lr10.
- **Come si vedono le porte interne:** uno script aggiunge a una copia di `DigitalTop.sv` delle uscite che copiano quei fili.
  La logica non cambia. Per il guscio sono uscite normali, quindi non serve la sonda di G5. Costo da dichiarare: circa 440 bit
  per core a ogni ciclo.
- **Quanti agenti al massimo:** 2 più i core del chip. 3×3: 6 core, 8 agenti. 5×5: 22 core, 24 agenti. lr10: 97 core, 99 agenti.
- **Con 1 agente** il bus mmio lo serve un modulo semplice senza UVM, altrimenti il programma non finisce.

Alternative scartate: due soli agenti (non si arriva a 4, 8, 14-22); dividere un bus in tanti agenti finti per numero di
transazione (il chip non ha quelle porte); agenti sui fili dentro la rete (protocollo privato, nessun cliente lo controlla così).

## Criteri per un banco pubblico

Obbligatori: se ne manca uno, il banco non va bene come riferimento.

| # | Criterio | Come si controlla |
| --- | --- | --- |
| C1 | UVM in SystemVerilog (non Python), con agenti, sequencer e scoreboard | si legge il codice |
| C2 | Il chip è intero e grande: lr10, o almeno un chip con più core da cui salire alla taglia di lr10 (3,2 volte il nostro 64 core) | si leggono chip e configurazioni |
| C3 | Gira in Verilator 5.054 senza cambiare i file del banco e senza un simulatore a pagamento | si costruisce e si lancia |
| C4 | Il numero di agenti si può cambiare da 1 a circa 22, su porte diverse | si legge il codice |
| C5 | Controlla davvero: `UVM_ERROR 0` con il chip giusto, errori con il chip rotto apposta | si prova |
| C6 | Un clock solo, e un reset che FNX-IR accetta | si legge il codice |
| C7 | Pubblico, senza account, con una licenza che permette di usarlo e di pubblicare i numeri | si legge la licenza |
| C8 | Nessun pezzo a pagamento, nemmeno il modello che dà i valori giusti | si legge l'elenco delle dipendenze |

Se più banchi passano tutti, vince nell'ordine: chip più vicino a lr10; banco non scritto da noi e usato da un'azienda; meno
lavoro per collegarlo al guscio.

**Seconda domanda, se nessun banco passa C2:** esiste un pezzo pubblico riusabile, cioè un agente UVM per TileLink con i 5
canali, che rispetti C1, C3, C7 e C8? Se sì si usa quello sul chip della famiglia di lr10; se no lo scriviamo noi.

**Regola finale:** se nessuno passa, si scrive il nostro e si dichiara in ogni numero che il banco è nostro (P4, "Chip e banco
di riferimento"). Un banco nostro deve rispettare C1-C8 come gli altri.

## Dove si cerca e quando ci si ferma
1. I tre banchi già provati (`lab/rtl-fpga/g0-u0/u5/banchi/`) e quelli della ricognizione del 21/12: si giudicano sui dati già
   scritti, senza rifarli.
2. Repository di verifica dei chip aperti grandi: OpenTitan, Caliptra, VeeR, Ibex, CVA6 e CORE-V, OpenPiton, BlackParrot,
   XiangShan, Chipyard, NVDLA, OpenC910, PULP, Tenstorrent.
3. Ricerca su GitHub e sul web: "UVM" con "Verilator", "TileLink", "multicore", "SoC", "NoC", "cache coherence".

Ci si ferma quando le tre liste sono finite e le ultime ricerche non danno nomi nuovi. Ogni candidato ha una riga con il commit
letto e il primo criterio che manca. Si costruisce in Verilator solo chi passa C1, C2, C4, C6, C7 e C8 alla lettura.

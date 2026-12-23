# Revisore esterno sul piano delle regole della corsia (C1), 23/12/2026

Letti: `PIANO.md` di qui, `PIANO-v4.md` r. 483-533, `ISA-v4.md`, `contratti/ISA.md`, l'RTL di `core-v4/`, `corsia.v` con le sue prove, `carica4.py`,
`modello_v4.py`, `corsia-lr10/RISULTATI.md`, `riporti-corsia/RIMISURA.md`. Nessun file cambiato tranne questo.

**Esito: NON PULITO. 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO.** Le otto scelte reggono; mancano regole accanto alla 4, alla 5 e alla 6.

## Rilievi

**1. ALTO. Scelta 4: "niente zone doppie nella corsia" non basta, devono sparire anche dai core normali.**
Con V = 1 le zone doppie sono ammesse (`modello_v4.py` r. 94 e 101 non guardano `voli`; `genera_v4.py` r. 206-207 le mette anche con V = 1). Il core
che manda un `SEND` gira il bit basso di `rd` guardando le **sue** zone (`fnx4_core.sv` r. 81 e 87), ma verso la corsia `rd` è un registro della corsia.
- Prova: `fnx4_core.sv` così com'è in Verilator 5.054, Rd = 128, Rnd = 64, programma con tre `SEND` al core 16, 4 periodi (banco in `/tmp/rev02/sim`):

  | `rd` scritto | j = 0 | j = 1 | j = 2 | j = 3 |
  | --- | --- | --- | --- | --- |
  | 5 (banco 0) | 5 | **4** | 5 | **4** |
  | 1.797 (banco 7) | 5 | **4** | 5 | **4** |
  | 517 (banco 2, fuori dalle zone) | 5 | 5 | 5 | 5 |

  (escono solo gli 8 bit bassi.) Un Vcycle su due il valore va nel registro accanto, senza nessun errore.
- L'interprete darebbe un altro risultato ancora: `motore4.cpp` r. 120 e 217 guarda la zona di chi **riceve**, quindi gira solo il banco 7.
- Al contrario: un `SEND` della corsia verso un registro doppio della rete (Rnd > 0) dovrebbe girare il bit, e `corsia.v` non ha la parità del periodo.
- **Correzione:** con `isa` = 5, Rd = 0 in ogni core e Rnd = 0, come controllo numerato del caricatore, con il suo guasto. Scrivere anche che verso la corsia
  servono tutti gli 11 bit di `rd`: oggi `inj_rd` ne ha 8 (r. 238 e 316) e il banco si perde (517 esce come 5). È lavoro di C7, ma la regola sta qui.

**2. MEDIO. Scelta 5: la pausa hmax + 6 non copre un `SEND` dalla corsia alla corsia, e nessuna regola lo vieta.**
ISA §4 permette l'invio a sé stesso. A una porta della corsia arriverebbero messaggi con ritardo L + 4 = 18 (dai core) e Lf + 4 = 8 (dalla corsia): servono 10 cicli.
- Controesempio, toro 2 × 2 (hmax 2, pausa del piano 8): un core manda alla porta 0 al ciclo 10, arriva a 28. La corsia manda alla porta 0 al ciclo logico 12
  (arrivo 20, nessuno scontro). Con 8 cicli di pausa in mezzo parte a 20 e arriva a **28**: due arrivi sulla stessa porta.
- Conto a forza bruta sulla pausa minima: 10 cicli per ogni toro, contro 6 (1 × 1) e 8 (2 × 2) del piano; da hmax 4 in su la formula basta. Con il ritardo
  Lf + 1 che usa `calendario_corsia.py` (`salto_ff` 1) servirebbero 13 cicli.
- **Correzione:** vietare `SEND` dalla corsia a sé stessa (inutile: ogni posto legge tutti i banchi; nei due calendari salvati di lr10 ce ne sono 0, MISURATO).
  Un controllo in più, e P3 deve provare anche le porte della corsia.

**3. MEDIO. Scelta 6 e P4: "si vede dalla sola parola" è falso se il valore passa da un'altra istruzione.**
- Controesempio: nella corsia `SUB` 3 − 5 dà C = 1; `SEND` al registro 1.792 di un core (C = 0); lì `OR 7, 1792, 1792` (C = 0); `SUBB 8, a, b, c = 7`
  con a = 100 e b = 0 dà **100**, giusto è **99**. Il campo c vale 7, parte della pipeline: la parola è accettata.
- Lo stesso con `XRCV`: scrive nella parte della pipeline con C = 0 (`isa-v4.csv`), quindi la regola lo lascia passare.
- C4 lo prende per nome nel compilatore, il caricatore no: per questo non è ALTO.
- **Correzione:** nel caricatore, l'ultima scrittura del registro del riporto, nello stesso core e nello stesso Vcycle, dev'essere `ADD`, `ADDC`, `SUB` o
  `SUBB`. Si calcola dal programma, che non ha salti. Il compilatore legge riporti solo da lì (`legalizza.py` r. 246-294). P4 va riscritta: "si vede dalla parola se il
  legame è diretto", e con un guasto che passa da un `OR`.

**4. MEDIO. Manca la porta dell'host verso la corsia: chi fa C3 e C7 dovrebbe inventarla.**
- `ISA-v4.md` §6.1: a motore fermo l'host legge ogni registro. `corsia.v` ha solo `host_we`, `host_a`, `host_d`: nessuna lettura.
- Serve davvero: nei due calendari salvati di lr10 (FPGA 5 e 6, 315 core, seme 1) la corsia tiene **160 e 223** parole padrone di registri RTL (MISURATO, nodi `scrivi`).
  Senza lettura non si leggono per nome, e la fotografia (§6.4) è incompleta.
- La parola da 72 bit non passa in una scrittura sola: `h_wd` ha 64 bit (`fnx4_macchina.sv` r. 36). Il file v2 ha 8 byte per istruzione (`ISA.md` §8).
- **Correzione:** una voce in "Cosa esce": spazi e indirizzi della corsia (registri a 12 bit, 8 programmi, tabella), parola da 72 bit in due scritture e nel file,
  lettura dei registri a motore fermo. Il circuito della lettura resta a C7, scritto come lavoro da fare.

**5. BASSO. Scelta 1: "ne chiede almeno 65" è falso, bastano 64.**
Vale solo con un codice di 4 bit. Con un prefisso di 3 bit per la sola `LUT`: 3 + 8 (`rd`) + 48 + 5 = **64**, con tutte le 32 funzioni; le altre ci stanno
(`ADDC` 3 + 5 + 8 + 36 = 52, `SEND` 3 + 5 + 11 + 11 + 12 = 42). I 72 bit restano la scelta giusta (stessa URAM, campi dove li vuole `corsia.v`).
**Correzione:** cambiare il motivo, e il piano B in "64 bit con 32 funzioni e `LUT` con prefisso corto".

**6. BASSO. P2 dice di confrontare il registro di arrivo dei `SEND`, ma il banco di oggi non lo guarda.**
`tb_corsia.sv` stampa solo `sdst` (il core) e il valore; `registri/RISULTATI.md` r. 146-148 lo dichiara non provato. Con quel banco un `rd` tagliato male in un `SEND` passa.
**Correzione:** nel banco nuovo leggere `wa` quando `sv` = 1 (`wa <= prd[K]` vale anche per i `SEND`), e un guasto apposta su `rd` di un `SEND`.

## Cosa ho controllato e regge
- **Scelta 5, sui core normali:** la pausa minima a forza bruta è 6, 8, 12, 20 e 40 cicli su 1 × 1, 2 × 2, 4 × 4, 8 × 8 e 21 × 15: uguale a hmax + 6, e con uno in meno c'è lo scontro.
- **Scelta 3:** 109 e 27 rifatti dai due calendari salvati (valori nei banchi meno quelli calcolati o arrivati: 14.537 − 14.428 e 14.145 − 14.118). Comprendono le costanti: è un limite alto, come scritto.
- **Scelta 7:** al più 4 `XSEND` nella corsia (FPGA 2, 315 core, seme 1; 3 nella FPGA 5; negli altri file al più 1). Un valore della corsia entra in coda prima di quando la raccolta lo cerca.
- **Scelta 8:** `modello_v4.py` r. 85, usato da `carica4.py`, rifiuta ogni `isa` diverso da 4.
- **Scelta 2:** `corsia.v` prende 5 + 12 + 48 + 5 = 70 bit per posto, più il valido: 72 bastano, con il posto per `u`.
- **Dove gira:** giusto. L'installazione di oggi qui è durata 5 minuti e 47 secondi (dalle date dei file), le prove sono passa o non passa e non misurano velocità.

## Cosa NON ho verificato
P1-P4 non esistono ancora: ho giudicato la descrizione. La frequenza con gli incroci (C7) e il VCPL con i valori da fuori che entrano con `XRCV` + `SEND` (C5b).

# plan-ceo-review (HOLD SCOPE): il debug a fotografia è un'innovazione importante?

Data: 15/12/2026. Skill: gstack `plan-ceo-review`, commit `f0b7675` (non installato in questa sessione: sezioni lette
e seguite a mano; passi 0A, 0B, 0C, 0D, 0E applicati; le sezioni 1-11 di ingegneria non si applicano, perché non c'è
codice né piano nuovo). Bersaglio: la risposta data a Mirco alle 16:40 senza gstack ("invenzione no, prodotto sì,
dopo la velocità"). Fonti e numeri: `memo-debug-v4.md` (stessa cartella), revisore esterno PULITO al giro 3.

Domanda di Mirco: "Questa sarebbe una innovazione importante?"

## 0A. Premesse

Il problema vero: quando un test fallisce dopo miliardi di cicli, capire perché. Costo del non fare niente: il cliente
rifà la corsa in software con le tracce. Esempio del memo: bug a 14,9 miliardi di cicli = 862 giorni a 200 Hz con
forme d'onda (STIMATO; base BOOM, RIPORTATO dalla tesi Kim 2019).

"Innovazione" ha due significati, e la risposta cambia:
1. **Invenzione tecnica (nuova per la scienza):** NO. Prove: DESSERT (Berkeley, 2018) fotografa e rigioca su FPGA nel
   cloud (RIPORTATO, CARRV 2018); Veloce rigioca con forme d'onda (DICHIARATO, Siemens); HAPS GSV fotografa tutto lo
   stato (DICHIARATO, Synopsys). Brevetti sul checkpoint negli emulatori esistono dal 1998 (US5822564A, RIPORTATO
   dal titolo in Google Patents, non letto).
2. **Innovazione di prodotto (nessuno la vende in questa forma):** ~~SÌ, con riserva~~ **SUPERATO dal giro 1: NO
   come funzione, ZeBu la vende (vedi in fondo).** Nelle fonti lette nessuno unisce:
   velocità FPGA + nessuna sintesi a ogni modifica + forme d'onda attorno all'errore + prezzo da startup. VeriFire è il
   più vicino (DICHIARATO "100 percent visibility", ma chip sulla FPGA e debug con GDB/log). Riserva: lette solo due
   pagine AWS su VeriFire; "nessuno la vende" è STIMATO dalla ricerca, non provato.

## 0B. Cosa abbiamo già

| Pezzo | Stato | Fonte |
|---|---|---|
| Nomi dei registri come Verilator | esiste | `contratti/FNX-IR.md` r. 61 |
| Interprete uguale a Verilator | 621.533 cicli su PicoRV32 | MISURATO, `STIMA-fasi-0-1.md` r. 71 |
| Nomi dei fili combinatori | non esiste | FNX-IR r. 36-44 |
| Lettura dello stato dal motore su FPGA | non progettata | STIMATO, fase 3 |

## 0C. Stato di arrivo

```
  OGGI                         CON IL DEBUG A FOTOGRAFIA        TRA 12 MESI (IDEALE)
  simulatore più veloce   ---> + forme d'onda della finestra --> lo strumento di tutti i giorni delle startup
  (da dimostrare, fase 4)      dell'errore, senza sintesi        di chip: veloce E si capisce cosa è successo
```

## 0D. Dove metterlo rispetto alla velocità (alternative)

- **A. Dopo la velocità (risposta delle 16:40).** Prima si dimostra il 3× su Verilator (fase 4), poi il debug.
- **B. Insieme alla velocità.** Il test gratis del debug (7,5 g, STIMATO) entra alla fine della fase 2, in parallelo.
- **C. Al posto della velocità come messaggio principale.** Si vende "debug di errori profondi", la velocità diventa
  un mezzo.

Giudizio:
- C si scarta: senza velocità il debug a fotografia non ha senso, perché la fotografia serve proprio a non rifare in
  software miliardi di cicli. La velocità è la base, non un'alternativa.
- Tra A e B: il test gratis della fase 2 non tocca l'FPGA né la spesa; la regola "ogni fase ha un piano B" e la regola
  "non toccare sessioni con un lavoro prescritto" dicono di non cambiare il piano in corsa. **B solo con il sì di
  Mirco**, come lavoro in un thread separato quando la fase 2 ha il modello C++ (`PIANO-v4.md` r. 255).
- **Raccomandazione: A nel piano, B come proposta a Mirco.** *Deciso da Claude, da rivedere.*

## 0E. Correzione alla risposta delle 16:40

La frase "il debug non è il motivo per cui un cliente ci prova, è il motivo per cui resta" era **opinione senza
fonte**. La sola fonte che ho non la sostiene (né la smentisce, correzione 5): il debug è l'attività su cui chi verifica
passa più tempo (RIPORTATO, studio Wilson, dato FPGA). Quindi il debug può essere anche un motivo per provarci (STIMATO, deduzione mia).
Si corregge in: "la velocità è la base tecnica; il debug è il requisito minimo per non essere peggiori di un emulatore
(SUPERATO dal giro 1: non è più "il motivo per cui si sceglie noi"). Quale dei due attiri di più il cliente non si sa senza clienti, e i clienti non si contattano finché il
prodotto non è pronto."

## Esito

- Invenzione: no (prove sopra).
**SUPERATO dal giro 1, vale l'esito corretto in fondo.** ~~Innovazione di prodotto: sì~~


## Revisore esterno, giro 1: NON PULITO (1 ALTO, 3 MEDIO, 1 BASSO) e correzioni

1. **ALTO, accettato dopo verifica.** Synopsys ZeBu vende già tutto il flusso dal 2019: checkpoint periodici,
   ripartenza dal più vicino all'errore, record e replay deterministico dei segnali, finestra con tutti i segnali,
   espansione delle forme d'onda in Verdi (DICHIARATO, [SemiWiki 12/03/2019](https://semiwiki.com/eda/synopsys/8046-synopsys-tackles-debug-for-giga-runs-on-giga-designs/),
   letto da me). E vende ZeBu Cloud alle startup "on demand", "consumption-based", senza prezzi pubblici (DICHIARATO,
   [Synopsys](https://www.synopsys.com/webinars/cloud-scale-emulation-for-startups.html), letto da me). Anche Protium X2 ha
   Save/Restart per il debug (RIPORTATO dal revisore, non letto da me).
   **Correzione dell'esito:** il debug a fotografia **non è un'innovazione di prodotto** come funzione: esiste già in ZeBu; ZeBu Cloud è offerto alle startup a consumo, ma che
   includa questo flusso di debug è STIMATO (la pagina per le startup non parla di debug). Restano come differenze possibili: (a) niente sintesi a ogni modifica del chip (vale
   contro FPGA ed emulatori: da dimostrare in fase 4); (b) forma "Verilator dentro la CI"; (c) prezzo chiaro e basso
   (i prezzi ZeBu Cloud non sono pubblici: la differenza è da dimostrare, non provata).
   **Conseguenza per il piano (giudizio, STIMATO):** il debug passa da "motivo per scegliere noi" a **requisito minimo**:
   senza, un cliente che conosce ZeBu Cloud ci trova peggiori. Non chiude l'idea: un mercato dove il grande vende la stessa funzione a consumo (STIMATO per ZeBu Cloud) è proprio il caso stile Olix (attacco su costo e flusso, non sulla funzione).
2. **MEDIO, accettato.** HardSnap (EURECOM, [DSN 2020](https://www.s3.eurecom.fr/docs/dsn20_corteggiani.pdf), non letto da
   me) sposta lo stato da FPGA a Verilator con scan chain: è quasi l'alternativa B del memo. Rafforza "non è invenzione".
3. **MEDIO, accettato.** US5822564A (Quickturn, oggi Cadence): depositato 1996, concesso 1998, scaduto; secondo l'abstract
   (letto dal revisore) lo stato salvato si ricarica anche in un simulatore. È esattamente "fotografia su hardware,
   replay in simulazione".
4. **MEDIO, accettato.** US 9217774 (priorità 2013, RIPORTATO dal revisore): replay ciclo per ciclo di FPGA in
   simulazione HDL. Lavoro precedente.
5. **BASSO, accettato.** In 0E il dato Wilson non smentisce né sostiene "provare contro restare": dice solo che il debug è
   l'attività che costa più tempo. La conclusione ("non si sa senza clienti") resta.

**Esito corretto:** invenzione no; innovazione di prodotto no come funzione (ZeBu la vende); importante sì, come requisito per stare alla pari (ZeBu Cloud con debug a checkpoint: STIMATO), con la differenza su sintesi, CI e prezzo ancora da dimostrare.

## Revisore esterno, giro 2: NON PULITO (1 ALTO, 1 MEDIO, 1 BASSO), corretti

1. ALTO: sezioni vecchie non segnate: segnate SUPERATO in 0A, 0E ed Esito.
2. MEDIO: "in vendita alle startup" con il debug è una deduzione: ora STIMATO.
3. BASSO: il nome resta "Mirco" (nome del progetto, `PIANO-v4.md` r. 335).

## Revisore esterno, giro 3: PULITO

2 BASSO (etichetta STIMATO su due frasi), corretti.

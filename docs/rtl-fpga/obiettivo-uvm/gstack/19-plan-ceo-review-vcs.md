# plan-ceo-review: il concorrente è VCS, e la condizione di lancio "5 volte VCS" (24/12/2026)

Skill gstack `plan-ceo-review`, modo HOLD SCOPE, senza domande (scelta sempre la raccomandata: "deciso da Claude, da rivedere"). Oggetto: `VELOCITA-SIMULATORI-A-PAGAMENTO.md` e `lab/rtl-fpga/obiettivo-uvm/vcs_public.*`. Che il concorrente sia VCS è deciso da Mirco: non è in discussione. Nessun altro file cambiato.

**Verdetto: NON PULITO. 0 CRITICI, 2 ALTI, 4 MEDI, 2 BASSI.**

**Il 5 è il numero giusto, ma solo dentro limiti che la proposta non scrive.** Vale su 8 FPGA, a 23 $/h, per test da circa 4 a 8 ore. E si raggiunge solo se il banco UVM pesa meno di circa un terzo o metà del test. I dati di OpenTitan sono veri e i conti sono giusti: dicono quanto è lento VCS su quel chip, non che noi arriviamo a 5.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `vcs_public.py` e `.awk` rifatti: numeri uguali a `vcs_public.txt`. Soglie rifatte con `customer_cost.py` a più durate: a 2, 4, 8 e 10 ore tornano con `customer_cost.txt`. Peso massimo del banco: formula e ricerca in awk, stesso risultato.
- **Letto con lo strumento che riassume le pagine, tutte e due le parti del rapporto di OpenTitan:** data 8/2/2025, simulatore VCS, tabella della copertura presente, tempi e tempo simulato delle 23 prove uguali al CSV. Il rapporto non dice macchina, numero di core, né che cosa vogliono dire le due colonne dei tempi. La scheda del chip conferma 100 MHz per il processore e 24 MHz per le periferiche.
- **NON verificato:** quanto pesa il banco di OpenTitan (il rapporto non lo dice); quante FPGA servono per quel chip (la scheda non dà le porte); l'originale delle pagine, senza lo strumento.

## Rilievi

### 1. ALTO. "5 volte" vale solo per test da circa 4 a 8 ore su 8 FPGA, e la proposta non lo dice
- **Testo:** "**5 volte VCS sul test intero, banco compreso, su un chip grande.**"
- **Prova:** la regola di `COSTO-CLIENTE.md` §2, contro un simulatore a pagamento, 8 FPGA, 23 $/h, Virginia:

| Durata con VCS | Soglia (licenza cara - licenza economica) | 5× basta? |
| --- | --- | --- |
| 2 ore | 6,95-7,87 | no |
| 2,27 ore (la metà esatta delle 23 prove di OpenTitan) | 6,22-6,92 | no |
| 4 ore | 4,63-4,96 | sì |
| 8 ore | 4,26-4,82 | sì |
| 10 ore | 5,10-5,98 | no |
| 24 ore | 9,97-12,19 | no |

  Con la licenza economica 5× basta da 3,9 a 8,3 ore. Delle 23 prove di OpenTitan, 21 durano meno di 3,9 ore. A 5×, su un test da 2,27 ore lanciato alle 9, il cliente risparmia il 20-24%, non il terzo della regola. A 8 ore, con i prezzi di Francoforte, la soglia è 4,53-5,14.
- **Testo proposto:**
> **5 volte VCS sul test intero, banco UVM compreso, su un chip grande (8 FPGA), test da 4 a 8 ore, una corsa per compilazione, a 23 $/h in Virginia.** Fuori da qui la soglia cambia: circa 7-8 volte a 2 ore, 5-6 a 10 ore, 10-12 a 24 ore. Su una FPGA, con test da 4 ore, bastano 2,3-2,4 volte.

### 2. ALTO. Con un banco al 50% il 5 non si raggiunge "quasi": non si raggiunge mai, e i banchi pubblici pesano così
- **Testo:** "Con i pacchetti e un banco al 20% sì, con uno al 50% quasi."
- **Prova:** con i pacchetti il guadagno è (1 - 0,75 b) / (b/4 + 306/motore). Con b = 50% e un motore infinito fa 5,0: è il tetto, non si supera. Con i motori della tabella fa 3,4, 4,5 e 4,8. Con b = 60% il tetto è 3,7.

| Motore | 5× si raggiunge con un banco fino al |
| --- | --- |
| 5 kHz | 35% |
| 20 kHz | 46% |
| 64 kHz | 49% |

  `COSTO-CLIENTE.md` §3 dice: 44,9% in un progetto, oltre il 60% in un altro, "more than 50%" in EDN; "i casi pubblici stanno intorno al 50% o sopra, non al 20%". Quindi la condizione, com'è, esclude una buona parte dei casi noti e non lo scrive.
- **Testo proposto:**
> Con i pacchetti e un banco al 20% sì. Con uno al 50% no: 5 è il tetto anche con un motore infinito. Si arriva a 5 solo con un banco fino al 35% (motore a 5 kHz), 46% (20 kHz) o 49% (64 kHz). I pochi casi pubblici pesano dal 45% in su (`COSTO-CLIENTE.md` §3): si parte dai test con il banco leggero, quelli in cui gira software sul chip (`COSTO-CLIENTE.md` §5).

E nella proposta aggiungere: "Vale per clienti con un banco sotto il 35-49%. Si chiede il peso del banco prima di tutto."

### 3. MEDIO. Non è scritto contro quale VCS si misura
- **Testo:** "5 volte VCS".
- **Prova:** `PIANO-v4.md` §2 chiede di battere "il più veloce fra VCS a 1 core e su più core con HyperSim"; `OBIETTIVO.md` §2 aggiunge "con e senza pacchetti". Il rapporto di OpenTitan non dice quanti core usa. Essere 5 volte un VCS a 1 core può essere meno di 5 volte quello che il cliente può accendere.
- **Testo proposto:**
> VCS vuol dire il più veloce che il cliente può usare: a 1 core o su più core con HyperSim, con il banco di oggi o con gli stessi pacchetti nostri (`../PIANO-v4.md` §2).

### 4. MEDIO. Una condizione "di lancio" che prima del lancio non si può misurare, e tre documenti con tre condizioni
- **Testo:** "Sostituisce il 2,45× contro Verilator. Il 4× contro Verilator resta un controllo interno, che non basta per vendere."
- **Prova:** `COSTO-CLIENTE.md` §1 dice "Prima del lancio non lo possiamo misurare senza una licenza", e questo memo dice che la prova finale la fa il primo cliente. Presa alla lettera, la condizione non è mai vera prima di avere un cliente. Inoltre `COSTO-CLIENTE.md` ("il documento che vale") propone ancora 4× contro Verilator come condizione di lancio, e `PIANO-v4.md` §2 ha 2,45×.
- **Testo proposto:**
> Sono due passaggi:
> 1. **Per andare da un cliente:** 4× contro il miglior Verilator, misurato da noi su FPGA vera, e almeno 5× contro il suo VCS nel nostro conto, fatto con i suoi tempi.
> 2. **Per vendere:** 5× misurato da lui, in privato, se la sua licenza lo permette.
>
> Dopo il sì di Mirco si allineano `COSTO-CLIENTE.md` §1 (proposta 1) e `../PIANO-v4.md` §2 ("Raggiunto quando").

### 5. MEDIO. Il passo 2 confronta il nostro chip da solo con le ore di VCS che comprendono il banco
- **Testo:** "poi confrontare con le ore pubblicate: vale per il chip, non per il banco UVM".
- **Prova:** le ore pubblicate sono del test intero: chip, banco e copertura insieme. Non valgono nemmeno per il solo chip. Esempio con il motore a 5 kHz: contro le ore pubblicate saremmo 16 volte; se il banco pesa il 50%, VCS sul solo chip fa 613 cicli/s e noi saremmo 8,2 volte. Il numero uscirebbe gonfiato del doppio.
- **Testo proposto:**
> 2. far leggere OpenTitan al traduttore e far girare gli stessi programmi. Le ore pubblicate comprendono banco e copertura: dividere quelle ore per le nostre dà un **massimo**, non il nostro vantaggio. Con un banco al 20% si toglie un quinto, al 50% la metà;

### 6. MEDIO. La tabella "guadagno sul test intero" non conta la compilazione, e non lo dice
- **Testo:** colonna "Guadagno sul test intero, banco al 20%": fino a 13× e 15,5×.
- **Prova:** la nostra compilazione misurata su lr10 è 2.495 s, quella a pagamento 180 s (`COSTO-CLIENTE.md` §2). Su un test da 2,27 ore, motore a 20 kHz, banco al 20% e pacchetti, il cliente aspetta 1,97 ore con VCS e 0,84 con noi: **2,3×, non 13×**. Per OpenTitan la nostra compilazione non è misurata: quella di lr10 è un esempio.
- **Testo proposto**, sotto la tabella:
> La tabella conta solo la corsa. La compilazione è a parte: con quella di lr10 (42 minuti) e una corsa sola, su un test da 2,27 ore il 13× diventa circa 2,3× nell'attesa. Le soglie di `COSTO-CLIENTE.md` la contano già.

### 7. BASSO. Mancano tre prove e la più lunga di tutte
- **Testo:** "I test più lunghi durano da 1,6 a 5,8 ore. Sui 23 letti a clock pieno..."
- **Prova:** nello stesso rapporto ci sono, sopra 1,6 ore e senza "reduced_freq" nel nome: `rom_e2e_sigverify_always_a_bad_b_bad_test_unlocked0` (1,609 h; 18,008 ms), `rom_e2e_static_critical` (1,609 h; 17,837 ms), `rom_e2e_self_hash` (2,311 h; 27,203 ms). La più lunga è `chip_sw_csrng_edn_concurrency_reduced_freq`: 5,988 h, a clock ridotto. Il rapporto segna anche 18 prove fermate per tempo scaduto, per esempio "Job timed out after 300 minutes": alcune corse sarebbero durate di più. Con le tre prove il minimo e il massimo restano 276 e 999, la mediana passa da 306 a 309: la conclusione non cambia.
- **Testo proposto:** aggiungere le tre righe a `vcs_public.csv`, rifare le uscite e scrivere:
> **I test più lunghi durano da 1,6 a 6 ore.** Sui 26 a clock pieno VCS fa **276-999 cicli al secondo, metà dei test sotto 309**. Escluso quello da 5,988 ore, che gira a clock ridotto. 18 corse sono state fermate per tempo scaduto.

### 8. BASSO. "La velocità del motore conta poco" è troppo forte
- **Testo:** "VCS è tanto lento che la velocità del motore conta poco."
- **Prova:** nella sua stessa tabella, con i pacchetti e il banco al 20%, passare da 5 a 20 kHz porta da 7,6× a 13×. E sotto circa 2,5 kHz il 5× si perde anche con il banco al 20%: 306 / (0,85/5 - 0,05) = 2.550.
- **Testo proposto:**
> Su un chip così, sopra i 5 kHz, per arrivare a 5 volte il peso del banco conta più della velocità del motore. Con un banco al 20% e i pacchetti servono almeno 2,5 kHz.

## Risposte brevi
- **La condizione è giusta?** Il numero sì, il testo no: mancano durata, FPGA, prezzo, peso del banco e quale VCS (rilievi 1-3).
- **È coerente con gli altri documenti?** Con la soglia "5× su otto" sì. Con la condizione di lancio scritta in `COSTO-CLIENTE.md` e nel piano no, finché non si allineano (rilievo 4).
- **I dati di OpenTitan reggono quello che si dice?** Sì per la velocità di VCS e per "decide il peso del banco". No per "con uno al 50% quasi" e per il confronto sul solo chip (rilievi 2 e 5).

## Passaggi della skill
- **Premessa (0A):** il problema è vero. Il dato di OpenTitan è il primo, in questo documento, con VCS nominato e un banco UVM vero.
- **Cosa c'è già (0B):** le soglie per durata sono in `customer_cost.txt`, il peso dei banchi in `COSTO-CLIENTE.md` §3. La proposta non usa nessuno dei due.
- **Alternative (0D):** A) proposta com'è; **B) stesso 5× con i limiti scritti e due passaggi (scelta)**; C) soglia calcolata cliente per cliente, senza un numero: scartata, non dà un traguardo al motore.
- **Tempi (0I):** prima il testo della condizione, poi le tre righe nel CSV, poi, dopo il sì di Mirco, gli altri due documenti. Blocco possibile: il peso del banco non è misurato.

```
OGGI                     CON IL MEMO CORRETTO            FRA 12 MESI
"5× VCS" senza limiti -> 5× con durata, FPGA, banco  ->  5× misurato da un cliente

tempi del cliente -> banco sotto 35-49%? | no -> non ci presentiamo
                                         | sì -> soglia per durata e FPGA
                                                 -> nostro conto sopra? | no -> stop
                                                                        | sì -> prova privata -> vendita
```

| Sezione | Esito |
| --- | --- |
| 1 Architettura | rilievo 4 (due passaggi confusi in uno) |
| 2 Errori | 3 casi: durata fuori dai limiti, banco pesante, VCS su più core. Nessuno scritto nella condizione |
| 3 Sicurezza e contratti | nessun problema nuovo: i divieti delle licenze sono già scritti |
| 4 Flusso dei dati | rilievi 5 e 7 |
| 5 Qualità | conti di `vcs_public.py` giusti; manca il limite sulla compilazione (rilievo 6) |
| 6 Prove | python e awk uguali; da aggiungere il peso massimo del banco (rilievo 2) |
| 7 Prestazioni | nessun problema: conto immediato |
| 8 Tracciabilità | fonte e uscita salvate |
| 9 Uscita | rilievo 4 |
| 10 Futuro | si annulla facilmente (5/5) |
| 11 Grafica | saltata, non c'è interfaccia |

| Caso di errore | Gestito? | Cosa vede Mirco |
| --- | --- | --- |
| Test da 2 ore a 5× | No | condizione passata, ma il cliente non risparmia un terzo (rilievo 1) |
| Banco dal 50% in su | In parte | "quasi", ma è impossibile (rilievo 2) |
| Il cliente accende HyperSim | No | il 5× può sparire (rilievo 3) |

REALITY: premise-table finding affermazioni da correggere (limiti della condizione, banco pesante, solo chip, velocità del motore), unverified=2 (peso del banco; FPGA per OpenTitan) docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:12
REALITY: already-done finding le soglie per durata esistono già lab/rtl-fpga/obiettivo-uvm/customer_cost.txt:1
REALITY: surface-check pass vcs_public.py e vcs_public.awk girano lab/rtl-fpga/obiettivo-uvm/vcs_public.py:1
REALITY: binding-decisions pass VCS come concorrente è rispettato docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:12
REALITY: numbers finding 23 prove invece di 26, mediana 306 invece di 309 lab/rtl-fpga/obiettivo-uvm/vcs_public.csv:1
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:3
REALITY: pr-count pass nessuna pull request docs/rtl-fpga/obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md:1

**Fuori da questa revisione:** la scelta di VCS (decisa), il prezzo, l'acquisto di licenze.
**Saltati:** telemetria, aggiornamento, installazione, registri di gstack, push (come chiesto). Revisore esterno: a parte (`gstack/20-…`), non lanciato da questa skill.

## GSTACK REVIEW REPORT
| Review | Stato | Rilievi |
| --- | --- | --- |
| CEO Review (HOLD SCOPE) | issues_open | 0 CRITICI, 2 ALTI, 4 MEDI, 2 BASSI |
| Outside Review | fuori da questa corsa | non letto |

- **VERDICT:** NON PULITO. Si corregge, poi rilegge un revisore nuovo.

**UNRESOLVED DECISIONS:**
- Mirco: sì o no alla condizione "5 volte VCS" con i limiti del rilievo 1 e i due passaggi del rilievo 4.

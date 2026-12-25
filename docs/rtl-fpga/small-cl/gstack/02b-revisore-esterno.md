# Revisore esterno, giro 2, sul piano `small-cl/PIANO.md` (25/12/2026)

Domanda: chi esegue il piano ottiene tutto quello che chiede l'incarico, senza buttare soldi su AWS e senza prove che passano e non provano niente?

**Risposta: sì.** Nessun errore critico o alto provato. Un medio e tre bassi, che si correggono con poche righe.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo:** piano, incarico, i due rapporti del giro 1, comandi della sintesi e di `f2-exchange-prep`, `replay.c`, piattaforma mista, `carica4.py`, `moved.py`, `circuit_faults.py`, `aws.c` e `cl.c` a cf7e81b5, script del kit AWS.
- **Verificato eseguendo:** i conti dei costi e dei minuti, la ricerca del nome in `storage.sh` e le righe 37-41 di `make_afi.sh`, copiate a parte.
- **NON fatto:** nessuna chiamata ad AWS, nessuno script `aws/` lanciato, nessuna simulazione rifatta. Le pagine AMD e AWS citate dal piano non le ho riaperte.

## I rilievi del giro 1
| Rilievo | Nel piano adesso |
| --- | --- |
| Tempi violati con la forzatura | corretto: `FNX_CHIARO` a parte, la copia rifiuta sempre (r. 15, 21, 55). Resta il basso 2 |
| Vincoli provati prima del piazzamento | corretto: servono anche `fnxk_check` e `fnxk_late` sul circuito finito (r. 20). `rapporti.tcl` li chiama tutti e due su `post_route` |
| Testo `OK` sbagliato | corretto: è la riga vera, con i 210 MHz (r. 20); la stampa il programma vero (r. 22) |
| Prove ripetute per ore, giro fallito | corretto (r. 43-44). L'eccezione è coerente con il circuito: il bit 6 si accende dopo 2-3 ms e la finta corregge dopo 1 ms |
| Tabelle di sola scrittura; protezioni di `cl.c` | corretti (r. 36, 38, 39). L'ordine di partenza è quello di `cl_reset` |
| Forma ai programmi figli | corretto: `shaped.py`, una riga contata per figlio (r. 35) |
| File in una cartella piatta, SDK | corretto (r. 41, 42, 54) |
| (a2): tempi, pacchetto, manifesto | corretto (r. 16). Somma dei massimi, con tre salvataggi da 15 min: 1.147 minuti su 1.160 |
| Memoria non provata | corretto (r. 40): il valore dipende da core e indirizzo, il guasto è nella prova 3 |
| Costi | giusti: 0,70 €, 17,40 €, 18,34 €, 2,46 € rifatti. Il rilievo respinto è respinto bene: `QUOTA-AWS.md` scrive "tetto 93 €", cioè 5,10 + 68 + 20 |
| Conto in due modi, prova 9, ordine di `prepare` | corretti (r. 42, 53, 64) |

## MEDIO 1. Prima dell'innesto non si rifanno tutte le prove sui file di quel giorno
- **Incarico, r. 46:** "Prima dell'innesto si rifanno le prove da 1 a 7 sui file di quel giorno, con il programma host chiuso". Le condizioni sono tre, e una è l'innesto dei 324 core.
- **Piano, r. 64:** le prove 1-7 si rifanno al passo 7, che scatta solo quando chiude `f2-exchange-prep`. Al passo 8, con il programma host chiuso, si rifanno solo 3, 6 e 7, e dopo l'innesto.
- **Controesempio:** `f2-exchange-prep` chiude, si fa il passo 7; poi chiude il programma host e cambia `aws.c`. Il programma delle 20 ore (prova 4) e la compilazione (prova 5) non vengono più rifatti con il file nuovo.
- **Correzione:** al passo 8, prima dell'innesto: con tutte e tre le condizioni vere, prove 1-7 sui file di quel giorno, con `FNX_CODA` e `FNX_CASSETTA` scelte.

## BASSO
1. **La cartella `dcp/unproved/` confonde `storage.sh delete`.** `storage.sh` cerca l'impronta con `^dcp/[^/]*-([0-9a-f]{12})/`. Eseguito su `dcp/unproved/fnx-0123456789ab/…tar` dà vuoto; su `dcp/fnx-0123456789ab/…` dà l'impronta. Quindi, anche con l'AFI pronta, la copia non provata risulta "sintesi che non è ancora diventata un'immagine", e per cancellare il deposito bisogna usare `FNX_BUTTA_SINTESI=si`, che le butta tutte. Correzione: una copia di `storage.sh` che conosce quella cartella, o una riga nelle istruzioni.
2. **Un file con i tempi violati può ancora passare dall'originale.** Il piano (r. 20) tiene fuori da `dcp/` solo i vincoli non provati. Con vincoli provati e tempi violati il file va in `dcp/` con il `.info`, e l'originale con `FNX_FORZA=si` lo accetta (r. 37-41 eseguite: "forzata con tempi=violated"). `storage.sh delete` stampa proprio il comando dell'originale. Serve una forzatura voluta, per questo è basso. Correzione: anche i tempi violati restano in `dcp/unproved/`, senza `.info`.
3. **`raccogli.sh` non sa del tetto a 1.160.** Legge `tetto.sh` (1.100) e termina la macchina accesa da 15 + 1.100 = 1.115 minuti (r. 18 e 79). Lanciato in quel momento fermerebbe (a2) a metà; il file di (a) è già salvo. Correzione: `raccogli.sh` fra i file che l'opzione cambia, e un caso nella prova 6.

## Che cosa regge
- Tutti i guasti chiesti dall'incarico per le prove 3, 4 e 6 sono nella tabella del piano.
- Le registrazioni con 64 parole valgono sul circuito da 32.768: `controlla_misure` accetta una memoria più grande, e il limite è scritto (r. 78).
- L'opzione non tocca la sintesi a 324 core, e l'innesto passa da `fai_aws.py`, come chiede la trappola.

Critici 0, alti 0, medi 1, bassi 3.

**pulito**

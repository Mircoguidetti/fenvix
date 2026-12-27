# plan-ceo-review: la direzione "software prima del chip" (27/12/2026)

gstack 1.115.0.0, commit e5d29cc, skill `plan-ceo-review`, seguita a mano: gli script non sono installati, Codex nemmeno. Oggetto: `../RISPOSTA.md` e `../DETTAGLI.md`. Lettura strategica (`strategy-only`), modo HOLD SCOPE: si sceglie una direzione, non si progetta codice. Le risposte ai punti di approvazione sono "decise da Claude, da rivedere".

## Step 0A. Premesse
| Premessa | Esito |
| --- | --- |
| Le aziende AI non sanno come provare il software prima del chip | **falsa per la maggior parte di quelle che vediamo:** 58 su 80 nominano un emulatore o un prototipo FPGA |
| Per provare software bastano 110 mila cicli al secondo | **vera a metà:** sì firmware, pezzi di modello e reti piccole; no Linux e modelli linguistici |
| Mettere il chip direttamente nella FPGA risolve | **vera solo sotto circa 11 milioni di porte** (STIMATO), e lì c'è FireSim gratis |
| Il cliente VCS ha test lunghi con software | **vera in un caso pubblico,** OpenTitan: 24 su 26. Un caso non è un mercato |
| In quei test il banco pesa poco | **non verificata.** Il peso del banco di OpenTitan non è misurato |

Non fare niente: il piano di oggi resta in piedi. Costa 0 e lascia scoperta solo la scelta di quali test mostrare per primi.

## Step 0B. Che cosa c'è già
Caricare un secondo programma senza ricompilare, più orologi, foto dello stato, pacchetti UVM, `OpenTitan` come misura (O1b-O3 in tabella di marcia).

| REALITY | Esito |
| --- | --- |
| premise-table | finding: il banco leggero è un'ipotesi. Scritto nei due documenti |
| already-done | finding: `COSTO-CLIENTE.md` §5 consigliava già di vendere prima questi test. Scritto nella risposta: non è un'idea nuova |
| surface-check | pass: file citati aperti |
| binding-decisions | pass: 5,5× e 5× VCS non toccati, nessun contatto con clienti, nessuna spesa, nessun lavoro in corso toccato |
| numbers | pass: `calc.py` e `calc.awk` uguali su 55 righe |
| deferred-asks | pass: le cinque domande hanno un paragrafo ciascuna |
| pr-count | n/a |

## Step 0C. Fra 12 mesi
```
OGGI: motore sulla carta  -->  QUESTA SCELTA: un prodotto, un cliente (VCS)  -->  FRA 12 MESI: clienti che pagano;
                               primi test = software sul chip                     altro motore solo se lo chiedono loro
```

## Step 0D. Alternative
| | Giorni | Rischio | Esito |
| --- | --- | --- | --- |
| **A. Stesso prodotto; fra i test da 4-8 ore, prima quelli con software sul chip** | 3-5 | il banco pesa più del previsto | **scelta** |
| B. Direzione intera con il motore di oggi | 18-33 | circa 10 volte più lenti degli emulatori | scartata |
| C. Motore nuovo, chip diretto in una FPGA | 25-45, e si butta il grosso del lavoro | FireSim gratis; mercato sotto 11 milioni di porte | rimandata a un fatto preciso |
| D. Piano di oggi senza dire quali test | 0 | si parte da un test con banco pesante e si perde il vantaggio | scartata |

## Step 0E. Modo: HOLD SCOPE
La domanda è quale direzione, non quanto allargarla.

## Step 0I. Quando si scopre se è sbagliata
Alla tappa 7: quanto pesa il banco. Primo mese dopo il prodotto: quanti clienti nominano il bisogno scritto in "Il fatto che la farebbe cambiare".

## Sezioni 1-10
1. **Architettura.** WARNING. Chip → traduttore → motore → registro del programma → confronto. Il primo pezzo che si rompe è la memoria: circa 140 MB. Scritto. La memoria esterna resta fuori dalla scelta.
2. **Errori.** Programma più grande della memoria: va rifiutato con un messaggio, mai troncato. Programma che non finisce: serve un limite di cicli. Chi farà il lavoro deve provare tutti e due.
3. **Sicurezza.** Il programma del cliente gira nel suo account AWS, come il chip. Nessun rischio nuovo.
4. **Flusso e casi limite.** Test da 16 secondi con 42 minuti di compilazione: il guadagno sparisce se il chip cambia a ogni prova. **Corretto:** aggiunto nella risposta.
5. **Qualità.** Nessun codice di prodotto. I due programmi di conto non hanno parti in comune, tranne gli ingressi.
6. **Prove.** Manca la prova che decide: firmware più banco sul motore vero, contro Verilator. La dà la tappa 7 su lr10. OpenTitan non serve a questo: i suoi test, con Verilator, durano 3 e 14 minuti nei due casi misurati.
7. **Prestazioni.** Il 5,5× vale su lr10. Su OpenTitan non c'è nemmeno una stima. Scritto in cima ai dettagli.
8. **Osservabilità.** Le foto dello stato sono già nel piano (N1, N2).
9. **Lancio.** La frase del sito non cambia.
10. **Lungo periodo.** Scelta reversibile: niente si butta. L'altro motore si può fare dopo.
11. SKIPPED (no UI scope).

## Risultati
Trovati in questa lettura e corretti subito, prima dei revisori esterni: 0 critici, 2 alti, 3 medi. Le frasi citate non ci sono più.

| Gravità | Trovato | Esito |
| --- | --- | --- |
| alto | la frase sul risparmio del 48% sembrava misurata contro VCS: è "se andiamo 5,5 volte quello che usa oggi" | corretto |
| alto | "contro VCS siamo i veloci" detto come un fatto | corretto: "contiamo di essere" |
| medio | la proposta era già in `COSTO-CLIENTE.md` e non era detto | corretto |
| medio | compilazione di 42 minuti assente dalla risposta | corretto |
| medio | driver diviso in due casi solo nei dettagli | corretto |

## Dopo i revisori esterni
La proposta di partenza, "vendere prima i test con software sul chip", è stata ridotta a un criterio dentro il piano. I tre giri hanno mostrato, con i dati del repository, che i test da 2 ore non convengono su 8 FPGA e che quelli di OpenTitan si fanno in pochi minuti con Verilator.

## Decisione
Alternativa A. Accettata da Mirco il 27/12/2026, con un secondo bersaglio sullo stesso motore: chi non ha un emulatore o ce l'ha sempre occupato (`../RISPOSTA.md`).
Voce esterna: `02-revisore-esterno.md`.

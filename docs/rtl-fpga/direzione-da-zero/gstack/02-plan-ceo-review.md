# plan-ceo-review: questa idea contro VCS, tutte e due da zero (27/12/2026)

gstack 1.115.0.0, skill `plan-ceo-review`, seguita a mano, lettura strategica, modo HOLD SCOPE: si sceglie una direzione, non si progetta codice. Oggetto: `../RISPOSTA.md` e `../DETTAGLI.md`.

## 0A. Premesse
| Premessa | Esito |
| --- | --- |
| Il nostro motore non conta | **violata nella prima stesura, corretta:** "niente ore di attesa" era il vantaggio del nostro tipo di motore. Ora i due tipi sono separati. Il 5,5× compare solo nelle date |
| Con un altro motore l'idea diventa forte | **non confermata:** la velocità c'è, ma ce l'hanno anche gli altri |
| VCS è dimostrato | **falsa:** nessuna misura contro VCS, e il 5,5× contro Verilator non la sostituisce. Scritto in cima alla risposta |

## 0B. REALITY
| Voce | Esito |
| --- | --- |
| premise-table | pass |
| already-done | finding: l'altro motore era già in `../../direzione-pre-silicon/`, ma in un paragrafo. Qui ci sono aziende, taglie, prezzi, concorrenti e mercato |
| binding-decisions | pass: nessun contatto con clienti, 0 € AWS, nessun codice di prodotto, 5,5× e 5× VCS non toccati |
| numbers | pass: `calc.py` e `calc.awk` uguali su 32 righe |

## 0C. Fra 12 mesi
```
OGGI --> VCS: misure dal 13/02 --+--> 5,5x entro il 16/04: prodotto, poi prova contro VCS dal primo cliente
                                 +--> no: decide Mirco; proposta = chip del cliente dal browser (35-65 giorni)
```

## 0D. Confronto
| Criterio | Questa idea | VCS | Chi vince |
| --- | --- | --- | --- |
| Aziende AI indipendenti che nominano lo strumento | 35 | 44 contando chi usa UVM, 11 contando i nomi | dipende da come si conta |
| Mercato | 1.500 + 216 M$, il grosso non raggiungibile | circa 560 M$ prima del 2021, solo i test lunghi | non si può dire |
| Prova che qualcuno paga | tre startup hanno affittato, da venditori grandi; una ha chiuso nel 2021 | chi usa VCS paga licenze | pari: nessuno ha pagato un nuovo venditore |
| Concorrenti | emulatori, scheda, FireSim, Oboe, Zero ASIC | VCS, Xcelium, emulatori, GEM, Verilator | pari |
| Differenza | comodità; il prezzo solo contro chi compra | attesa breve solo con un motore da dimostrare | pari |
| Rischio tecnico | medio: altri lo fanno, noi mai | alto | **questa idea** |

**Esito: nessuna vince in modo chiaro.** La prima stesura diceva "vince VCS": il revisore ha mostrato che il confronto usava filtri diversi per le due colonne.

## 0I. Quando si scopre di più
07/01 il controllo sulla carta; 13/02 o 16/03 la prima misura; 16/04 la decisione. Se un cliente paga, solo chiedendo.

## Sezioni 1-11
1. **Architettura.** Per la prima versione: chip in Verilog, adattamento di memorie e orologi, sintesi, FPGA, accesso dal browser. Il pezzo che si rompe prima è l'adattamento.
2. **Errori.** Un chip che non ci sta o non chiude i tempi va detto subito al cliente, prima delle ore di sintesi.
3. **Sicurezza.** WARNING: il progetto del chip di un cliente starebbe da noi e altri lo userebbero dal browser. Per VCS invece gira nel suo account AWS. Va contato come ostacolo alla vendita.
4. **Casi limite.** Chip con HBM o con parti analogiche: fuori dalla prima versione.
5. **Qualità.** Nessun codice di prodotto. I due programmi di conto hanno in comune solo gli ingressi.
6. **Prove.** Manca quella che decide: un cliente che paga. Vale per tutte e due.
7. **Prestazioni.** I TOPS per FPGA vengono da un solo circuito. Con il minimo provato da altri, in una FPGA stanno 2 aziende e non 4: scritto nella risposta come intervallo.
8. **Osservabilità.** n/a.
9. **Lancio.** Nessuna frase del sito cambia.
10. **Lungo periodo.** Scelta reversibile: non si butta niente e l'idea ha una data in cui si riguarda.
11. SKIPPED (no UI scope).

**Verdetto:** non si può ancora dire. Non cambiare adesso, tenere questa idea come prima riserva fino al 16/04. Deciso da Claude, da rivedere.

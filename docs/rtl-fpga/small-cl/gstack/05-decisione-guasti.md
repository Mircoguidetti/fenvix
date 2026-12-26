# gstack `plan-eng-review` su `DECISIONE-GUASTI-26-12.md` (26/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i fatti del foglio contro GitHub, i log e i tre rami (comandi eseguiti due volte: qui e dal revisore).
- **NON verificato:** la data dell'innesto della parte B; la durata di una parte dei 305 guasti su GitHub.
- **Passi della skill:** la skill è stata seguita in forma breve, come chiesto dal coordinatore. Saltati aggiornamento di gstack, telemetria, ricerca sul web (niente tecnologia nuova), registro e lista JSONL (il risultato è questo file), domande a Mirco (le scelte sono "decise da Claude, da rivedere"; l'annullamento resta a lui).

## Sezioni
- **Ampiezza:** nessun file di codice, nessuna classe nuova. Accettata così.
- **Righe di realtà:** premesse, numeri e decisioni vincolanti controllati. Decisioni che valgono: 14 stadi, zero spese, si annulla solo con il sì di Mirco. "Già fatto": la stessa prova gira già sul circuito nuovo (corsa 52000612727), trovato dal revisore.
- **Architettura:** la dipendenza vera è circuito, poi programmi di prova, poi corsa lunga. Oggi la corsa lunga è partita prima degli altri due.
- **Codice:** un rilievo medio. Il limite di 350 minuti ha fermato 2 parti su 8: da sistemare prima di rilanciare (passo 5).
- **Prove:** 3 bit non visti solo qui, che entrano nel passo 4. Fermarsi non lascia un buco silenzioso: le prove lunghe restano obbligatorie prima di chiedere il sì alla spesa.
- **Prestazioni:** A occupa 4 macchine circa 2 giorni, B 10-25 ore, C zero.
- **Fuori:** innesto della parte B, prove di `exchange-hidden-faults`: di altri thread.

```
corsia (fatta) -> parte B -> prove nuove dello scambio -> registrazioni small-cl -> prove lunghe -> si' di Mirco -> sintesi
                                                                                    ^ oggi girano qui, sul circuito di prima
```

## Esito per le due domande
1. **Sì**, le 102 parti una volta sola, sul circuito nuovo.
2. **Ci si ferma**, appena Mirco dice sì all'annullamento, senza aspettare la fine delle 4 in corso: quando una finisce ne parte subito un'altra.

## Revisore esterno
**Giro 1** (revisore nuovo, solo file e domande): **PULITO**, 0 critici, 0 alti, 2 medi, 2 bassi. Stesse risposte: sì alla 1, fermarsi alla 2.
| Voto | Rilievo | Esito |
| --- | --- | --- |
| medio | la stessa prova gira già sul circuito nuovo e il foglio non lo diceva | aggiunto, fatto 6 |
| medio | "quasi niente resta valido" è troppo: 176 guasti sono in file che non cambiano; manca la strada "solo le parti valide" | aggiunta, con il motivo per cui non basta |
| basso | 48 parti costano fino al 67% in più | scritto, passo 5 |
| basso | attesa in cerchio con `exchange-hidden-faults` | sciolta, passo 2 |

**Giro 2** (altro revisore nuovo, sul foglio corretto): **PULITO**, 0 critici, 0 alti, 1 medio, 1 basso. Nessuna attesa in cerchio.
| Voto | Rilievo | Esito |
| --- | --- | --- |
| medio | i due elenchi differiscono di almeno 14 bit, non di 3: mancavano quelli non visti solo dallo scambio | corretto, fatto 6 |
| basso | saltare i bit già non visti dallo scambio darebbe un elenco troppo lungo | corretto, passo 5: si chiedono una volta |

Queste due ultime correzioni ripetono il numero e il rimedio scritti dal revisore; non sono state rilette da un terzo.

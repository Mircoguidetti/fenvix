# Revisione gstack plan-ceo-review del memo `docs/memos/strumenti-agenti-nuovo-filtro-14-12.md` (14/12/2026)

Modo: HOLD SCOPE (dagli argomenti del passo). Profondità: solo strategia. Ai punti di approvazione: raccomandazione
scelta, "deciso da Claude, da rivedere". Telemetria spenta. Codex non installato: revisore esterno = istanza nuova di
Claude (solo file e domanda).

## Verifica del sistema
Ramo `claude/agenti`; nessuna pull request. Memo vicini: `strumenti-agenti-copia-14-12.md` (stesso giro, vecchio
filtro, superato), `copia-prodotto-angolo-14-12.md` (Blacksmith, altro thread). Il nuovo memo non rifà Blacksmith.

## 0A. Premesse
| Affermazione | Ricevuta | Esito |
|---|---|---|
| Arize comprata per 915 M$ | Z9008 r.13 | verificata |
| ARR Arize circa 40 M$ | Z9_calcoli.out §1 | deduzione, dichiarata |
| Langfuse non opera installazioni dei clienti | Z9027 r.47 | verificata |
| Gestirlo in casa non è gratis; ClickHouse "needs an owner" | Z9047 r.45, r.51 | verificata |
| 3 partner approvati, nessuno in Europa | Z5003 | verificata |
| ClickHouse Private: solo sopra 2 TB, gestione al cliente | Z5006 | verificata |
| CodeRabbit oltre 100 M$ di ARR | Z4001 r.21 | verificata |
| Copilot review solo su Azure DevOps Services | Z8012 r.30-37 | verificata |
| E2B circa 120 M$ | G2005 r.34 | verificata |
| Clienti regolati UE spendono per gestire Langfuse in casa | nessuna | **non verificata** (unverified=1) |
| DKB, Trade Republic, Merck usano Langfuse in casa | Z5004 (solo "usano") | **non verificata** (unverified=2) |

## 0B. Righe di realtà
- REALITY: premise-table finding unverified=2 (spesa; installazione in casa dei clienti nominati) memo "NON verificato"
- REALITY: already-done pass nessun memo precedente su Langfuse gestito (`grep -il langfuse docs/memos`: solo i due memo del giro Z)
- REALITY: surface-check n/a nessun comando o interfaccia
- REALITY: binding-decisions finding cambio di idea = decisione di Mirko (CLAUDE.md, Autorizzazione 3): scritto nel memo
- REALITY: numbers pass prezzi e ARR letti nelle fonti; calcoli Z6-Z9 in Python e awk
- REALITY: deferred-asks pass nessuna issue collegata
- REALITY: pr-count n/a nessuna pull request

## 0C. Dove porta
```
  OGGI                                   QUESTO MEMO                              FRA 12 MESI (se le verifiche reggono)
  primo passaggio: quasi tutto      ->   3 coppie con lo stesso angolo       ->   Langfuse/Phoenix gestito in casa per
  scartato con il filtro sbagliato       ("in casa del cliente regolato UE")      primi clienti regolati, poi sandbox e gateway
```

## 0E/0G/0I
HOLD SCOPE. Interrogazione temporale (chi fa le verifiche): ora 1, elenco House Mates di ClickHouse e casi cliente;
ore 2-3, gare (Consip IA, TED); ore 4-5, ore di manutenzione dichiarate; ore 6+, soglie fissate prima di contare.

## Sezioni 1-10 (strategia)
1. Architettura: il prodotto è software che gestisce un'installazione altrui nei server del cliente. Rischio: diventa
   consulenza. Scritto nel memo (domanda "È solo un servizio di persone?").
2. Errori e recupero: una migrazione fallita dentro una banca è il guasto peggiore; chi costruisce deve provare
   migrazioni reversibili (es. v3 → v4). Da scrivere nel piano tecnico, se Mirko dice sì.
3. Sicurezza: accesso ai server del cliente; serve un modello senza accesso permanente. Da piano tecnico.
4. Casi limite: **MEDIO**: il memo nominava DKB, Trade Republic, Merck come clienti dell'angolo, ma la fonte dice solo
   che usano Langfuse, non dove. Corretto ("se in cloud o in casa non è scritto").
5. Qualità: nessun codice. Nessun problema.
6. Test: le verifiche gratuite e il KILL/CONTINUE sono il test. Nessun problema.
7. Prestazioni: n/a. Nessun problema.
8. Osservabilità: n/a. Nessun problema.
9. Rilascio: servono i sì di Mirko (cambio di idea). Scritto.
10. Traiettoria: **MEDIO**: dipendenza da ClickHouse, proprietario di Langfuse, che potrebbe vendere la gestione in
    casa. Verificato con una fonte nuova [Z5006]: oggi ClickHouse Private lascia la gestione al cliente, solo sopra
    2 TB di memoria, con posti limitati. Scritto nel memo ("Cosa lo chiude").
11. Design: SALTATA (nessuna interfaccia).

## Esito della skill
Rilievi propri: 0 alti, 2 medi, corretti nel memo. Revisore esterno: giri nel memo, sezione "Revisione".

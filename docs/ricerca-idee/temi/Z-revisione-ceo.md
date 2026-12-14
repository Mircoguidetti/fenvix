# Revisione gstack plan-ceo-review del memo `docs/memos/strumenti-agenti-copia-14-12.md` (14/12/2026)

Modo: HOLD SCOPE (dagli argomenti del passo: si rivede il verdetto, non si allarga). Profondità: solo strategia (il
memo non progetta codice). Ai punti di approvazione: raccomandazione scelta, "deciso da Claude, da rivedere".
Telemetria di gstack: spenta. Codex non installato: revisore esterno = istanza nuova di Claude (solo file e domanda).

## Verifica del sistema
- Ramo `claude/agenti`; nessuna pull request. Office-hours registrato in `istruzioni-giroZ.md`. Memo vicini letti:
  `copia-prodotto-angolo-14-12.md` (giro W, Blacksmith), `piattaforma-costi-alla-bumble.md`. Il nuovo memo non li
  contraddice e non rifà Blacksmith.

## 0A. Premesse (affermazione, ricevuta, esito)
| Affermazione | Ricevuta | Esito |
|---|---|---|
| Protect AI 634,5 M$ | Z3011 r.3939-3948 | verificata |
| Lakera circa 190 M$ netti in contanti | Z3010 r.213 | verificata |
| Prompt Security 133,6 M$ in contanti più azioni | Z3004 r.690-701 | verificata |
| Bozza AgID: lista delle operazioni autorizzate e controllo di emergenza | Z3030 r.1875-1880 | verificata (è una bozza) |
| Qualifica ACN per i privati: 60 + 15 giorni, esito non scontato | Z4019 r.250-270 | verificata (fonte secondaria) |
| Legge 132/2025 senza soldi nuovi | Z3029 r.665-668 | verificata |
| § 393 SGB V: C5 e sede in Germania | Z3022 r.33-41 | verificata |
| Costi C5 | Z3015 r.138-159 | verificata (fonte secondaria) |
| Apideck: gestionali italiani "not yet supported" | Z1006 r.24-31 | verificata |
| Zucchetti: collegamento con il partner | Z1047 r.220 | verificata (pagina di un terzo, N2F) |
| La PA spende per controllare agenti | nessuna | **non verificata** (unverified=1) |
| Un'azienda nuova ottiene il contratto TeamSystem/Zucchetti | nessuna | **non verificata** (unverified=2) |

## 0B. Righe di realtà
- REALITY: premise-table finding unverified=2 (spesa PA; contratto gestionali) memo "Cosa NON ha verificato"
- REALITY: already-done pass nessun memo precedente su sicurezza agenti nella PA (`grep -il "ACN" docs/memos`: solo questo)
- REALITY: surface-check n/a nessun comando o interfaccia
- REALITY: binding-decisions finding cambiare idea è decisione di Mirko (CLAUDE.md, Autorizzazione 3): scritto nel memo
- REALITY: numbers pass prezzi d'acquisto letti nei documenti SEC e nei comunicati; calcoli Z1-Z4 in Python e awk
- REALITY: deferred-asks pass nessuna issue collegata
- REALITY: pr-count n/a nessuna pull request

## 0C. Dove porta
```
  OGGI                              QUESTO MEMO                          FRA 12 MESI (se le verifiche reggono)
  giro W: nessuna coppia passa  ->  3 coppie "prodotto USA + cliente  ->  servizio qualificato ACN di controllo
  il filtro 1                       regolato UE", difesa = regola        delle azioni degli agenti, primi enti
```

## 0E/0G/0I
HOLD SCOPE dagli argomenti. Interrogazione temporale (chi fa le verifiche): ora 1, accesso al catalogo ACN; ore 2-3,
ricerca di gare sugli agenti AI (portali degli acquisti pubblici); ore 4-5, capire se i servizi installati in casa
sono fuori dall'obbligo; ore 6+, soglie decise prima di contare.

## Sezioni 1-10 (a livello di strategia)
1. Architettura: il prodotto sarebbe un servizio cloud qualificato, quindi su un'infrastruttura già qualificata
   [Z3006]: dipendenza da un fornitore. Scritto nel memo (righe sulla qualifica). Nessun altro problema.
2. Errori e recupero: il proprietario della verifica deve dimostrare che "controllo delle azioni" è chiesto nei
   documenti di gara veri e non solo nella bozza AgID. Nel memo (verifiche 2 e 3).
3. Sicurezza: un servizio che può fermare agenti della PA è un bersaglio; la qualifica lo richiede comunque. Nessun
   rilievo nuovo.
4. Casi limite: l'ente usa agenti dentro Azure OpenAI del PSN e non vuole un altro fornitore. **ALTO**: il memo non
   diceva che chi è già qualificato (PSN con Azure OpenAI in catalogo [Z5001 r.1294-1299, r.1623-1630]) può
   aggiungere il codice in settimane, quindi la regola difende solo dai nuovi arrivati. Corretto (memo, "Il limite
   più serio della coppia 1").
5. Qualità: nessun codice. Nessun problema.
6. Test: le verifiche gratuite e il KILL/CONTINUE sono il test del verdetto. Nessun problema.
7. Prestazioni: n/a a livello di strategia; nessun problema.
8. Osservabilità: nessuna. Nessun problema.
9. Rilascio: servono i sì di Mirko (cambio di idea; certificati ISO = spesa). Scritto.
10. Traiettoria: **MEDIO**: il prodotto da copiare (filtri di prompt) non è lo stesso del modo diverso (controllo delle
    azioni); i soldi provati sono di un prodotto vicino. Scritto nel memo come limite ("Perché i grandi non lo fanno
    oggi: non trovato"); da tenere presente.
11. Design: SALTATA (nessuna interfaccia).

## Esito della skill
Rilievi propri: 1 alto (corretto nel memo), 1 medio (scritto). Revisore esterno: giri nel memo, sezione "Revisione".

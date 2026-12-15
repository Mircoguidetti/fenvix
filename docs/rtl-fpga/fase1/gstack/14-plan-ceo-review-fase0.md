# gstack plan-ceo-review: documento della fase 0 rivisto (FASE0-crediti-quota.md)

- Skill: gstack `plan-ceo-review` 1.111.7.0, bersaglio: `docs/rtl-fpga/FASE0-crediti-quota.md` dopo le quattro
  correzioni chieste dal piano v4 (sezione 6, fase 0). Modo: **HOLD SCOPE** (correggere, non allargare: la fase 0 è
  "solo carta", piano v4 sezione 3). Decisioni "deciso da Claude, da rivedere".
- Nota: il documento è nella cartella della fase 0 (`docs/rtl-fpga/`), non della fase 1; questo thread fa le fasi
  0, 1 e 2 per decisione di Mirco (messaggio del 15/12), quindi il rapporto sta qui con gli altri.

## Verifica di sistema

`git log`: nessun altro thread ha toccato il documento oggi (`git log origin/claude/agenti --since=2026-12-15 --
docs/rtl-fpga/FASE0-crediti-quota.md`: vuoto). Nessun TODOS.md nel repo. Letti CLAUDE.md, PIANO-v4 sezione 6.

## Step 0

- 0A Premessa. Il problema vero non è "trovare crediti" ma "non restare bloccati dalle quote quando arriva la fase
  3a". Il documento ora lo dice: le due domande partono il giorno in cui esiste l'account. Premessa giusta.
- 0B Cosa esiste già. Testi di domanda F2 già scritti; conti dei crediti in `piano-v4/costi_v4.py` (rilanciato oggi,
  stessi numeri: 1.660,27 / 1.568,15 / 646,92 €). Il vecchio `fase0/crediti.py` è superato e il documento lo dice.
- 0C Stato ideale a 12 mesi: account con budget e blocchi, quote concesse, nessuna sorpresa di spesa. Questo documento
  porta fino a "account e domande inviate".
- 0D Alternative per l'account: (a) lo crea Mirco con la guida (scelta: AWS chiede carta e telefono, e creare account è
  un passo di Mirco per CLAUDE.md); (b) lo crea Claude: impossibile e vietato. Per l'invio delle domande: Mirco dalla
  console, oppure Claude con accesso dato da Mirco: tutte e due col suo sì.
- 0E Modo: HOLD SCOPE. 0I Interrogazione nel tempo: ora 1 Mirco crea l'account; ora 2 invia le domande; giorni dopo
  arrivano le risposte; la catena B-F scatta solo se la risposta è bassa.

## Sezioni 1-11 (rilievi)

1. Architettura (ordine dei passi): corretto; l'ordine "società? → account → domande" è scritto in fondo. Nessun
   problema.
2. Errori e recupero: [P2] il documento non diceva cosa fare se l'email di attivazione non arriva entro 24 ore.
   Disposizione: accettato come limite noto; la pagina AWS dice "fino a 24 ore"; non si aggiunge testo (scope HOLD).
3. Sicurezza: [P1] chiavi dell'utente root: il documento dice di non crearle e di usare un utente separato con
   permessi minimi più avanti; MFA consigliata. Nessun dato privato nei testi delle domande. Nessun problema aperto.
4. Casi limite dei dati: crediti non sommabili e IVA prima dei crediti: dichiarati come ipotesi. Nessun problema.
5. Qualità del testo: numeri con etichetta; fonti con link. Nessun problema.
6. Test: la verifica vera dei crediti è il primo addebito coperto (scritto). Nessun problema.
7. Prestazioni: n/a (documento).
8. Osservabilità: budget con avviso a 10 € e azione di blocco, rimandato alla 3a (dove si spende). Nessun problema.
9. Rilascio: niente viene inviato da questo thread. Nessun problema.
10. Traiettoria: catena F2 e catena Standard sono quelle del piano v4, citate, non riscritte.
11. Interfaccia: n/a.

## Righe di realtà

| riga | esito | ricevuta |
|---|---|---|
| premise-table | pass, unverified=0 | numeri dei crediti: `lab/rtl-fpga/piano-v4/risultato_costi_v4.txt:12-14` (rilanciato oggi); quota Standard 5 vCPU e codice `L-1216C47A`: pagina quote EC2 riletta oggi; passi d'iscrizione: pagina AWS riletta oggi |
| already-done | pass | nessun commit di altri sul documento oggi |
| surface-check | pass | nomi delle quote e codici letti sulla pagina AWS (`L-74FC7D96`, `L-1216C47A`) |
| binding-decisions | pass | CLAUDE.md: account, chiavi e invii sono di Mirco; il documento non li fa |
| numbers | pass | `[measured: costi_v4.py rilanciato]` per i conti (che sono STIMATI); +0,8/+4,6/+16,0 g da `quota_standard.py` (piano v4) |
| deferred-asks | pass | piano v4 fase 0 chiede 4 punti: tutti e 4 presenti |
| pr-count | pass | nessuna PR |

## Voce esterna

Revisore indipendente (altra istanza di Claude, solo file e domanda): esito sotto, nel registro.

## Esito

HOLD SCOPE, 0 rilievi aperti della skill. Stato: in attesa del revisore esterno.

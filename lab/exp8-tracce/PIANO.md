# Prova 5 (calcolo): quanto tempo le sandbox passano in ogni tipo di attesa, su tracce vere

Deciso da Claude, da rivedere. Nasce dalla revisione CEO del 13/12 (`docs/memos/agenti-revisione-ceo-13-12.md`).

## Cosa vendiamo e a chi (una riga)
Liberare la RAM delle sandbox degli agenti AI mentre aspettano (il modello o l'utente), ad aziende che fanno girare quelle sandbox sui propri server.

## Domande
1. Di tutto il tempo in cui una sandbox è accesa, quanta parte è attesa dell'umano, attesa del modello, esecuzione di strumenti, se la sandbox si spegne dopo T minuti di inattività (T = 5, 15, 30, mai)?
2. Quanto preavviso c'è prima che la sandbox serva di nuovo:
   - dopo un messaggio dell'utente, il tempo fino alla prima chiamata a strumento;
   - dopo un risultato di strumento, il tempo dal primo segnale di uscita del modello (testo o ragionamento) alla chiamata a strumento.

## Dati
TraceLab (UW, licenza CC BY 4.0), file `syfi_coding_trace.jsonl.gz` dell'ultima release (scaricato il 13/12, sha256 che inizia con 11ce51ec0a25e3d1d95b), 357 mila giri da 43 sviluppatori, Claude Code e Codex in locale. Fuori dal repo: `/home/user/dati_tracelab`.

Limite noto: sono sviluppatori con agenti in locale, non piattaforme che ospitano sandbox (app builder). La distribuzione delle pause umane può essere diversa.

## Cosa si conta
- Sessione = session_id. Tempo acceso della sandbox = da primo a ultimo evento della sessione, con le pause umane tagliate a T (dopo T la sandbox si spegne e non costa RAM).
- Attesa umano = da fine dell'ultima attività (ultimo evento di uscita del modello o ultimo risultato di strumento) al messaggio successivo dell'utente.
- Esecuzione strumento = da emitted_at a result_at.
- Attesa modello = il resto del tempo dentro un giro (dall'ingresso del giro all'ultima uscita del modello).
- Due metodi indipendenti: (1) per giri; (2) spazzata degli eventi ordinati di ogni sessione, intervallo per intervallo.

## Previsioni (scritte prima)
- Senza spegnimento, l'umano > 85% (come TraceLab).
- Con T = 15 min l'umano scende al 40-70% del tempo acceso.
- Preavviso dopo messaggio dell'utente: mediana 3-8 s.

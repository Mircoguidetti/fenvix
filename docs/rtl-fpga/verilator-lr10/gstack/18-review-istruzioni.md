# 18. Review delle istruzioni di lancio: `COME-SI-LANCIA.md` (24/12/2026)
Skill gstack `review` completa, con `--all-specialists` (l'unico specialista è `cross-cutting`). La sua lista l'ha seguita lo stesso revisore, senza altri agenti; il revisore esterno è un passo a parte. AWS mai chiamata; `launch.sh` eseguito solo con `FNX_SOLO_USERDATA=1` e HOME temporanea; `collect.sh` provato con un finto `aws`.

**Critici 0, alti 0, medi 0, bassi 4.** Nessuno impedisce il lancio.

1. **BASSO, riga 12: non dice che la raccolta può restare in attesa 10 minuti.** Prova: a 35 minuti, con la misura in corso, `collect.sh` scrive "attendo la fine della corsa (al più 10 min)" e fa 20 giri da 30 secondi prima di "NON ANCORA FINITA". Chi legge può crederlo bloccato. Basta aggiungere "può aspettare fino a 10 minuti".
2. **BASSO, riga 28: "o non ha acceso niente, o dice lui che cosa fare" salta un caso.** Prova: `launch.sh`, righe 110 e 133: accende, poi scrive "ERRORE: ... termino la macchina" e la spegne da solo. In quel caso qualcosa si è speso: circa 1 € per 15 minuti (STIMATO). Basta aggiungere "o l'ha già spenta da solo".
3. **BASSO, riga 12: "se non è finita non tocca niente" ha due eccezioni.** Prova: con 35 minuti e nessuna riga della corsa, il finto `aws` riceve `terminate-instances` e lo script scrive "SPENGO COMUNQUE: la corsa non è mai partita, dopo 35 min". L'altra (`collect.sh`, riga 59) è una macchina accesa da più di 345 minuti. È voluto e protegge la spesa.
4. **BASSO, righe 3 e 26: 22,39 € è scritto come limite certo, ma è STIMATO.** Prova: `cost.py`, riga 1, "Cost of the run (ESTIMATED)", con cambio fisso a 1,0855 $ per euro. Basta aggiungere "(STIMATO)".

**Tornano:**
- **Comandi:** sintassi giusta, solo caratteri semplici. Il primo, preso dal documento, scarica `launch.sh` e prepara la c8a.16xlarge (tetto 330 min, avvio 15 min). Il secondo è lo stesso che stampa il lancio.
- **Commit:** 6adb4a37 è su `origin/claude/agenti`. Gli 11 file scaricati da GitHub rispondono 200 e sono identici a quelli locali.
- **Tempi:** 35 min = 25+10; 2 ore = 120; 4 ore e 50 = 290; 5 ore e 30 = 330; durata 2-3 ore come nel piano.
- **Costi:** 3 ore 11,68 €; massimo 22,39 € su 345 minuti; 3,89 € l'ora. `cost.py` e `cost.awk` danno lo stesso risultato.
- **Raccolta, con il finto `aws`:** preparazione fallita, spegne subito; misura finita, stampa i risultati e spegne; macchina già cancellata, stampa quello che AWS dà ancora e cancella l'allarme.
- **Il sì:** nella chat c'è il "Si" di Mirco alle 14:47:26 UTC. Che valga per la c8a lo dice il coordinatore; le cifre sono quelle della scheda.

**Non provato qui:** accensione, allarme e spegnimento veri, perché AWS non si poteva chiamare.

Pre-Landing Review: 4 issues (0 critical, 4 informational). Gate edits: none: revisione in sola lettura, nessun controllo allentato.

PULITO

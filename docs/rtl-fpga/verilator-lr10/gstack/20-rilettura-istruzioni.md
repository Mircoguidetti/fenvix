# 20. Rilettura delle istruzioni di lancio (24/12/2026)
Revisore esterno nuovo, solo lettura: `COME-SI-LANCIA.md` contro `launch.sh`, `collect.sh`, `limits.sh`, `on_machine.sh`. Eseguito solo `cost.py`; AWS mai chiamata, script di lancio e raccolta mai eseguiti.

**Critici 0, alti 0, medi 0, bassi 1.**

1. **BASSO, riga 28: le tre possibilità dopo un ERRORE non coprono un caso raro.** Prova: `launch.sh` riga 91. Se AWS accende la macchina ma il suo nome non si legge, lo script esce senza spegnerla e senza dare un comando: scrive di cercarla in EC2 > Istanze e terminarla. L'allarme esterno non c'è ancora (riga 103), resta lo spegnimento interno dopo 5 ore e mezza. Il messaggio a schermo è giusto e "incolla il testo in chat" vale anche qui, quindi non blocca. Basta scrivere "o scrive che cosa fare" al posto di "o scrive il comando da lanciare".

**Torna:**
- Comandi: commit su `origin/claude/agenti`; `launch.sh`, `collect.sh` e `limits.sh` scaricati da GitHub sono identici ai locali. Il comando 2 è quello che stampa il lancio.
- Tempi: attesa 30 x 30 s = 15 min; raccolta 20 x 30 s = 10 min; 35 = 25+10; 120, 290 e 330 min.
- Costi c8a (IVA compresa): 35-45 min 2,27-2,92 €; 1 ora 3,89 €; 3 ore 11,68 €; massimo 22,39 € (345 min).
- Seconda misura se si rilancia dopo la raccolta: vero, le macchine già cancellate non contano (`launch.sh` riga 61).

**Non provato:** il comportamento vero di AWS e la durata di 2-3 ore, che il foglio dà come STIMATO.

PULITO

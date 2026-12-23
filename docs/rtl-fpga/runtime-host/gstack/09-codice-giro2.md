# Codice del nucleo, giro 2 (23/12/2026, commit defe650e)

Skill gstack `review` completa, tutti gli specialisti; revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non c'è).
Voti critici / alti / medi / bassi: **gstack 0 / 0 / 0 / 3 PULITO**, **esterno 0 / 0 / 1 / 4 PULITO**. C'è un medio: corretto, e si rifà il giro.

Sezioni della skill non fatte: voce esterna (Codex non c'è, l'ha sostituita il revisore esterno), PR, rete, classi di approvazione (vuole `origin/<base>`).

| Chi, voto | Rilievo (provato) | Correzione |
| --- | --- | --- |
| esterno MEDIO 1 | se la memoria finisce in uno degli ultimi quattro posti dell'apertura, `fnxrt_avvisi` dà memoria mai scritta e legge oltre la fine (AddressSanitizer: `heap-buffer-overflow`) | il testo si scrive subito dopo aver preso la memoria; `prova_memoria` legge gli avvisi dopo ogni apertura fallita |
| esterno B2 | nessuna prova fa una fotografia oltre il ciclo 2^32 | in `prova_confini`, e il guasto è in `MIRATI` |
| esterno B3 | `concat` con molti argomenti e nomi lunghissimi non provati | `concat` fino a 32 argomenti nelle sequenze, un nome da 5.000 caratteri |
| esterno B4 | una fotografia con valori troppo larghi e lo sha256 rifatto era accettata | `fnxrt_foto_leggi` controlla tutte le larghezze (`FNXRT_EFILE`), con la prova |
| esterno B5 | salvare `z` cancella un file che si chiama `z.tmp`, senza dirlo | scritto in `fnx_rt.h` |
| gstack B1 | 4 guasti "che nessuna prova può prendere" si possono prendere; una voce valeva anche per le righe scritte uguali | aggiunte le prove, tolte le voci; ogni voce dice quale delle righe uguali è |
| gstack B2 | commento ambiguo in `fnx_strada.h` | riscritto |
| gstack B3 | 1.071 guasti nei documenti, 1.070 nel programma | il numero si scrive dal conto finale |

**Che cosa hanno provato loro e regge (RIPORTATO):** gstack: 3.000 sequenze da 60 azioni con semi nuovi, 6.000 documenti rovinati su una strada sua in C, 56.214 nodi ricalcolati con `ops.py`. Esterno, con strade e
riferimenti suoi: 1.266 programmi con circa 22.700 ricalcoli, 4.631 sequenze (130.192 corse), 100.000 file rovinati con la memoria che finisce a caso. 0 differenze, e nessun accesso sbagliato oltre al MEDIO 1.

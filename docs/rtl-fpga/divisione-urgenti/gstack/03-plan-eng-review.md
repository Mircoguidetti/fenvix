# Revisione tecnica del piano e dei programmi, giro 3 (23/12/2026)

**Esito: NON PULITO.** 0 critici, 0 alti, 1 medio, 1 basso. I due errori che fermavano la catena al giro 2 sono corretti: su un circuito finto la catena arriva fino al periodo e a `CONTROLLO: OK`.
Resta un punto dichiarato corretto che non lo è: la matrice per `otto.py`. Si sistema con una riga.

- **Skill:** gstack `plan-eng-review`: perimetro, architettura, qualità, prove, prestazioni. Non eseguiti: script di avvio, telemetria, domande, ricerca web, registro. La sezione lunga è stata letta nella versione modello (`review-sections.md.tmpl`), con le righe lunghe tagliate, non nel testo completo da 121 kB.
  Revisore esterno: lo lancia un altro.
- **Oggetto:** `PIANO.md` e i quattro programmi (impronte in fondo). Correzioni proposte, non applicate.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato:** i quattro programmi letti riga per riga; la catena intera su un circuito finto (400 registri, 64 contatori, 24 memorie con letture anticipate, 2.920 operazioni) in `/tmp/rg3`, fuori dal repo:
  `grafo.py` → `dividi_urgenti.py` (nuova e cieca) → `prepara_corta.py` (a0 e a1) → `ridividi.py` (semi 1, 2, 3) → `metti_div.py` → `insieme.py` → `controlla.py` → `limite.py`; `otto.py` con la matrice vera di a1.
- **NON verificato:** `rtl_quota.py` su queste cartelle; il tempo di `dividi_urgenti.py` sul Rocket (dopo 1 min 52 s usava 1,8 GB, senza aver finito il primo giro); se l'idea guadagna. Le divisioni nuove del Rocket sono in corso (`/tmp/u/n1.log`, `c2.log`): non ne ho visto il risultato.

## Rilievo MEDIO

### M1. La matrice di `prepara_corta.py` è ancora rifiutata da `otto.py` (B2 del giro 2, corretto a metà)
`prepara_corta.py` r. 103 stampa `vcpl 0` e `vcpl_senza_sposta 0`. `otto.py` r. 139 vuole numeri maggiori di zero: `if min(vcpl.values()) <= 0: raise ValueError`.
**Prova:** righe `coppie_da_*` di `/tmp/u/v/a1.log` più le due righe con 0: `MANCA: vcpl e vcpl_senza_sposta (interi positivi)`, uscita 2. Con 1 al posto di 0: uscita 0, `TX_NS 3559.7 7509.7`, cioè 890 e 1.878 cicli, quelli di oggi.
**Perché MEDIO:** senza `TX_NS` non c'è lo scambio X delle divisioni nuove (§3.6) e quindi non c'è il loro periodo. Si ferma con un errore, non dà un numero sbagliato.
**Correzione:** r. 103, `print('vcpl 1\nvcpl_senza_sposta 1')`, con la nota che è un segnaposto e che i margini stampati da `otto.py` non valgono.

## Rilievo BASSO

### B1. Con tre cieche su a0, il §4 non dice contro quale si decide
Il §3.5 fa compilare su a0 anche le altre due cieche; il §4 dice solo "contro la cieca".
**Controesempio:** su a0 la nuova fa −4 % contro la cieca scelta col km1 e −1 % contro un'altra cieca. Con la prima l'esito può essere "vale", con la seconda "basta cambiare seme".
**Correzione:** nel §4, "su a0 conta la cieca col periodo più corto fra quelle compilate".

## Le sezioni della skill
- **Perimetro:** accettato; quattro programmi piccoli, il resto si riusa. **Architettura:** i pezzi ora si attaccano, tranne M1.
- **Qualità:** niente altro di provato. **Prove:** la prova corta della catena, che mancava al giro 2, è stata fatta qui; non è nel repo.
- **Prestazioni:** `grafo.py` da solo, come dice la sua riga d'uso. **Guasti silenziosi:** nessuno trovato. **Lavoro in parallelo:** no.

## Punti

**Confermati** (prove sul circuito finto)
- Il conto svelto è giusto: km1, operazioni, parole in arrivo e operazioni urgenti rifatti in un secondo modo (con `dividi_fpga` a divisione fissata) sono uguali su tutte e 8 le FPGA, per la divisione di oggi, la nuova e la cieca.
  Sul Rocket, per la divisione di oggi, dà 34.865 parole (17.788 dalla FPGA 3), come A2, e km1 113.542, quello salvato in `/tmp/q/div/oggi.pkl`.
- Il guasto del §5 è rifiutato due volte: gruppo di memoria spezzato → `vertice spezzato: ('m', 'm0')` in `Grafo.blocco`, `pozzi dello stesso vertice in due FPGA` in `dividi_fpga`.
- I contatori di un pacco restano insieme: `prepara_corta.py` accetta la nuova e la cieca, e rifiuta una divisione che li separa.
- `prepara_corta.py` su a1 ridà i programmi di oggi: `uguale a a1: [True, … True]`, 20.165 parole (`/tmp/u/v/a1.log`).

**Corretti** (giro 2)
- gstack M1 ed esterno 1 (`grafo.py`): due chiamate, con controllo su metodo e numerazione; il grafo esce sul circuito finto (489 vertici) e sul Rocket vero (`/tmp/u/grafo.log`: 78.669 vertici, 145.720 iperarchi, 280 s).
- gstack M2 (divisione finta): dopo `metti_div.py`, `insieme.py`, `controlla.py` (`CONTROLLO: OK`) e `limite.py` girano. Senza, `insieme.py` dà ancora `no attribute 'core'`: il passo serve sempre.
- gstack B1 ed esterno 5a: righe d'uso giuste, provate come sono scritte.
- gstack B3 ed esterno 3: km1 stampato e salvato; le altre due cieche su a0 sono nel piano (resta B1 di oggi).
- gstack B4 ed esterni 2 e 4: il 3 % è controllato (r. 190); §5 e testa del programma dicono da dove vengono le 20.165 parole.
- gstack B5: "vale il primo che torna".

**Aperti:** M1 (è gstack B2 ed esterno 5b del giro 2) e B1.

Impronte (md5):
`PIANO.md` c1ea7532…, `dividi_urgenti.py` b4db7bcc…, `grafo.py` a04799be…, `metti_div.py` ff82f431…, `prepara_corta.py` aeedb793….

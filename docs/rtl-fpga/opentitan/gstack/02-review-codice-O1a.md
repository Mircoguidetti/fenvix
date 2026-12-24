# Revisione del codice di O1a (gstack `review` completa, tutti gli specialisti, 24/12/2026)

Skill 1.114.1.0 letta da una copia e seguita a mano, senza avvio, telemetria e correzioni. Oggetto: script di `lab/rtl-fpga/opentitan/` e `.github/workflows/opentitan.yml`. Esito: **PULITO**, 0 critici, 0 alti, 3 medi, 4 bassi. Tutti corretti.

| Voto | Rilievo provato | Correzione |
| --- | --- | --- |
| MEDIO | `measure.sh` usciva con 0 anche con FAIL o arresto, e i due confronti contavano quelle righe | uscita diversa da 0; i confronti scartano e nominano le righe senza PASS. Provato con simulatori finti |
| MEDIO | il carico di altri programmi durante la corsa non si vedeva | la riga stampa `host` e `others` |
| MEDIO | su GitHub "la più veloce" era senza profilo | `profile.sh`, e un secondo giro con quella versione |
| BASSO | `compare.awk` contava le righe senza statistiche e non rifaceva la colonna 5,5× | corretto |
| BASSO | un file tagliato nel registro spariva in silenzio | `images_from_log.py` si ferma |
| BASSO | in VCS la sorgente di casualità di CSRNG va a 15-20, qui a 120, e non era scritto | scritto in `compare.py` e nei risultati |
| BASSO | la macchina libera al 21° tentativo era rifiutata | corretto |

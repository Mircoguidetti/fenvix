# gstack review (completa, --all-specialists): tratto di codice rimasto senza `review`

- Skill: gstack `review` 1.111.7.0, "full review" con `--all-specialists`, 15/12/2026. Bersaglio:
  `git diff ff5aca0 967cd71 -- lab/rtl-fpga/fase1 docs/rtl-fpga/contratti` (correzioni fra il rapporto 13 e Q2c:
  lettore stretto del testo FNX-IR, banco con prove rosse, nomi delle memorie dal sorgente, avvisi H6; 13 file,
  574 righe aggiunte, MISURATO con `git diff --stat`). Questo tratto era passato solo dai revisori esterni: lo ha
  trovato il revisore della nota sulla stima.
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (registro).

Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting. Più l'audit dei casi limite.

| specialista | esito | rilievi |
|---|---|---|
| security, data-migration, design, state-machines, simplification | NO FINDINGS | 0 |
| performance | 1 CRITICAL | `_nome_nuovo` ricostruiva l'insieme dei nomi a ogni registro: O(R²), 32.000 registri 31 s (MISURATO dallo specialista) |
| audit casi limite | 2 CRITICAL, 2 INFO | colonne di CIRCT in byte lette come caratteri: con lettere accentate due memorie si scambiano il nome **in silenzio** (provato); lettore "stretto" che accetta `clock`/`modulo` ripetuti, uscite con lo stesso nome (una sparisce dal confronto), ingresso col nome del clock (provato); PicoRV32 non dichiara i 2 nomi mai confrontati in modo stretto; memoria da macro chiamata `mem` |
| api-contract | 3 INFO | stesse lacune del lettore e ordine delle righe; versione v0 cambiata senza alzare il numero; `mai_stretti` ignorato da `prova_pico.py` |
| testing | 3 INFO | nessuna prova negativa del lettore; avvisi controllati solo nel numero; due rami di controllo senza test |
| maintainability | 1 INFO | conteggio dei casi nel contratto vecchio |
| cross-cutting | lanciato dopo, sul codice corretto (vedi registro) | |

Giudizio del capo: nessun rilievo scartato.

## Correzioni

1. `fnx.py`: insiemi dei nomi tenuti aggiornati (O(1)); uscite con nome valido e unico; ingresso col nome del clock
   rifiutato. Lettore: ordine delle sezioni (modulo, clock, dichiarazioni, operazioni, next, memw, out), `modulo`
   obbligatorio e unico, `clock` unico. Nuovo `test/test_lettore.py`: 21 testi sbagliati rifiutati + 1 buono.
2. `converti.py`: `_nome_da_loc` legge il file in byte; se il nome della memoria non si trova nel sorgente (macro,
   codice generato) la conversione si ferma con un messaggio chiaro invece di usare `mem`. Test: `V_ACCENTI` in
   `test_memorie.py` (3000 cicli uguali, 2 memorie) e `memoria_dichiarata_da_una_macro` in `test_errori.py`.
3. `prova_pico.py`: stampa i nomi mai confrontati in modo stretto e fallisce se non sono quelli dichiarati
   (`pcpi_insn`: `WITH_PCPI ? ... : 'bx`; `trace_data`: `'bx` senza trace).
4. `test_memorie.py`: gli avvisi attesi sono pezzi di testo, non solo un numero.
5. Contratto: v0 congelata il 15/12 (nessun file `.fnx` salvato né thread che la usava prima); conteggi aggiornati.
6. Non fatto, con il motivo: prova rossa per due memorie FNX-IR sulla stessa memoria Verilator in `test_banco`
   (INFO). Con i nomi ora unici per costruzione (`_nome_nuovo`) e l'errore sulle memorie senza nome nel sorgente, il
   caso non si può più produrre dal convertitore; il controllo nella `Mappa` resta come rete di sicurezza.

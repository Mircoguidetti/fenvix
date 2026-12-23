# Codice e risultati, giro 3: gstack `review` completa, tutti gli specialisti (23/12/2026)

**Esito: PULITO. 0 critici, 0 alti, 0 medi, 3 bassi.** Sul commit 89a16e48. Istanza di Claude separata e nuova. Riassunto del suo rapporto: voti e prove sono i suoi; la colonna "Dopo" è di chi ha corretto. Nessun difetto trovato nel modulo né nella parte host.

| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | nessuna prova difende il giro fra i partecipanti in lettura (`giro_c`): tolto, passano tutte quelle lanciate; una FPGA che manda un lotto alla volta aspetta 77.588 cicli invece di 10.416 | diretta 42, guasto apposta |
| B2 | nessuna prova riempie le due code dei crediti dell'host (il codice è giusto, provato da lui a parte) | diretta 41, due guasti apposta |
| B3 | "circa 120 volte" vale in un caso solo: con una scrittura per volta e conferme da 520 cicli ha misurato 205 volte con 4 FPGA e 1.850 con 8 | corretto nei risultati, §6 |

**Correzioni del giro 2:** tutte confermate; i 9 guasti nuovi presi 9 su 9.
**Verificato da lui:** 59 corse sul banco reso più duro e 18 programmi v4 nuovi, 0 sbagliate; due casi di durata su quattro rifatti, 16 righe su 16 identiche; numeri dei risultati contro i file.
**Nota sua, senza danno misurato:** anche tolto `giro_s` (il giro dei campanelli) le prove passano.
**NON verificato da lui:** shell vera, clock, Yosys, `prove.py` e `guasti.py` interi.

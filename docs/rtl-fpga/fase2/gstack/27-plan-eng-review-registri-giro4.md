# plan-eng-review (revisore esterno) — docs/rtl-fpga/fase2/REGISTRI.md (17/12/2026)

Target fisso: docs/rtl-fpga/fase2/REGISTRI.md (non modificato). Solo letture del repo; prove in /tmp/rev3.
Skill: gstack plan-eng-review, sessione 413-1797525441-6d88eb1a. Aggiornamento di gstack non fatto (istruzione).
Scope gate: target nominato dal chiamante. Domande della skill: deciso da Claude, da rivedere (raccomandazione).
Outside voice: non disponibile (codex non installato, nessun strumento Agent in questa istanza). Scritture di stato gstack non fatte (solo /tmp): review log "not persisted".

## Rilievi provati
1. MEDIO — §2 punto 3, guadagno delle parole di stato. Il piano conta 0 per una parola di cui il core è padrone ("il padrone tiene la parola comunque"), ma il padrone segue chi scrive il `next` (calendario.py 129-130 `o = fatto[n].core`; 135-136; 266-270): se il candidato scrive il `next` ed è l'unico lettore, il core perde la parola. Il punto 4 lo sa per il core d'arrivo, il punto 3 no. Prova (/tmp/rev3/padrone.py): 2.200 registri da 16 bit, `next = r + r`, tutto nel core 0: 4.401 registri; 300 ADD spostati a mano nel core 1: core 0 a 3.802 (−599). Con la regola del piano ogni candidato ha guadagno 0 (niente ingressi né costanti), quindi "nessun candidato con guadagno > 0, ci si ferma subito", anche se spostare libera registri. Non tocca il caso Rocket (gli ingressi), ma il piano manda per errore questi casi alla voce E.
2. BASSO — §3 punto 4: "le chiamate di test_sposta.py riga 120 e analisi/sposta_regressione.py riga 35" chiamano `compila.compila_spostando`, non `SP.sposta` (test_sposta.py:120, sposta_regressione.py:35). Chi chiama `SP.sposta` direttamente: test_sposta.py 272, 286 e 293. Con `primo=None` di serie restano compatibili, quindi il risultato non cambia. Il piano però non dice che anche `compila_spostando` deve prendere `primo` (compila.py:97), che è chiamata anche da compila.py:200.

Nota, non è un rilievo (dipende da come si scrive il codice): analisi/registri.py:104-107 e analisi/avanti_indietro_prova.py:119-121 e 136 sostituiscono `calendario._registri` con funzioni a 2 argomenti (P, W). Se `tetto` passa a `_registri` come terzo argomento, questi script si rompono.

## Controlli passati (con prova)
- registri-k80.txt: 188+29+2.049+338 = 2.604; 2.604−338 = 2.266; con-buchi 2.602; altri core al più 1.169; 4.693 parole. Coincide con t8-64core-k80.txt (`core 28: 2604`). Lo script misura con lo stesso conto di `_registri`: picco degli intervalli con le fini che liberano prima degli inizi (registri.py:61, calendario.py:288).
- Righe citate giuste: sposta.py 26, 87-89, 97, 130; calendario.py 128-136, 151-165, 266-269; compila_fpga.py 173; compila.py 87-89 (testo del guasto test_guasti_sposta.py:45); test_guasti_compila.py 16 e 74; compilatore.txt 163-172; catene-mux.txt 13; COMPILATORE.md 168; ISA §2 passo 4, §5, §6.
- §3.1(a): `albero2.py 2500 4 800` → `ErroreCalendario core 3: 3527 registri`. Parole per core (conto come `_programma`, /tmp/rev3/probe2.py): 3.085, 3.086, 3.085, 1.620. Con M = 1.200: 4.291. Il core 3 ha tutti i 2.500 ingressi.
- Il guasto "limite dei registri largo" oggi lo prende `prova_scelta_di_k` (/tmp/rev3/g74.py: `ErroreISA XOR: registro rd = 2200`).
- Punti di chiamata: `compila_k` (tutti e due i rami); la scansione k=None (compila.py:190); compila.py:200 (riceve `info['div']` già riparata); compila_fpga `tutte()` (260) e `sposta_piu_lente` (171, ripara di nuovo nello stesso modo, e il controllo 173 resta vero se il riparto è deterministico). La prova §3.1(d) li copre tutti.
- Prove che oggi prendono in silenzio `ErroreCalendario`: test_compila_fpga `casuali` (300/300 uguali) e `con_catene` (0 che non stanno; catene-mux.txt righe 6 e 12). Nessun fallimento sui registri, quindi il codice nuovo non cambia niente lì. `test_sposta.prova_divisioni_a_caso` chiama `_compila_divisione` direttamente: nessun riparto, come oggi.
- `SALTATI_ATTESI` riguarda in_fila (test_casi_fase1.py:77-83): non cambia. Già fatto? `registri.py` non esiste e nessun commit lo contiene.

## Sezioni della skill
- Scope: 4 file cambiati + 1 modulo nuovo, 2 file di prova nuovi: sotto la soglia (8 file / 2 classi). Scope accettato così com'è.
- Architettura: il riparto sta prima dello spostamento, nello stesso confine (Divisione → Divisione). Seconda forma: il peso degli ingressi in KaHyPar (voce C del piano). Si sceglie A perché lascia tutti gli altri casi bit per bit. Rilievo 1.
- Qualità del codice: rilievi 1 e 2.
- Prove: copertura dei punti di chiamata completa (§3.1 d); bit per bit sui casi che non toccano il tetto; i guasti esistenti toccati sono previsti (test_guasti_sposta 45, test_guasti_compila 74 e 16). Manca: una prova del caso del rilievo 1 (core pieno di parole di stato di cui è padrone).
- Prestazioni: fino a 8 calendari in più per ogni k che fallisce sui registri. Con F > 1 la FPGA riparata si ripara di nuovo in `sposta_piu_lente`. La scala sul 64 core non è misurata; il piano la misura con le corse del §3.6.
- Modi di guasto: una stima sbagliata del guadagno dà solo un giro in più (non è silenzioso: dopo 8 giri l'errore dice il motivo). Nessun buco critico.

REALITY: premise-table pass unverified=0 (tutte le righe citate controllate)
REALITY: already-done pass registri.py assente, git log senza commit
REALITY: surface-check pass albero2.py eseguito
REALITY: binding-decisions pass nessuna decisione ribaltata
REALITY: numbers pass 2.604, 3.527, 3.086, 4.291 rifatti; ore 13,5 sommate
REALITY: deferred-asks pass nessuna issue collegata
REALITY: pr-count pass nessuna PR

Esito: 1 MEDIO, 1 BASSO, 0 ALTO, 0 CRITICO → PULITO

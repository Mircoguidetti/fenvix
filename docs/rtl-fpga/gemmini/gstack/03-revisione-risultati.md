# Revisione di RISULTATI-GEMMINI.md

Skill gstack: `review` sui file prodotti (misure e analisi), passo fatto nel thread principale: ogni numero del
documento ricontrollato sulle uscite in `lab/rtl-fpga/gemmini/risultati/` e sulle prove in /tmp; poi revisore esterno
nuovo per ogni giro, solo file e domanda.

## Giro 1: PULITO, 0 critici, 0 alti, 2 medi, 2 bassi
Il revisore ha ricontrollato hash, conteggi, tempi, percentuali, la tabella del compilatore (3,64× e 6,53×) e i
nomi mai confrontati per unità: tutti giusti.
- MEDIO 1: il confronto "Rocket: 16%" usava un'altra misura (istruzioni tolte dal knock-out vero). Con la stessa
  misura (costo L2 attribuito) Rocket ha 29,4% (A) e 13,5% (B, A ∩ B): il 23% delle matrici non è più di Rocket.
  Corretto in "In breve", L7 e nella tabella delle idee; il motivo forte resta il 68% del carico di sola CPU.
- MEDIO 2: "il collo è un cammino lungo dentro Gemmini" non era misurato. Corretto: scritto come NON VERIFICATO,
  con il controesempio (VCPL sotto il cammino critico), e aggiunto in "Cosa NON ha verificato".
- BASSO 1: 6.566 registri contro 2.004 elementi (registri + memorie). Corretto: 6.566 contro 1.917 registri.
- BASSO 2: non si diceva quale Gemmini in L7. Corretto: Gemmini piccolo, con il controllo delle ROM.
- In più (nota del revisore sul criterio (a)): scritto che i motivi per gruppo sono letti dai nomi, mentre il tipo
  è controllato nome per nome.

## Giro 2: PULITO, 0 critici, 0 alti, 1 medio, 4 bassi
- MEDIO: il k minimo era scritto come fatto, ma k 41-43 (piccolo) e 73-79 (di serie) non erano provati. Corretto
  misurando (`risultati/compilatore-3.json`, `compilatore-corsa-3.txt`): piccolo passa a 42, non a 41 e 43; di serie
  passa a 77 e 79, non a 73-76 e 78; di serie a 52: memorie che non si dividono. Rapporti nuovi 3,5× e 6,4×.
- BASSO 1: rocket128 provato solo da k 12. Corretto misurando k 8-11: falliscono tutti (programmi oltre 4.096
  parole), quindi 12 resta il minimo.
- BASSO 2: ore di macchina contate in due modi. Corretto: L5 3,2 ore con la stessa somma di L4.
- BASSO 3: "4 giri" e "6 giri" per la review del codice. Corretto: 6 (4 + 2).
- BASSO 4: "uguale a ogni ciclo" in "In breve" senza "sui bit stretti", e L3 non salvato. Corretto: aggiunta la
  riserva; L3 rifatto e salvato (`risultati/l3-*-verilator.txt`: GIUSTO, mcycle 12.453 e 12.435, nessun registro
  d'errore acceso).

## Giro 3: PULITO, 0 critici, 0 alti, 1 medio, 0 bassi
- MEDIO: i k provati erano descritti male ("24-44 tutti" non era vero) e il minimo non era misurato. Corretto
  provando tutti i k mancanti (`risultati/compilatore-4.json`, `compilatore-5.json`): piccolo 16, 18, 20-44 tutti →
  il minimo resta 42; di serie 16, 20, 24-80 tutti → **il minimo scende a 70** (VCPL 4.364, costo 305.480 = 6,3×
  rocket128, prima 6,4×). Le memorie di serie non si dividono a 21 k fra 16 e 67.

## Giro 4: PULITO, 0 critici, 0 alti, 0 medi, 5 bassi (tutti corretti, solo testo)
- "Più core non aiutano" troppo forte: vero solo oltre circa 56 core; scritti i numeri (piccolo 4.107 → 3.417 da
  k 42 a 56; di serie 4.364 → 3.368 da k 70 a 160).
- "motivo controllato sul .fir": sul .fir si controlla il tipo; il "non scritto" lo dice Verilator. Allineato.
- ex_controller di serie: aggiunte le code `cmd_q` (25) e `mesh/tagq` (29).
- "Rocket grande: 1.230" era un valore solo: scritto l'intervallo di rocket128, 1.222-1.473.
- k provati per rocket128: scritti quelli veri (8-14, 16, 20, 24, 32).

## Giro 5: PULITO, 0 critici, 0 alti, 0 medi, 3 bassi
Il revisore ha anche provato da sé i k mancanti sotto i minimi (piccolo 12, 14, 17, 19; di serie 17-19, 21-23):
falliscono tutti, quindi 42 e 70 reggono.
- BASSO 1: lo scratchpad non era solo banchi 1-3. Corretto: aggiunte le code e pipeline del banco 0, `vsm_1`,
  `writer`, `zero_writer`.
- BASSO 2: "oltre 56 core più core non aiutano" valeva solo per il piccolo. Corretto.
- BASSO 3: 6.566 registri (FNX-IR di Gemmini) contro 1.917 (Rocket grande nel grafo della sovrapposizione).
  Lasciato, con motivo: 1.917 è anche il numero di registri FNX-IR di Rocket grande con il bus a 64 bit (verificato
  dal revisore del giro 4), cioè il circuito su cui è stata fatta la sovrapposizione; rocket128 ne ha 2.022 solo
  per il bus a 128 bit; la conclusione non cambia.

## Rilettura delle correzioni del giro 5 (revisore nuovo): PULITO, 1 basso
- BASSO: nel di serie la discesa del VCPL non è continua (k 96: 4.037). Lasciato, con motivo: il testo dice "scende
  ancora piano" con i due estremi misurati, non che scende a ogni k; i valori per k sono nei file.

**Esito del documento: 5 giri + 1 rilettura; rilievi per giro: (0C 0A 2M 2B), (0C 0A 1M 4B), (0C 0A 1M 0B),
(0C 0A 0M 5B), (0C 0A 0M 3B), rilettura (0C 0A 0M 1B). Ultimo giro PULITO.**

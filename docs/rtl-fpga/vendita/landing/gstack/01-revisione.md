# gstack: landing privata di Fenvix (16/12/2026)

- Skill: gstack v1.111.7.0, commit `c2a5f2a` (clonato in `~/.claude/skills/gstack`, non modificato; aggiornamento a
  1.112.0.0 proposto e non fatto, per restare sulla versione del registro).
- `plan-ceo-review`, profondità **solo strategia**, modo **HOLD SCOPE** (una bozza privata chiesta da Mirco; allargarla
  vorrebbe dire pubblicarla o cercare clienti, vietato). *Deciso da Claude, da rivedere.*
- `design-consultation` per il sistema visivo. Q1: contesto giusto, niente ricerca visiva sui concorrenti (il browser
  di gstack non è installato qui); font verificati sull'elenco Google Fonts del tipo Design. Cosa deve ricordare chi
  guarda: "più veloce di Verilator, si ricompila in minuti, il Verilog resta nel tuo conto, e ogni numero dice da dove
  viene". *Deciso da Claude, da rivedere.*

## Decisioni del design (deciso da Claude, da rivedere)
- Tema chiaro (ingegneri in ufficio, letture tipo datasheet), fondo grigio freddo `#EEF1F0`, inchiostro `#0F1A1F`,
  un solo accento blu `#1D4ED8` riservato a Fenvix e agli OBIETTIVI.
- Archivo largo per i titoli, Archivo per il testo, JetBrains Mono per dati ed etichette.
- Figura principale: diagramma dei tempi con numeri veri (9 cicli contro 28 in 1 ms su lr10), non un'illustrazione.
- Le etichette (OBIETTIVO, MISURATO, RIPORTATO, STIMATO, DICHIARATO) sono parte del design, con una legenda.
- Niente pulsanti, niente modulo, niente lista d'attesa.

## Revisore esterno (un'altra istanza di Claude, solo file e domanda)
| Giro | Esito | Rilievi | Cosa si è fatto |
|---|---|---|---|
| 1 | NON PULITO | 3 ALTO (1,2 s vecchio; 47 kHz troppo ottimista; GEM mancante), 4 MEDIO, 3 BASSO | prima verificati sulle fonti (m-gen.txt, PIANO.md righe 140-151): tutti fondati; corretti |
| 2 | NON PULITO | 2 MEDIO (condizione del clock a 281 MHz non detta; "minuti" misurato solo su Rocket a 1 core), 4 BASSO | corretti; frase di GEM verificata sul README (copia su deepwiki) |
| 3 | NON PULITO | 1 MEDIO ("stesso stato di Verilator" senza limiti), 6 BASSO | corretto in una riga, come chiesto dal revisore; i BASSO corretti tranne il nome (Mirco/Mirko) |

Il revisore al giro 3 scrive che, corretto il MEDIO e verificata la frase di GEM, il file è PULITO: le due cose sono
fatte. Non è stato fatto un quarto giro sul testo finale. I testi della pagina sono quelli di `TESTI.md`, tradotti in
inglese nella seconda tavola.

## Controllo della pagina
- Resa controllata nel visualizzatore (nessun errore) e con un render locale a 1440 e 390 px: niente tagliato,
  tabella e diagramma scorrono di lato sul telefono.
- Artifact privato (solo Mirco): https://claude.ai/artifact/QDmfMwTpiwEnA5CbkDH4xT

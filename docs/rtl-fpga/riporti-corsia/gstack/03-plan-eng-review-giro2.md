# Revisione 2 del piano "riporti-corsia" (gstack `plan-eng-review`, 23/12/2026)

Letti: PIANO, i 6 programmi, i rapporti 01 e 02, il codice agganciato. Skill fatta in fila da un solo revisore, senza preambolo, telemetria, domande e agenti. Prove in `/tmp/rip-rev2`. `corri.sh` vero e le corse complete del conto non sono stati lanciati.

## Rilievo provato
**1. ALTO, `conta_riporti.py`, ramo `--da-capo`: la prova usa una cartella fissa, e una compilazione rovinata lì blocca la corsa per sempre.** `prova_da_capo.py` r. 248: `cart = f'/tmp/da_capo_{a.nome}'`. Verilator ritrova lì gli oggetti già compilati e non li rifà.
*Prova:* `prova_da_capo.main()` su m1 k16, con le cartelle finte di `conta_riporti.py`: 3 lanci su 3 fermi con `Aborted`, uscita 134 (errore di memoria del simulatore). Stessi sorgenti in due cartelle nuove: uscita 0. Stesso programma con la sola riga 248 cambiata: uscita 0 e testo **identico** al pubblicato.
Tre oggetti compilati sono diversi da quelli della cartella nuova. Come si sono rovinati non è provato (forse due revisori insieme nella stessa cartella). `/tmp/da_capo_m1_k16_Lf2_s2` è ancora lì, rovinata: oggi `corri.sh` si fermerebbe. Nessun numero sbagliato, ma niente risultato.
*Correzione*, al posto di `prova_da_capo.main()` (più `import inspect`), con la cartella dentro quella temporanea della corsa:
`src, fissa = inspect.getsource(prova_da_capo.main), "f'/tmp/da_capo_{a.nome}'"; assert src.count(fissa) == 1; exec(src.replace(fissa, repr(os.path.join(tmp, 'verilator'))), prova_da_capo.__dict__)`, poi `prova_da_capo.main()` nel `try`.
Provata la stessa sostituzione su una copia del file, non questa riga dentro `conta_riporti.py`.

## Correzioni del giro 1
- **Le 14 corse partono:** sì. Tutte arrivano a leggere il chip, con l'impronta giusta e senza `$TUTTE`. Lette le righe vere di `corri.sh`.
- **`senza_tempi` non ferma una corsa giusta.** Rifatte con i programmi originali m1 k16, m1 k4 e i tre m1 con i banchi: 5 su 5 uguali in tutti i campi. sr1 non rifatto: ha gli stessi campi di m1 (in `dagruppo` mancano solo quelli di `fuso`, che lì non si calcola).
  `vincolo.py` e `calendario_vincolato.py` non sono cambiati dopo la pubblicazione; in `calendario_corsia.py` cambiano solo il posto del limite e 3 `assert`, rispettati dai numeri pubblicati di sr1. Ferma invece una corsa diversa (m1 k16 con opzioni accorciate: uscita 1, nessun file scritto).
- **`corri.sh` si ferma quando deve** (Python finto): prova da capo fallita 123; conti diversi 1; `.tsv` persi 2; `.tsv` vecchio in più 1. Tutto giusto 0, anche ripartendo dopo un errore.
- **Conto intero su corse accorciate** (m1 k16, m1 k4, m1 `gruppi2`, sr1 `dagruppo`; `danno` finto): 31 calendari, colonne giuste, Python e awk uguali. `con_catene` saltato nel B 3 e nei banchi.
- **`esegui`:** larghezza delle memorie corretta; `prova-esegui.txt` riporta 0 valori diversi su m1 (200 cicli) e sr1 (20). Letto, non rifatto.
- **Tempo, README, `__pycache__`, regola per `separati`, colonna 913, "non provato" al punto 5(c):** fatti.

## Sezioni della skill
Portata: giusta, nessun file di altri cambia. Architettura e codice: solo il rilievo 1. Prove: bastano. Tempi: ciclo giusto e danno si calcolano una volta sola. Fuori portata: nuove rimisure.

**NON PULITO**: CRITICO 0, ALTO 1, MEDIO 0, BASSO 0.

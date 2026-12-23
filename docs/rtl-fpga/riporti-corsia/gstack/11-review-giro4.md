# Revisione 6 (gstack `review`, full review, `--all-specialists`): correzioni dei rapporti 09 e 10 (23/12/2026)

Letti: `b2.sh`, `prova_k4.py`, le loro uscite, README, `RISULTATI.md`, il `git diff` di `corsia-lr10/RISULTATI.md`, i due documenti pubblicati con i `.json`, `affina`, `misura_fpga`, `vincolo.py`.
Specialisti in fila, un solo revisore: sicurezza, prove, prestazioni, manutenzione, semplificazione, macchine a stati, contratti, dati, affidabilità, trasversale, casi limite. Saltati: preambolo, telemetria, domande, agenti. Prove in `/tmp/rip-rev6g`.

## Rilievi provati

**1. BASSO. `RISULTATI.md` §2 r. 101: "Colpiti: tutte le colonne "A lista" e "Piano B 1"" prende anche la riga del piano B 3 del Rocket grande (1.058 a lista, 999 in colonna B 1), che non è contata.** Tre righe sotto lo stesso 999 è fra i "non contati"; 1.058 (1,54×) non c'è.
*Prova:* `br1_k128_Lf2_s2_dagruppo.json`: `separati_da_gruppo:isa` ha 3.754 istruzioni nella corsia, come il B 2 (782), non le 3.394 del primo calendario contato in `primo.txt`; nel codice parte dal calendario di `affina` (`finale_gruppo`).
*Correzione:* a r. 101 "tranne la riga del piano B 3"; a r. 104-105 "E il B 3 del Rocket grande (1.058 a lista, 999)".

**2. BASSO. §2 r. 102-103: 2,06× e 1,87× sono fra i colpiti senza dire quali, e gli stessi numeri escono anche da calendari non contati.**
*Prova:* colpiti 3.889/1.885 = 2,06 e 3.598/1.919 = 1,87; non contati 1.626/789 = 2,06 (`registri/RISULTATI.md` r. 68, e il 789 è fra i dubbi), 1.548/750 = 2,06 e 1.970/1.051 = 1,87 (`RISULTATO.md` §3).
*Correzione:* "2,06× del 6 core (1.885), 1,87× del 6 core separati (1.919)".

## Rilievi di prima: corretti
- **09 n. 1 e 10 n. 1 (B 2 uguali al B 1):** spostati fra i colpiti. `b2.sh` rilanciato: identico a `risultati/b2.txt`. Rifatto con un programma mio dai `.json`: stesso VCPL e stesse istruzioni in tutte le 9 colonne di Rocket grande e 6 core e nei 4 casi con i banchi. In `affina` il migliore cambia solo con `v < migliore[0]`: con VCPL uguale è il B 1.
- **09 n. 2 e 10 n. 2 (nota di lr10):** il 6 core con Lf 2 c'è. **10 n. 3 (k 4 senza uscita):** `prova_k4.py` rilanciato, 4 secondi, identico a `risultati/prova-k4.txt`; il chip ha l'impronta pubblicata (5bacdd29).
- **"In breve" 7:** 1.902, 1.831, 1.924 e 1.840 aggiunti.

## §2 numero per numero, regge
- **Rocket piccolo e k 4:** 14 + 4 righe; 2,84 / 1,74 / 1,78 / 2,69 / 1,61×; 11,4%; 637 su 997; fuso più alto in 5 confronti su 66, 3 del Rocket piccolo (rifatto); 1,012, +4,5%, +2,6%, +2,8%; 2,817 / 2,696 / 2,772 µs; 5.564.
- **Rocket grande e 6 core:** i 7 + 6 numeri uguali al B 1 e i 6 "dubbi" sono nella lista giusta; 2,12× a r. 46, +8,6%, +4,6%, +6,7%, 3,9% e 4,6% rifatti. Citazioni O8 r. 228 e LR10 r. 199 giuste; in altri documenti il numero non c'è.
  Nota senza voto: r. 106 dice "il B 2 non contato" per i 16 PicoRV32, ma 487 (separati, fuso, Lf 4) è uguale al B 1 in `b2.txt`: è contato, 0 spezzati.
- **Conto in awk** rilanciato: 88 su 88 e 22 su 22 uguali. §6: i conteggi del giro 5 sono quelli dei rapporti 09 e 10.
- Nessun segreto, nessun file di altri cambiato. EDGE-CASE AUDIT (inline): niente di nuovo. Gate edits: none (6 `noqa: E402` di import).

Pre-Landing Review: 2 rilievi (0 critici).

PULITO: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2

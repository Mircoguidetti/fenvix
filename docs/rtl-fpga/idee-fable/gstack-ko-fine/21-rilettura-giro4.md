# Rilettura delle correzioni del giro 4 (revisore esterno nuovo), 21/12/2026

Domanda: le correzioni fatte dopo i rapporti 19 e 20 sono giuste e non introducono errori? Bersaglio:
`RISULTATI-KO-FINE.md` r. 51-53 (bit di B1), r. 68-72 (strada 2), r. 78-83 (strada 4), r. 147-150 (giro 4);
`controllo-piano/CONTROLLO.md` r. 343 (R2). Nessun file del repo modificato, salvo questo rapporto. Niente corse pesanti.

## Controlli fatti (comando e risultato)

| Correzione | Comando / fonte | Esito |
| --- | --- | --- |
| Bit B1 "8,3-8,8 con F2, fino a 9,1 con F1" (r. 52) | `varianti-riassunto.json` `varianti/*/conti/ingressi_host_bit_per_ciclo`: B1-provato F2 10.236, F1 10.534; B1-tutto F2 10.860, F1 11.218; S' 1.235 (anche S'-F2 1.235) | F2: 10.236/1.235 = 8,29, 10.860/1.235 = 8,79; F1: 8,53-9,08. `ko_fine_rapporti.py` stampa `8.29 - 9.08`. **Giusta** |
| Strada 2, F-tutto massimo e non punto d'arrivo (r. 68-72) | `ko_fine.py` `traccia` r. 87-119 (un valore resta fermo solo se uguale al valore a K in ogni ciclo) e `costanti_da` (`all(...)` su tutti i carichi) | Con carichi nuovi: costanti di F-provato ⊆ F-tutto con gli stessi carichi ⊆ le 1.059 di oggi. Anche un'istanza di S' svegliata da un carico nuovo passa a W con meno costanti, quindi il totale cala comunque. 1,146 è F2 (`conto.json` `C_266.F_tutto_F2` = 1,1462). **Giusta** |
| Strada 4, ritorno indietro misurato per S, non per B1 (r. 78-83) | `RISULTATI-RISVEGLIO.md` r. 63-70: tabella "(a) S intero con ritorno all'intero", 0,855-0,997 | Fonte e righe giuste. Conto: 1 / (0,5/1,94 + 0,5) = 1,320 ≈ 1,3; 1 / (0,1/1,94 + 0,9) = 1,052 ≈ 1,05; 1,94 = `C_266.B1_provato_F2` 1,9387. Etichetta STIMATO e "non è misurato" giuste: `traccia` salva solo `[cambia, valore a K]`, nessun ciclo della prima rottura. **Giusta** |
| Paragrafo "Giro 4" (r. 147-150) | rapporti 19 e 20, sezioni "Esito" | 19: PULITO, 1 MEDIO, 2 BASSI; 20: PULITO, 1 BASSO. Uguali |
| R2 di `CONTROLLO.md` (r. 343) | `conto.json` `C_266` | 1,119 (1,1189 F-provato F2), +1,3% (1,1189/1,1048 = 1,0128, `ko_fine_rapporti.py`), 1,146 F2 MISURATO, "non basti è STIMATO": giusti e uguali a `RISULTATI-KO-FINE.md` r. 57-60 |
| Rapporti | `python3 -I ko_fine_rapporti.py risultati/ko-fine/conto.json risultati/risveglio-base.json` | 1,0215; 1,0128; 1,0067; 0,401; 0,0147; 0,566; 0,0278; 19 e 20 k su 42; 8,29-9,08; 1,044/1,141/1,143/1,132: uguali al testo |

## Errori provati

### BASSO 1. R2 di `CONTROLLO.md`: "K più alto fino a 2.600: nessuna costante in più" è falso per F-tutto, nominato subito prima

- Dove: `CONTROLLO.md` r. 343: "... con tutte le 16 istanze 1,146 (MISURATO, F2; ...); K più alto fino a 2.600:
  nessuna costante in più)".
- Prova: `ko-k.json`: `"89": {"F_provato": 360, "F_tutto": 1114}`, `"2600": {"F_provato": 360, "F_tutto": 1211}`.
  Per F-provato è vero (360 = 360); per F-tutto le costanti passano da 1.114 a 1.211 (+97, sugli stessi 8 carichi).
- Nella riga la frase viene subito dopo F-tutto e non dice "per F-provato", quindi si può leggere come detta di
  F-tutto. `RISULTATI-KO-FINE.md` r. 61-64 invece lo scrive giusto ("Per F-provato ...").
- Non è stata introdotta dalla correzione del giro 4 (era già nella riga), ma sta nella riga corretta. Effetto nullo sul
  verdetto. Correzione: "K più alto fino a 2.600: nessuna costante in più per F-provato".

Nessun altro errore provato.

## Note senza voto

- r. 52 cita `ko_fine_rapporti.py`, che stampa solo 8,29-9,08; l'8,8 (solo F2) si ricava dalla tabella, non dallo
  script. Il numero è giusto.
- r. 81 "le tracce salvano solo cambia sì o no": salvano anche il valore a K; quello che manca (il ciclo della prima
  rottura) è detto giusto.
- r. 79 "0,85-0,99" tronca 0,855 e 0,997 (già notato dal rapporto 20).
- r. 149 "Corretti nel testo": il MEDIO del rapporto 19 è stato corretto in `CONTROLLO.md`, non nel file dei risultati;
  la correzione c'è.

## Cosa non ho verificato

Non ho rifatto tracce, compilazioni né `ko_fine_conto.sh`; non ho riletto i sì di Mirco in chat.

## Esito

0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO. Le quattro correzioni nel file dei risultati e quella di R2 sono giuste e non
introducono errori.

**PULITO**

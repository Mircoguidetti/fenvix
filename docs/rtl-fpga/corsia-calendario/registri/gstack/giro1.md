# Giro 1 delle revisioni dei risultati (commit faeebfe6, 19/12/2026)

## gstack `review` (full review, tutti gli specialisti, un'istanza di Claude, specialisti uno dopo l'altro)

Esito: **NON PULITO**, 0 CRITICI, 1 ALTO, 2 MEDI, 3 BASSI.

- **ALTO** Lf 4 di `corsia.v` non è quella del piano ("uno stadio in più prima e dopo l'ALU"): solo registri di
  ritardo dopo l'ALU (Yosys: +72 FDRE, 104 SRL16E, LUT in calo); la corsa Vivado "Lf 4" darebbe gli stessi percorsi
  critici di Lf 2.
- **MEDIO** `costo.py`/`costo.sh`: core normale da 545 LUT invece di 1.085 (banco "Rete 256 in LUTRAM", 540 LUT e
  24.576 bit di LUTRAM, `n4-memoria/BANCO-DIVISO.md` r. 73); manca il tetto della LUTRAM. Lo 0 regge, la colonna dei
  tetti e "101 core" no (51).
- **MEDIO** §5: 79.417 LUT e 1.847/2.246 per 256 core non tornano con `costo.txt` (66.752, 1.870/2.269): numero vecchio.
- **BASSO** codifica dei core veloci non scritta (campi di `corsia.v` 70 bit, entro 72); LUT 30/31 e `XSEND #slot`.
- **BASSO** corsa corta del Rocket a 6 core (`br6_k256_Lf2_s2`) non fatta e non detta.
- **BASSO** riserva del tetto dei banchi non messa e non detta.
- Senza voto: Vivado dentro `while read` eredita l'ingresso (`< /dev/null`); `timeout` ferma `bash -lc` e non Vivado;
  il ciclo dei `SEND` non è confrontato; cartelle fisse in `/tmp`.
- Verificati e giusti: maschera e ALU contro `isa.csv`, contratto di tempo con Lf 2, tabelle §2-§3, rapporti, celle,
  prova da capo a fondo rifatta, 6 mutazioni sue tutte trovate, file Vivado (diff, `-generic`, tetti), costo AWS.
- Saltati: telemetria, log di revisione, passi di PR, Fix-First (revisione in sola lettura), `test_locale.sh` (non
  lanciato per non toccare la macchina; riletto).

## Revisore esterno (istanza nuova di Claude, solo file e domanda)

Esito: **NON PULITO**, 0 CRITICI, 1 ALTO, 2 MEDI, 3 BASSI.

- **ALTO** Lf 4 come sopra, e in più i `SEND` escono a t + 1 per ogni Lf (Verilator: ritardo W 2 / S 1 con Lf 2, W 4 /
  S 1 con Lf 4), mentre la ISA §4 e il calendario li vogliono a t + Lf.
- **MEDIO** le prove non controllano il ciclo delle uscite: un guasto che ritarda di 2 cicli i `SEND` passa sia
  `prova_corsia.py` sia `prova_da_capo.py`; i 4 guasti non toccano i tempi.
- **MEDIO** il 79.417 del §5 (come sopra).
- **BASSO** core normale da 1.085 LUT e tetto della LUTRAM (come sopra; 51 core, non 101).
- **BASSO** `SEND`/`XSEND` portano fuori il riporto (17 bit), la ISA §4 vuole C = 0 all'arrivo.
- **BASSO** codifica dei core veloci e riserva dei banchi non scritte.
- Verificati e giusti: tabelle §2-§3 e rapporti; prova da capo a fondo rifatta (file identico); 0 invii verso la corsia
  mai letti; calendario vincolato contro i vincoli del Verilog; celle; ALU e maschera; `test_locale.sh` OK; costo AWS.

# Registro della notte 14/12/2026 (lavoro autonomo autorizzato da Mirko)

Mirko, 14/12: "rimani tutta la notte a cercare e testare [...] fino a quando non hai trovato qualcosa".
Limiti che mi do: niente spese, niente contatti con terzi, niente registrazioni a servizi. gstack non è installato in
questa sessione: al suo posto uso revisori esterni (agenti nuovi) a giri finché non danno PULITO.

Ogni decisione presa da me senza Mirko è segnata **[deciso da Claude, da rivedere]**.

## Stato all'inizio della notte

| Lavoro | Stato |
|---|---|
| S1-S3 pool di memoria tra server | giro 1 NON PULITO → corretto (17 accettati, 4 in parte); giro 2 in corso |
| T1-T3 OLIX (memoria/dati, calcolo/energia, libera) | giro 1 NON PULITO (3 alti, 8 medi), "nessun candidato forte" regge; correzioni in corso |
| U1-U3 OLIX da zero, senza memo (scarsità, architetture storiche, pedaggi) | ricerca in corso |
| Verifica KVM su GitHub Actions | fatta: KVM c'è (VM vera, "Hypervisor detected: KVM"), runner privato 2 CPU / 8 GB, disco virtuale ~5.600 IOPS e ~170 µs per lettura 4k (`lab/gha-kvm/RISULTATO.txt`) |
| Pista GPU deframmentazione (OSDI 2026, Alibaba) | chiusa da Mirko, non verificata |
| Pista CRISP / inferenza da DRAM | non verificata; obiezioni con dati in chat (DDR5 rincarata T1032/T1034, KTransformers T1019) |

## Decisioni

- [deciso da Claude, da rivedere] Rete dell'ambiente personale "fenvix" aperta a tutti i siti (approvata da Mirko nel
  prompt), per leggere siti di aziende.
- [deciso da Claude, da rivedere] La prova 1 ridotta su GitHub Actions non parte: Mirko ha detto "non serve, aspettiamo
  la ricerca".

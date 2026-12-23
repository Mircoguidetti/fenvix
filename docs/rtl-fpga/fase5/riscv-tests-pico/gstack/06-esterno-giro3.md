# Revisore esterno, giro 3 (23/12/2026)

Un'altra istanza di Claude, nuova, con solo i file e la domanda. Esito: **PULITO**, nessun rilievo.

Prove sue (RIPORTATO dal suo rapporto):
- `prova.py` e `guasti.py` rifatti: uguali a `risultati/` tranne i tempi;
- `nostri/sltu.S`: 25 valori attesi invertiti uno alla volta, 25 `ERROR`; 10 PicoRV32 rotti in tutti e due i simulatori,
  nessuno passa; 5 errori messi solo nel modello, tutti fermati come differenza;
- `chip_muldiv.v` contro il core con `ENABLE_FAST_MUL=1` ed `ENABLE_DIV=1`, sul solo modello: 46 programmi su 46 uguali.

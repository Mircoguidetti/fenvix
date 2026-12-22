# Quota dello scambio nascosta con V = 1
Risultati: `docs/rtl-fpga/quota-scambio/RISULTATI.md`. Piano: `PIANO.md` nella stessa cartella. Il compilatore, il core e il banco si usano da fuori: qui non si cambia niente loro.

`tutto.sh ROCKET.fnx DIVISIONE.pkl CARTELLA` rifà tutto (circa 2 ore, 15 GB di memoria, 0 €) e riscrive `risultati/`.
Rocket e divisione sono quelli di A2 (`lab/rtl-fpga/fase3a/a2/`): `rocket.fnx` ha sha256 `cc58e734…`; la divisione è quella di oggi fra le 8 FPGA.

| File | Cosa fa |
| --- | --- |
| `prepara.py` | rifà la compilazione di A2 e salva programma e divisione di ogni FPGA; si ferma se VCPL o parole non sono quelli di A2 |
| `ridividi.py` | **il rimedio**: prima divide fra i core il lavoro che serve alle altre FPGA, poi il resto (KaHyPar, non modificato) |
| `rete.py`, `lista.cpp` | il calendario di una FPGA con `XSEND` e `XRCV`, stesse regole del compilatore |
| `scambio.py`, `insieme.py` | le 8 FPGA insieme: lotti, scadenze, periodo (sfasate solo con `--fasi`, per confronto) |
| `limite.py` | il periodo sotto il quale nessun calendario può scendere con quelle divisioni |
| `verifica.py`, `controlla.py` | controllo scritto a parte dalle regole dell'ISA: errori, lotti in tempo, registri, cassetta, lunghezza del programma |
| `rtl_quota.py` | gli scambi del calendario sul caricatore e sull'RTL del core v4 (Verilator) |
| `prove.py` | prove degli strumenti, con guasti messi apposta |
| `conto.awk` | la tabella finale rifatta dai file di testo |
| `scartato/` | il primo rimedio (sparge il lavoro tagliando alberi): non sta nei registri e nella memoria di programma |

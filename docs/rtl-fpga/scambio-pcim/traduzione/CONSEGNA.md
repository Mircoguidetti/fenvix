# Consegna: traduzione in inglese dello scambio fra FPGA

Aggiornato il 24/12/2026, 08:50 UTC. Thread "Traduzione dello scambio fra FPGA".

## A che punto è
- **Fatto:** letto tutto il codice di `scambio-pcim/` e `exchange-shell/`; verificate le otto trappole dell'incarico, trovate altre sei; scritto il piano; bozza dei nomi.
- **Non fatto:** revisione del piano, traduzione, prove, documenti. **Nel codice non è cambiato niente:** `lab/rtl-fpga/scambio-pcim/` e `exchange-shell/` sul ramo sono quelli di prima e funzionano.

## File
- [INCARICO.md](INCARICO.md): il testo dell'incarico, con le otto trappole.
- [../PIANO-traduzione.md](../PIANO-traduzione.md): il piano, da rivedere.
- [../NOMI-inglese.md](../NOMI-inglese.md): bozza dei nomi.
- `../gstack/09-traduzione/lex.py`, `names.py`: i primi due attrezzi (divide i sorgenti in pezzi; elenca i nomi per file).

## Prossimo passo
1. Revisione del piano: skill gstack `plan-eng-review` completa e un revisore esterno nuovo, giri fino a "pulito". **Il codice si traduce solo dopo.**
2. Poi l'ordine è quello di "Come" nel piano: tabelle e traduzione, `compare.py`, confronto a valori fissi, prova dei banchi svegli, prove e guasti, Yosys, documenti, revisione del codice, un solo commit con tutto il codice, pagine grandi su GitHub.

## Comandi per ripartire
Tutto fuori dal repository, sul ramo `claude/agenti`:
```
R=$PWD                                                    # la copia del ramo
bash $R/lab/rtl-fpga/installa.sh                          # Verilator 5.054, circa 20-30 minuti; poi: . ~/strumenti/ambiente.sh
bash $R/lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh            # cl_ports.vh, in ~/ext/aws-fpga-f3
python3 -m venv ~/strumenti/venv-yosys
~/strumenti/venv-yosys/bin/pip install --only-binary :all: yowasp-yosys==0.72.0.0.post1310
git clone --depth 1 https://github.com/garrytan/gstack ~/ext/gstack    # 1.114.1.0, commit 225af30
python3 -B $R/docs/rtl-fpga/scambio-pcim/gstack/09-traduzione/names.py $R/lab/rtl-fpga/scambio-pcim
```
SDK di AWS al commit c0671419, con `AWS_FPGA` che lo indica: passo "the AWS SDK" di `.github/workflows/exchange-shell.yml`. Prove di oggi, prima della traduzione: `LEGGIMI.md` di `scambio-pcim` e `README.md` di `exchange-shell`.
Regola del percorso: `FNXS_CARTELLA` e `XS_BUILD` vanno messe fuori dal repository.

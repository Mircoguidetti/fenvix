# Sintesi di prova del core v4 (copia di fase3/aws/costo.py, fatta da fai_aws.py): costo della corsa su m7i.4xlarge (STIMATO). Cosa si conta: una m7i.4xlarge on-demand us-east-1 accesa
# dall'accensione fino a raccogli.sh o al più fino al tetto (più l'avvio, che l'allarme conta dall'accensione), il
# suo disco gp3 da 200 GB e l'IPv4 pubblico, in euro con IVA 22%. Niente S3, niente AFI.
# Prezzi RIPORTATI: m7i.4xlarge 0,8064 $/h (Price List API, docs/rtl-fpga/PIANO-v3.md r. 67); gp3 0,08 $/GB-mese e
# IPv4 0,005 $/h come lab/rtl-fpga/fase3a/costo.py; cambio 1,0855 e IVA 1,22 come lì. Mese = 730 h.
# Il secondo modo è costo.awk (stessi dati, conto in centesimi scritto da capo).
import os
import re
M7I, GB_MESE, IPV4 = 0.8064, 0.08, 0.005
CAMBIO, IVA = 1.0855, 1.22
GB = 200                 # disco chiesto da lancia.sh
_t = dict(re.findall(r"^([A-Z_]+)=([0-9]+)$", open(os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                                                 "tetto.sh")).read(), re.M))
T = {k: int(v) for k, v in _t.items()}


def eur(minuti):
    h = minuti / 60
    usd = h * (M7I + GB * GB_MESE / 730 + IPV4)
    return usd, usd / CAMBIO * IVA


# presto e tipico: fine attesa più presto e tipica con raccogli.sh subito dopo; tetto: raccogli.sh mai lanciato
for nome, m in (("presto", T["PRESTO_MIN"]), ("tipico", T["TIPICO_MIN"]), ("tetto", T["TETTO_MIN"] + T["AVVIO_MIN"])):
    usd, e = eur(m)
    print(f"{nome}: {m} min, {usd:.4f} $ = {e:.2f} EUR con IVA ({100 * e / 75:.1f}% dei 75 EUR)")

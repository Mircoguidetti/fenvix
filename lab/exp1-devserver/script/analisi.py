# Riassunto dell'esperimento 1. Uso: python3 -I script/analisi.py risultati
import json, sys, glob, statistics as st, os
d = sys.argv[1]
caldo = [json.load(open(f)) for f in sorted(glob.glob(os.path.join(d, 'caldo*.json')))]
freddo = [json.load(open(f)) for f in sorted(glob.glob(os.path.join(d, 'freddo*.json')))]
def col(rs, k): return [r[k] for r in rs]
print(f"prove a caldo: {len(caldo)}, a freddo: {len(freddo)}")
for k in ['avvio_ms', 'riavvio_ms', 'prima_pagina_ms', 'prima_pagina_dopo_riavvio_ms']:
    v = col(caldo, k); print(f"caldo {k}: valori {v}, mediana {st.median(v)}")
for k in ['tot_kib', 'pss_kib']:
    v = [r['ram_dev_server'][k] / 1024 for r in caldo]
    print(f"caldo RAM dev server {'RSS' if k=='tot_kib' else 'PSS'}: {[round(x,1) for x in v]} MiB, media {st.mean(v):.1f} MiB")
for r in freddo:
    print(f"freddo: avvio {r['avvio_ms']} ms, prima pagina {r['prima_pagina_ms']} ms, PSS {r['ram_dev_server']['pss_kib']/1024:.1f} MiB")
for k in ['A_titolo_visibile','A_click_funziona','A_pagina_ricaricata_da_sola','A_contatore_dopo_riavvio','A_pagina_extra_dopo_riavvio','B_pagina_extra_da_spento','B_app_in_piedi_dopo_fallimento','C_ricarica_da_spento_ok']:
    print(f"{k}: {col(caldo+freddo, k)}")

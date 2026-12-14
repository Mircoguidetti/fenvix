#!/usr/bin/env python3
"""Y2 - RAM allocata ma non usata, da tracce pubbliche. METODO 1 (Python). Uso:
    python3 -I Y2_ram_ferma.py <cartella dati>  > Y2_ram_ferma.out
Cosa vendiamo e a chi: livelli DRAM + NVMe (candidato 1) a provider di VM; qui si conta SOLO la quota di memoria
ASSEGNATA a una VM/contenitore che il carico NON usa (limite alto di quanto si puo' spostare senza toccare pagine usate).
"Non usata" non e' "fredda": queste tracce non hanno accessi per pagina (vedi Y2-ram-ferma-dati-pubblici.md).

Dati (scaricati in <cartella dati>, fuori dal repo; comandi esatti):
  Google 2011 [fonte Y2006 schema]: https://storage.googleapis.com/clusterdata-2011-2/
     task_usage/part-00000-of-00500.csv.gz e part-00001 -> goo/tu/part-00000.csv.gz, goo/tu/part-00001.csv.gz
     task_events/part-0000{0,1,2}-of-00500.csv.gz -> goo/te/ ; machine_events/part-00000-of-00001.csv.gz -> goo/
  Alibaba 2018 [fonti Y2003 schema, Y2004]: http://aliopentrace.oss-cn-beijing.aliyuncs.com/v2018Traces/
     container_meta.tar.gz (intero) -> ali/container_meta.csv
     container_usage.tar.gz: SOLO i primi 500.000.000 byte (curl -r 0-499999999), decompressi -> ali/cu_part.csv
     machine_usage.tar.gz: SOLO i primi 300.000.000 byte -> ali/mu_part.csv
  L'ultima riga di un file troncato e' incompleta: si scartano le righe con meno campi del previsto.
Misure:
  Google, per task: non usata = 1 - (media nel tempo di "canonical memory usage") / (memory request).
     Variante: senza la page cache non mappata: 1 - (canonical - unmapped page cache) / request.
     Parco: 1 - somma(uso x tempo) / somma(request x tempo). Server: 1 - somma(uso x tempo)/(capacita' x durata).
  Alibaba, per contenitore: non usata = 1 - media(mem_util_percent)/100 (ipotesi: percentuale della memoria del
     contenitore, mem_size; la documentazione non lo scrive). Parco: pesata con mem_size. Server: 1 - media(mem_util
     della macchina)/100 (include i lavori batch).
"""
import gzip
import os
import sys
from collections import defaultdict


def pct(v, q):
    """Percentile con interpolazione lineare (q in 0..100)."""
    v = sorted(v)
    if not v:
        return float("nan")
    x = (len(v) - 1) * q / 100.0
    i = int(x)
    j = min(i + 1, len(v) - 1)
    return v[i] + (v[j] - v[i]) * (x - i)


def riassunto(nome, v):
    m = sum(v) / len(v)
    print(f"  {nome}: n = {len(v)}  media {100*m:5.1f}%  mediana {100*pct(v,50):5.1f}%  "
          f"p10 {100*pct(v,10):5.1f}%  p25 {100*pct(v,25):5.1f}%  p75 {100*pct(v,75):5.1f}%  p90 {100*pct(v,90):5.1f}%")


def google(d):
    req = {}
    for f in sorted(os.listdir(os.path.join(d, "goo", "te"))):
        with gzip.open(os.path.join(d, "goo", "te", f), "rt") as fh:
            for line in fh:
                c = line.rstrip("\n").split(",")
                if len(c) < 13 or c[10] == "":
                    continue
                req[(c[2], c[3])] = float(c[10])
    cap = {}
    with gzip.open(os.path.join(d, "goo", "machine_events.csv.gz"), "rt") as fh:
        for line in fh:
            c = line.rstrip("\n").split(",")
            if len(c) >= 6 and c[2] in ("0", "2") and c[5] != "":
                cap[c[1]] = float(c[5])  # ultima capacita' dichiarata (eventi ADD=0, UPDATE=2)
    uso = defaultdict(float)   # (job,task) -> somma canonical x dt
    uso_nc = defaultdict(float)
    tempo = defaultdict(float)
    mac_uso = defaultdict(float)
    tmin, tmax = 1e30, 0
    for f in sorted(os.listdir(os.path.join(d, "goo", "tu"))):
        with gzip.open(os.path.join(d, "goo", "tu", f), "rt") as fh:
            for line in fh:
                c = line.rstrip("\n").split(",")
                if len(c) < 11 or c[6] == "":
                    continue
                t0, t1 = int(c[0]), int(c[1])
                dt = (t1 - t0) / 1e6
                if dt <= 0:
                    continue
                k = (c[2], c[3])
                can = float(c[6])
                unm = float(c[8]) if c[8] else 0.0
                uso[k] += can * dt
                uso_nc[k] += max(can - unm, 0.0) * dt
                tempo[k] += dt
                mac_uso[c[4]] += can * dt
                tmin, tmax = min(tmin, t0), max(tmax, t1)
    fr, fr_nc = [], []
    su = sr = sunc = 0.0
    for k, t in tempo.items():
        r = req.get(k)
        if not r or r <= 0:
            continue
        fr.append(1 - uso[k] / t / r)
        fr_nc.append(1 - uso_nc[k] / t / r)
        su += uso[k]
        sunc += uso_nc[k]
        sr += r * t
    print(f"GOOGLE 2011 (contenitori Borg, non VM). Finestra: {(tmax-tmin)/3.6e9:.2f} ore; task con uso: {len(tempo)}; "
          f"con request: {len(fr)}")
    riassunto("per task, non usata (canonical)        ", fr)
    riassunto("per task, non usata (senza cache non mappata)", fr_nc)
    print(f"  parco (pesato con request x tempo): non usata {100*(1-su/sr):5.1f}%  "
          f"(senza cache non mappata {100*(1-sunc/sr):5.1f}%)")
    durata = (tmax - tmin) / 1e6
    srv = [1 - mac_uso[m] / (cap[m] * durata) for m in mac_uso if m in cap and cap[m] > 0]
    riassunto("per server, memoria libera (uso/capacita')", srv)
    tot_cap = sum(cap[m] for m in mac_uso if m in cap)
    tot_uso = sum(mac_uso[m] for m in mac_uso if m in cap) / durata
    print(f"  parco server: memoria non usata {100*(1-tot_uso/tot_cap):5.1f}% della capacita'")
    return fr


def alibaba(d):
    size = {}
    with open(os.path.join(d, "ali", "container_meta.csv")) as fh:
        for line in fh:
            c = line.rstrip("\n").split(",")
            if len(c) >= 8 and c[7] not in ("", "-1", "101"):
                size[c[0]] = float(c[7])
    s = defaultdict(float)
    n = defaultdict(int)
    with open(os.path.join(d, "ali", "cu_part.csv"), errors="replace") as fh:
        for line in fh:
            c = line.rstrip("\n").split(",")
            if len(c) < 11 or c[0] == "" or c[4] == "":
                continue
            u = float(c[4])
            if u < 0 or u > 100:
                continue
            s[c[0]] += u
            n[c[0]] += 1
    fr = []
    sw = swu = 0.0
    for k in s:
        u = s[k] / n[k] / 100
        fr.append(1 - u)
        if k in size and size[k] > 0:
            sw += size[k]
            swu += size[k] * u
    print(f"ALIBABA 2018 (contenitori di servizi online, non VM). Contenitori nella parte scaricata: {len(fr)}")
    riassunto("per contenitore, non usata", fr)
    print(f"  parco (pesato con mem_size): non usata {100*(1-swu/sw):5.1f}%")
    ms = defaultdict(float)
    mn = defaultdict(int)
    p = os.path.join(d, "ali", "mu_part.csv")
    with open(p, errors="replace") as fh:
        for line in fh:
            c = line.rstrip("\n").split(",")
            if len(c) < 9 or c[3] == "":
                continue
            u = float(c[3])
            if u < 0 or u > 100:
                continue
            ms[c[0]] += u
            mn[c[0]] += 1
    srv = [1 - ms[m] / mn[m] / 100 for m in ms]
    riassunto("per server (contenitori + batch), memoria libera", srv)
    return fr


if __name__ == "__main__":
    d = sys.argv[1]
    google(d)
    print()
    alibaba(d)

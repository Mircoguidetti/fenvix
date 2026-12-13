"""Prova 6: la regola, in un posto solo (banco, esegui, analisi)."""
import math


def errori(r):
    """Lavori o anteprime falliti + lavori previsti mai finiti + processi uccisi per memoria (padre, figli, Docker)."""
    oom = int(r["oom"].split("oom_kill ")[1].split()[0]) if "oom_kill " in r["oom"] else 0
    oom = max(oom, r.get("oom_figli", 0), r.get("oom_docker", 0))
    mancanti = max(0, r.get("previsti", 0) - len(r["lavori"]))
    morti = len(r.get("thread_morti", [])) + r.get("thread_vivi", 0)  # thread morti o bloccati: errore, mai silenzio
    return sum(1 for x in r["lavori"] if not x[2]) + sum(1 for x in r["anteprima"] if not x[1]) + mancanti + oom + morti


def q(v, p):
    """Percentile col metodo del rango più vicino."""
    v = sorted(v)
    return v[max(0, math.ceil(p * len(v)) - 1)] if v else None


def regge(r, soglia):
    """Regge: lavoro p99 (p95 con meno di 200 lavori) <= soglia, anteprima p99 (massimo con meno di 100) < 1 s,
    zero errori. Un avvio fallito non regge."""
    if "errore_avvio" in r:
        return False
    lat = [x[1] for x in r["lavori"]]
    p = q(lat, .99) if len(lat) >= 200 else q(lat, .95)
    ant = [x[0] for x in r["anteprima"]]
    pa = (q(ant, .99) if len(ant) >= 100 else max(ant)) if ant else 0.0
    return p is not None and p <= soglia and pa < 1.0 and errori(r) == 0

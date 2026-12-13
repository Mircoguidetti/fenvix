"""Prova 6, analisi (metodo 1). Uso: python3 -I analisi.py CARTELLA [riferimento_N4.json]
Cosa conta, per ogni file COND_K.json:
- lavori: ritardo dalla fine prevista... no: dal momento previsto di inizio alla fine del lavoro (secondi), dopo l'assestamento;
- p50 / p95 / p99 col metodo "rango più vicino" (ceil(q*n)-esimo valore ordinato);
- anteprima: tempo di risposta delle richieste all'anteprima durante l'attesa dell'umano;
- errori: lavori o anteprime falliti (timeout 30 s o risposta diversa da 200) + processi uccisi per memoria (oom_kill);
- failcnt (quante volte si è toccato il limite) si riporta ma non è un errore: sotto pressione lo tocca anche K per lavorare;
- RAM media del padre (usage) e swap medio, letture e scritture di swap al secondo, CPU media della macchina, PSI medi;
- regge = p99 lavoro <= p99 di Nlib a 4 + 0,5 s, p99 anteprima < 1 s, zero errori (con meno di 200 campioni si usa p95).
Scrive anche CARTELLA/lavori.csv (cond,K,tipo,ritardo,ok) per il controllo indipendente con awk."""
import glob, json, math, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from regola import errori, regge as regge_r  # noqa: E402

D = sys.argv[1]


def q(v, p):
    v = sorted(v)
    return v[max(0, math.ceil(p * len(v)) - 1)] if v else None


def leggi(f):
    r = json.load(open(f))
    if "errore_avvio" in r:
        return dict(cond=r["cond"] + (str(r["swappiness"]) if r["cond"] == "K" else ""), K=r["K"], avvio=r["errore_avvio"])
    lat = [x[1] for x in r["lavori"]]
    ant = [x[0] for x in r["anteprima"]]
    m = re.search(r"oom_kill (\d+)", r["oom"])
    oom = max(int(m.group(1)) if m else 0, r.get("oom_figli", 0), r.get("oom_docker", 0))
    err = errori(r)
    c = [x for x in r["campioni"] if x[0] >= 60]  # senza l'assestamento (revisione gstack, punto 8)
    dt = c[-1][0] - c[0][0]
    cpu = (c[-1][9] - c[0][9]) / max(1, c[-1][10] - c[0][10])
    cond = r["cond"] + (str(r["swappiness"]) if r["cond"] == "K" else "")
    return dict(cond=cond, K=r["K"], n=len(lat), p50=q(lat, .5), p95=q(lat, .95), p99=q(lat, .99),
                n_ant=len(ant), ant_p99=q(ant, .99), ant_max=max(ant) if ant else None, err=err, oom=oom,
                failcnt=c[-1][5], ram_mib=sum(x[1] for x in c) / len(c) / 2**20,
                swap_mib=sum(x[4] for x in c) / len(c) / 2**20,
                swin_s=(c[-1][6] - c[0][6]) / dt, swout_s=(c[-1][7] - c[0][7]) / dt,
                majf_s=(c[-1][8] - c[0][8]) / dt, cpu=cpu,
                psi_cpu=sum(x[11] for x in c) / len(c), psi_mem=sum(x[12] for x in c) / len(c),
                psi_io=sum(x[13] for x in c) / len(c), congelate=sum(x[14] for x in c) / len(c),
                fx_cpu=r["fenvixd"].get("cpu_processo_s"), r=r)


tutte = [leggi(f) for f in sorted(glob.glob(f"{D}/*.json")) if "_x1" not in f and "/rip" not in f]  # i punti a 1x a parte
righe = [x for x in tutte if "avvio" not in x]
falliti = [x for x in tutte if "avvio" in x]
rif = [x for x in righe if x["cond"] == "Nlib" and x["K"] == 4]  # revisione esterna, punto 4
soglia = (rif[0]["p99"] + 0.5) if rif else None
with open(f"{D}/lavori.csv", "w") as out:
    for x in righe:
        for t, lat, ok, _ in x["r"]["lavori"]:
            out.write(f"{x['cond']},{x['K']},{t},{lat},{int(ok)}\n")
print(f"soglia lavoro p99 = {soglia}")
print("cond K   n   p50   p95   p99  ant_n ant_p99 err oom failcnt  RAM  swap swin/s swout/s cpu  psiC psiM psiIO cong fxcpu regge")
regge = {}
for x in sorted(righe, key=lambda x: (x["cond"], x["K"])):
    p = x["p99"] if x["n"] >= 200 else x["p95"]
    ok = soglia is not None and regge_r(x["r"], soglia)
    regge.setdefault(x["cond"], []).append((x["K"], ok))
    print(f"{x['cond']:4} {x['K']:2} {x['n']:4} {x['p50']:.3f} {x['p95']:.3f} {x['p99']:.3f}{'' if x['n'] >= 200 else '*'} "
          f"{x['n_ant']:4} {x['ant_p99'] if x['ant_p99'] is None else round(x['ant_p99'], 3)} {x['err']:3} {x['oom']:2} "
          f"{x['failcnt']:7} {x['ram_mib']:5.0f} {x['swap_mib']:5.0f} {x['swin_s']:6.0f} {x['swout_s']:6.0f} "
          f"{x['cpu']:.2f} {x['psi_cpu']:5.1f} {x['psi_mem']:5.1f} {x['psi_io']:5.1f} {x['congelate']:4.1f} "
          f"{x['fx_cpu']} {'SI' if ok else 'no'}")
for x in falliti:
    regge.setdefault(x["cond"], []).append((x["K"], False))
    print(f"{x['cond']:4} {x['K']:2} AVVIO FALLITO: {x['avvio'][:100]}")
print("(* = meno di 200 lavori: regola sul p95)")
for c, v in regge.items():
    mx = 0
    for k, ok in sorted(v):
        if not ok:
            break
        mx = k
    print(f"{c}: regge fino a K = {mx}")

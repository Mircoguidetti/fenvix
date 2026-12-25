"""Da FNX-IR v2 a FNX-IR v0 (T3, D3 di docs/rtl-fpga/n5-clock/PROGETTO-n5.md; contratto FNX-IR-v2.md §3).

Un ciclo della v0 = un tick attivo della v2. Un registro `interno` `fnx_tick` conta i tick attivi del periodo comune
(0..L-1; non c'è se nessun dominio ne ha bisogno); ogni dominio ha un'abilitazione:
  const 1 se ha un fronte in ogni tick attivo (e sempre per il dominio *), altrimenti OR di eq(fnx_tick, s);
registro:  next = mux(E, V, mux(en, mux(R, V, d), q))  (senza areset: mux(en, d, q); con en = const 1 senza il mux;
           con E = R, reset attivo alto da porta: mux(R, V, mux(en, d, q)), come la v0 di oggi);
memw:      abilitazione and en.
Il risultato è letto di nuovo con il lettore stretto della v0 prima di essere restituito.

Uso: python3 -I abbassa.py ingresso.fnx2 -o uscita.fnx
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import calendario as cal  # noqa: E402
import fnx2  # noqa: E402
from fnx2 import fnx0  # noqa: E402

CLOCK_BASE = "fnx_clock_base"
CONTATORE = "fnx_tick"


def abbassa(f, abilitazioni="eq"):
    """f: Fnx2 (già controllato). Ritorna (Fnx v0, informazioni).
    abilitazioni: "eq" = OR di eq(fnx_tick, s) (D3); "maschera" = bit `fnx_tick` di una costante di L bit
    (shru + extract: 2 operazioni per dominio qualunque sia il numero dei suoi tick; misura in T7)."""
    f, contenuti = f.take_images()
    f.controlla()
    h, attivi = cal.tick_attivi(f.clocks, f.domini_usati())
    n_att = len(attivi)
    g = fnx0.Fnx()
    g.nome = f.nome
    g.clock = CLOCK_BASE
    mappa = {}
    for i, nome, w in f.ingressi:
        mappa[i] = g.ingresso(nome, w)
    for i, d in f.regs.items():
        mappa[i] = g.registro(d["nome"], d["larghezza"], d["init"], d["interno"])
    for i, d in f.mems.items():
        mappa[i] = g.memoria(d["nome"], d["larghezza"], d["profondita"], d["vnome"])
    # domini che non hanno un fronte in ogni tick attivo: servono il contatore e un'abilitazione
    tick_di = {}
    for k, (_t, doms) in enumerate(attivi):
        for d in doms:
            tick_di.setdefault(d, []).append(k)
    serve_contatore = any(len(tick_di.get(d, [])) < n_att for d in f.domini_usati())
    tick = None
    if serve_contatore:
        wt = max(1, (n_att - 1).bit_length())
        tick = g.registro(CONTATORE, wt, 0, interno=True)
    for i, (nome, w, args, interi) in f.nodi.items():
        if nome == "memr":
            a = [mappa[args[0]], mappa[args[1]]]
        else:
            a = [mappa[x] for x in args]
        mappa[i] = g.op(nome, w, a, interi)
    uno = None

    def const1():
        nonlocal uno
        if uno is None:
            uno = g.op("const", 1, [], [1])
        return uno

    abil = {}

    def en_dominio(d):
        """None = sempre abilitato (const 1)."""
        if d == fnx2.OGNI_TICK or len(tick_di.get(d, [])) == n_att:
            return None
        if d not in abil and abilitazioni == "maschera" and len(tick_di[d]) >= 2:
            maschera = sum(1 << s for s in tick_di[d])
            sp = g.op("shru", n_att, [g.op("const", n_att, [], [maschera]), tick])
            abil[d] = g.op("extract", 1, [sp], [0])
        if d not in abil:
            wt = g.larghezza(tick)
            termini = [g.op("eq", 1, [tick, g.op("const", wt, [], [s])]) for s in tick_di[d]]
            e = termini[0]
            for x in termini[1:]:
                e = g.op("or", 1, [e, x])
            abil[d] = e
        return abil[d]

    def en_con_porta(d, porta):
        e = en_dominio(d)
        if porta is None:
            return e
        p = mappa[porta]
        return p if e is None else g.op("and", 1, [e, p])

    if tick is not None:
        wt = g.larghezza(tick)
        fine = g.op("eq", 1, [tick, g.op("const", wt, [], [n_att - 1])])
        piu = g.op("add", wt, [tick, g.op("const", wt, [], [1])])
        g.prossimo(tick, g.op("mux", wt, [fine, g.op("const", wt, [], [0]), piu]))
    for i, d in f.regs.items():
        q, dato, w = mappa[i], mappa[d["next"]], d["larghezza"]
        dom, porta = f.dom_reg[i]
        en = en_con_porta(dom, porta)
        if i in f.areset:
            r, v, e = (mappa[x] for x in f.areset[i])
            if e == r:      # reset attivo alto da porta: mux(R, V, mux(en, d, q))
                interno = dato if en is None else g.op("mux", w, [en, dato, q])
                nxt = g.op("mux", w, [r, v, interno])
            else:
                interno = g.op("mux", w, [r, v, dato])
                if en is not None:
                    interno = g.op("mux", w, [en, interno, q])
                nxt = g.op("mux", w, [e, v, interno])
        else:
            nxt = dato if en is None else g.op("mux", w, [en, dato, q])
        g.prossimo(q, nxt)
    for m, d in f.mems.items():
        for (en_w, ind, dato), (dom, porta) in zip(d["scritture"], f.dom_memw.get(m, [])):
            en = en_con_porta(dom, porta)
            e = mappa[en_w] if en is None else g.op("and", 1, [mappa[en_w], en])
            g.scrivi(mappa[m], e, mappa[ind], mappa[dato])
    for nome, v in f.uscite:
        g.uscita(nome, mappa[v])
    g = g.with_images(contenuti)            # stessi nomi di memoria: il contenuto passa com'è
    testo = g.testo()
    g2 = fnx0.leggi_testo(testo, images=True)            # il risultato deve passare il lettore stretto della v0
    if g2.testo() != testo:
        raise fnx2.ErroreFnx2("abbassa: il testo v0 non torna uguale dal lettore (errore interno)")
    info = {"abilitazioni": abilitazioni, "periodo_comune": h, "tick_attivi": n_att, "contatore_bit": g.larghezza(tick) if tick is not None else 0,
            "attivi": attivi}
    return g, info


def main(argv):
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("ingresso")
    p.add_argument("-o", required=True)
    a = p.parse_args(argv)
    try:
        f = fnx2.leggi_testo(open(a.ingresso).read(), images=True)
        g, info = abbassa(f)
    except (fnx2.ErroreFnx2, fnx0.ErroreFnx, cal.ErroreCalendario) as e:
        print(f"ERRORE: {e}", file=sys.stderr)
        return 2
    with open(a.o, "w") as out:
        out.write(g.testo())
    print(f"{g.nome}: periodo comune {info['periodo_comune']} tick base, {info['tick_attivi']} tick attivi, "
          f"contatore {info['contatore_bit']} bit, {len(g.nodi)} operazioni, {len(g.regs)} registri")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

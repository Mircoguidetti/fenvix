"""Prova delle prove del compilatore: ogni guasto messo apposta in `dividi.py`, `calendario.py`, `compila.py` o
`bilancia.py` (C5a) deve far fallire almeno una prova di `test_compila.py` (regola del progetto: nessuna prova senza
un errore che prenderebbe).

Uso: /home/claude/strumenti/venv/bin/python test/test_guasti_compila.py   (da compilatore/). Esce con 1 se un guasto
passa.
"""
import os
import sys
import types

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import test_compila as TC  # noqa: E402

FILE = ('dividi', 'calendario', 'registri', 'lut', 'compila', 'bilancia', 'mgen')   # in ordine: ognuno importa i precedenti
SORGENTE = {n: open(os.path.join(QUI, '..', n + '.py')).read() for n in FILE}

# C5a: la coda prende l'arrivo delle foglie dal grafo di prima del bilanciamento (rilievo del giro 3)
_CODA = "        coda = [(prof.get(x, 0), next(ordine), x) for x in foglie]"
_CODA_DAL_GRAFO_DI_PRIMA = (
    "        p0 = {}\n"
    "        for e in W.istr:\n"
    "            if e['rd'] is not None:\n"
    "                p0[e['rd']] = 0 if e['nome'] == 'SET' else 1 + max(\n"
    "                    (p0.get(e[c], 0) for c in CAMPI_REG if c in e), default=0)\n"
    "        coda = [(p0.get(x, 0), next(ordine), x) for x in foglie]")

GUASTI = {
    # calendario.py
    'latenza ignorata': ('calendario', "collega(src, chi, L)", "collega(src, chi, 1)"),
    'invio senza salti': ('calendario', "collega(s, chi, L + s.h + 1)", "collega(s, chi, L + 1)"),
    'LST prima delle LLD': ('calendario', "            for a in lld[d['mem']]:\n                collega(a, z, 1)",
                            "            pass"),
    'ordine delle LST perso': ('calendario', "collega(ultima_lst[d['mem']], z, 1)", "pass"),
    'padrone prima delle letture': ('calendario', "            collega(r, w, 1)", "            pass"),
    'copia prima delle letture': ('calendario', "                collega(r, s, 0)", "                pass"),
    'copia non mandata': ('calendario', "        for c in P.copie[x]:\n            h = salti",
                          "        for c in []:\n            h = salti"),
    'invio tolto': ('calendario', "            if src.core == c:\n                collega(src, chi, L)",
                    "            if True:\n                collega(src, chi, L)"),
    'collegamenti non controllati': ('calendario', "if usa & collegamenti or arr in arrivi:", "if arr in arrivi:"),
    'porta di arrivo non controllata': ('calendario', "if usa & collegamenti or arr in arrivi:",
                                        "if usa & collegamenti:"),
    'registro riusato troppo presto': ('calendario', "occupati[0][0] <= inizio:", "occupati[0][0] <= inizio + 1:"),
    'uscita non fissa': ('calendario', "fine = INF if z.scrive in uscite else fine_lettura",
                         "fine = fine_lettura"),
    'VCPL senza i salti': ('calendario', "z.t + (L + z.h + 1 if z.tipo", "z.t + (L + 1 if z.tipo"),
    # dividi.py
    'catena di riporto divisa': ('dividi', "unisci(k, prod[d['c']])", "pass"),
    'GETC lontano dal riporto': ('dividi', "unisci(k, prod[d['a']])", "pass"),
    'memoria divisa': ('dividi', "                    unisci(k, primo_di[d['mem']])", "                    pass"),
    'memorie oltre W non spostate': ('dividi', "        if not pieni:\n            return dove",
                                     "        if True:\n            return dove"),
    'memoria troppo grande accettata': ('dividi', "    raise ErroreDividi(f'le memorie ({sum(parole.values())} parole)",
                                        "    return dove\n    raise ErroreDividi(f'le memorie ({sum(parole.values())} parole)"),
    'salti solo in x': ('dividi', "return (b % NX - a % NX) % NX + (b // NX - a // NX) % NY",
                        "return (b % NX - a % NX) % NX"),
    # compila.py
    'NOP contato male': ('compila', "out.append(ISA.codifica(tab, 'NOP', n=n))",
                         "out.append(ISA.codifica(tab, 'NOP', n=n + 1))"),
    'NOP lungo non spezzato': ('compila', "n = min(z.t - ciclo, NOP_MAX)", "n = z.t - ciclo"),
    'memorie sovrapposte': ('compila', "membase[m] = uso[c]", "membase[m] = 0"),
    'parola della voce ignorata': ('compila', "campi['base'] = membase[d['mem']] + d['i']",
                                   "campi['base'] = membase[d['mem']]"),
    'copie senza valore iniziale': ('compila', "for c in [Pn.padrone[x]] + Pn.copie[x]:",
                                    "for c in [Pn.padrone[x]]:"),
    'copie per parola': ('compila', "copie.append([posto(c, x) if c in Pn.copie[x] else posto(Pn.padrone[x], x) "
                                    "for x in s['parole']])",
                         "copie.append([posto(c, x) for x in s['parole'] if c in Pn.copie[x]])"),
    'costante sbagliata in init': ('compila',
                                   "            if v:\n                init[c][Pn.reg[(c, x)]] = v\n    cores",
                                   "            if v:\n                init[c][Pn.reg[(c, x)]] = v ^ 1\n    cores"),
    'limite dei registri largo': ('calendario', "if n > 2048:", "if n > 4096:"),
    'limite delle parole largo': ('compila', "if len(p) > P_MAX}", "if len(p) > 2 * P_MAX}"),
    'memoria più grande di una URAM rifiutata': ('compila', "return min(max(URAM, -(-piu_grande // URAM) * URAM), W_MAX)",
                                                 "return URAM"),
    'ingresso in un solo posto': ('compila', "for c in sorted(Pn.ingr)\n", "for c in sorted(Pn.ingr)[:1]\n"),
    # compila.py, scelta di k (C5a)
    'primo k che sta': ('compila', "return min(k for k, v in vcpl.items() if v <= tolleranza * migliore)",
                        "return min(vcpl)"),
    'k migliore invece del più piccolo vicino': ('compila', "return min(k for k, v in vcpl.items() if v <= "
                                                 "tolleranza * migliore)",
                                                 "return min(vcpl, key=vcpl.get)"),
    'tolleranza stretta (< invece di <=)': ('compila', "if v <= tolleranza * migliore)",
                                            "if v < tolleranza * migliore)"),
    # bilancia.py (C5a)
    'figlio usato due volte nell\'albero': ('bilancia', "associativa(W.istr[j]) and usi[x] == 1",
                                           "associativa(W.istr[j]) and usi[x] >= 1"),
    'operazioni mescolate': ('bilancia', "return j is not None and W.istr[j]['nome'] == nome and",
                             "return j is not None and"),
    'foglia persa': ('bilancia', "        alberi += 1\n", "        alberi += 1\n        foglie = foglie[:-1]\n"),
    'foglia ripetuta': ('bilancia', "            else:\n                foglie.append(x)",
                        "            else:\n                foglie.append(x)\n"
                        "                foglie += foglie[:1] * (len(foglie) == 2)"),
    'usi solo da a e b': ('bilancia', "    for d in W.istr:\n        for c in CAMPI_REG:",
                          "    for d in W.istr:\n        for c in ('a', 'b'):"),
    'SET con profondità 1': ('bilancia', "prof[d['rd']] = 0 if d['nome'] == 'SET' else",
                             "prof[d['rd']] = 1 if d['nome'] == 'SET' else"),
    'nodi nuovi a profondità 0 nella coda': ('bilancia', "heapq.heappush(coda, (prof[v], next(ordine), v))",
                                             "heapq.heappush(coda, (0, next(ordine), v))"),
    'nodi nuovi in coda un passo dopo': ('bilancia', "heapq.heappush(coda, (prof[v], next(ordine), v))",
                                         "heapq.heappush(coda, (prof[v] + 1, next(ordine), v))"),
    'arrivo delle foglie dal grafo di prima': ('bilancia', _CODA, _CODA_DAL_GRAFO_DI_PRIMA),
    'migliore = VCPL del k più grande': ('compila', "    migliore = min(vcpl.values())",
                                         "    migliore = vcpl[max(vcpl)]"),
    'K_MAX 64': ('compila', "K_MAX, TOLLERANZA = 256, 1.05", "K_MAX, TOLLERANZA = 64, 1.05"),
    'L ignorata nella ricerca di k': ('compila', "provati[k] = compila_k(W, k, L, tab, disposizione, esporta)",
                                      "provati[k] = compila_k(W, k, 14, tab, disposizione, esporta)"),
    # mgen.py (C5a)
    'mgen: k-max di base 64': ('mgen', "p.add_argument('--k-max', type=int, default=compila.K_MAX)",
                               "p.add_argument('--k-max', type=int, default=64)"),
    'mgen: bilanciamento al contrario': ('mgen', "    if not a.senza_bilancia:", "    if a.senza_bilancia:"),
    # lut.py (C5)
    'LUT: figlio usato due volte preso': ('lut', "if j is not None and j not in preso and logica(j) and usi[x] == 1:",
                                         "if j is not None and j not in preso and logica(j) and usi[x] >= 1:"),
    'LUT: più di 4 foglie': ('lut', "                    if len(nuove) <= 4:", "                    if len(nuove) <= 5:"),
    'LUT: bit della tavola nell\'ordine sbagliato': ('lut', "val0 = {x: (basso >> i) & 1 for i, x in enumerate(foglie)}",
                                                    "val0 = {x: (basso >> (n - 1 - i)) & 1 for i, x in enumerate(foglie)}"),
    'LUT: foglie non nell\'ordine della classe': ('lut', "            ordinate[p[i]] = posti[i]",
                                                 "            ordinate[i] = posti[i]"),
    'LUT: foglie nell\'ordine rovesciato': ('lut', "            ordinate[p[i]] = posti[i]",
                                           "            ordinate[i] = posti[p[i]]"),
    'LUT: limite di 32 tolto': ('lut', "tenute = sorted(guadagno, key=lambda c: (-guadagno[c], c))[:voci]",
                                "tenute = sorted(guadagno, key=lambda c: (-guadagno[c], c))[:voci + 8]"),
    'LUT: classi meno utili tenute': ('lut', "tenute = sorted(guadagno, key=lambda c: (-guadagno[c], c))[:voci]",
                                      "tenute = sorted(guadagno, key=lambda c: (guadagno[c], c))[:voci]"),
    'LUT: NOT come foglia normale': ('lut', "if d['nome'] == 'XOR' and x in prod and I[prod[x]]['nome'] == 'SET'",
                                     "if False and x in prod and I[prod[x]]['nome'] == 'SET'"),
    'LUT: riporto non controllato': ('lut', "            and d['rd'] not in riporti", "            and True"),
    'LUT: classi scelte per numero di coni': ('lut', "guadagno[c] += len(dentro) - 1", "guadagno[c] += 1"),
    'LUT: classi scelte per coni più istruzioni': ('lut', "guadagno[c] += len(dentro) - 1", "guadagno[c] += len(dentro)"),
    'M-GEN: cammino senza la LUT': ('mgen', "Wc = W if a.senza_lut else lut.fondi(W)[0]", "Wc = W"),
    'LUT: riporto di SUBB non controllato': ('lut', "if d['nome'] in ('ADDC', 'SUBB'):", "if d['nome'] in ('ADDC',):"),
    'LUT: riporto di GETC non controllato': ('lut', "        elif d['nome'] == 'GETC':", "        elif False:"),
    'LUT: origine dei valori tolti tenuta': ('lut', "    for k in tolte:\n", "    for k in []:\n"),
    'LUT: origine non rifatta': ('lut', "            W2.origine[d['rd']] = ('istr', j)", "            pass"),
    'LUT: seconda passata accettata': ('lut', "    if hasattr(W, 'tabella') or any(", "    if False and any("),
    'LUT: cono senza foglie accettato': ('lut', "if len(dentro) > 1 and foglie:", "if len(dentro) > 1:"),
    'LUT: nessuna voce accettata': ('lut', "if not 1 <= voci <= VOCI:", "if not 0 <= voci <= VOCI:"),
    'LUT: origine di chi chiama cambiata': ('lut', "W2.origine = list(W.origine)", "W2.origine = W.origine"),
    'LUT: ordini delle foglie non uniti': ('lut', "for p in ORDINI)", "for p in ORDINI[:1])"),
    'LUT: tabella non scritta nei core': ('compila', "'tabella': list(getattr(W, 'tabella', [0] * 32))",
                                          "'tabella': [0] * 32"),
    'ordine di arrivo ignorato': ('bilancia', "coda = [(prof.get(x, 0), next(ordine), x) for x in foglie]",
                                  "coda = [(0, next(ordine), x) for x in foglie]"),
}


def carica(nome, dove, vecchio, nuovo):
    volte = SORGENTE[dove].count(vecchio)
    assert volte == 1, f'guasto "{nome}": il testo da cambiare compare {volte} volte in {dove}.py'
    vecchi = {n: sys.modules.get(n) for n in FILE}
    try:
        for n in FILE:
            mod = types.ModuleType(n)
            mod.__file__ = os.path.join(QUI, '..', n + '.py')
            testo = SORGENTE[n].replace(vecchio, nuovo) if n == dove else SORGENTE[n]
            sys.modules[n] = mod
            exec(compile(testo, n + '_guasto', 'exec'), mod.__dict__)
        return sys.modules['compila'], sys.modules['bilancia'], sys.modules['mgen'], sys.modules['lut']
    finally:
        for n, m in vecchi.items():
            sys.modules[n] = m


def prove():
    return [f for n, f in vars(TC).items() if n.startswith('prova_')]


def main():
    giusto = TC.COMP, TC.BIL, TC.MG, TC.LT
    for f in prove():
        f()
    persi = []
    for nome, (dove, vecchio, nuovo) in GUASTI.items():
        TC.COMP, TC.BIL, TC.MG, TC.LT = carica(nome, dove, vecchio, nuovo)
        preso = False
        for f in prove():
            try:
                f()
            except Exception:
                preso = True
                break
        print(f'{"preso    " if preso else "NON PRESO"} {nome}', flush=True)
        if not preso:
            persi.append(nome)
    TC.COMP, TC.BIL, TC.MG, TC.LT = giusto
    if persi:
        print(f'test_guasti_compila: {len(persi)} guasti non presi: {persi}')
        sys.exit(1)
    print(f'test_guasti_compila: {len(GUASTI)} guasti, tutti presi')


if __name__ == '__main__':
    main()

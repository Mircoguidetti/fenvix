"""The Python programs that `schedule.cpp`, `graph.py` and `search.py` must agree with (proof P1), run from outside.

Two rules of the v4 are not in them, so they are added here to a private copy: one XSEND per cycle in the lane, done after L cycles.
Everything else is the text of `calendario_vincolato.py`, unchanged.
"""
import inspect
import types

import paths  # noqa: F401
import calendario_corsia as CC
import calendario_vincolato as CV
import corsia_lr10
import graph as G
import schedule as S

XSEND_RULE = (("                if z.tipo in CC.INVII:\n", """                if in_corsia and z.tipo == 'xinvio':
                    if xsend_at == t:
                        scartati.append((p, n))
                        continue
                    xsend_at = t
                if z.tipo in CC.INVII:
"""), ("    copie_mancanti = 0\n", "    copie_mancanti = 0\n    xsend_at = -1\n"))


def _with_rules():
    text = inspect.getsource(CV.calendario_vincolato)
    for old, new in XSEND_RULE:
        assert text.count(old) == 1, f'the reference has changed: {old!r}'
        text = text.replace(old, new)
    space = dict(CV.__dict__)
    exec(compile(text, 'calendario_vincolato with the v4 rules', 'exec'), space)
    return space


SPACE = _with_rules()


class Rules(CC.Regole):
    def durata(self, z):
        return self.L if z.tipo == 'xinvio' else super().durata(z)


class PlainGraph(G.Graph):
    """without XRCV and XSEND: the graph of the lane studies, where inputs are registers written by the host"""

    def _add_inputs_and_outputs(self):
        pass


def fixed_values(graph):
    """like `schedule.fixed_values`, plus the inputs that the lane reads as registers"""
    return FIXED(graph) + [(x, 1) for x in sorted(graph.plan.ingr.get(graph.lane, ()))]


FIXED = S.fixed_values


def rules(graph):
    for z in graph.nodes:
        if graph.is_xrcv(z):
            z.tipo = 'xrcv'                                 # so that nobody looks for its instruction
    return Rules(graph.plan, graph.NX, graph.NY, graph.L, graph.Lf, 8, graph.Sc, 'isa', 1)


def schedule(graph, rounds, depth):
    """-> (best VCPL, history, {'posto', 'porta', 'banco'}), cycles in the nodes. Raises ErroreTetto when it gets stuck"""
    SPACE['OPZ'].prof = depth
    SPACE['ULTIMO'].clear()                                # it is kept by memory address: an old plan could have had the same one
    R = rules(graph)
    CC.calendario_lista, old = SPACE['calendario_vincolato'], CC.calendario_lista
    try:
        v, history = CC.migliora(graph.plan, R, 'gruppo', rounds)
    finally:
        CC.calendario_lista = old
    return v, history, SPACE['ULTIMO'].pop(id(graph.plan), {'posto': {}, 'porta': {}, 'banco': {}})


def refine(kind, W, div, L, Lf, Sc, depth, options, base, first):
    """`affina` of the reference on graphs of the given kind -> (VCPL, lane instructions, history)"""
    SPACE['OPZ'].prof = depth
    saved = CC.calendario_lista, CC.piano_senza_calendario, CC.Regole, CC.divisione_con_corsia, CC.ULTIMO
    CC.calendario_lista, CC.Regole = SPACE['calendario_vincolato'], Rules
    CC.divisione_con_corsia = corsia_lr10.con_catene(saved[3])

    def plan(W, div, L, _exported):
        g = kind(W, div, L, Lf, Sc)
        rules(g)
        return g.plan
    CC.piano_senza_calendario = plan
    a = types.SimpleNamespace(L=L, Lf=Lf, nf=8, salto=Sc, salto_ff=1, migliora=options.rounds, affina=options.steps,
                              migliora_affina=options.step_rounds, pazienza=options.patience)
    try:
        P0 = plan(W, div, L, {})
        nodes = {z.k: z.n for z in P0.nodi if z.tipo == 'op'}
        fast = {nodes[k] for k in first}
        d2, _n, _removed = CC.divisione_con_corsia(W, div, P0.nodi, fast, 'gruppo', 8)
        P = plan(W, d2, L, {})
        R = Rules(P, div.NX, div.NY, L, Lf, 8, Sc, 'isa', 1)
        v, _history = CC.migliora(P, R, 'gruppo', options.rounds)
        v, _n, history, P, R = CC.affina(W, div, L, {}, P0, fast, 'gruppo', 'isa', a, (P, R, v, options.rounds))
        return v, sum(z.tipo == 'op' and z.core == R.base for z in P.nodi), history      # its own count leaves out the rest of the chains
    finally:
        CC.calendario_lista, CC.piano_senza_calendario, CC.Regole, CC.divisione_con_corsia, CC.ULTIMO = saved
        SPACE['ULTIMO'].clear()

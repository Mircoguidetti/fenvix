"""Quanto cambia il VCPL del PicoRV32 k 4 a gruppo se la catena entra intera nella corsia (`con_catene`)? La corsa pubblicata, con le stesse opzioni.
Uso: venv-o8/python -I prova_k4.py > risultati/prova-k4.txt"""
import contextlib
import json
import os
import sys
import tempfile

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import conta_riporti as C  # noqa: E402
import corsia_lr10  # noqa: E402

CC = C.CC
CC.divisione_con_corsia = corsia_lr10.con_catene(CC.divisione_con_corsia)
chip, F, k, Lf, s, nf, opz = C.corse()['m1_k4_Lf2_s2']
opz = ['gruppo:isa,gruppo:fuso' if x == '$TUTTE' else x for x in opz]
with tempfile.TemporaryDirectory() as tmp, open(os.path.join(C.CORSIA, 'risultati', 'm1_k4_Lf2_s2.json')) as h:
    pub = json.load(h)['fpga'][0]['varianti']
    usc = os.path.join(tmp, 'k4.json')
    with contextlib.redirect_stdout(sys.stderr):
        CC.main([chip, F, k, usc, '--Lf', Lf, '--salto', s, '--nf', nf, '--registri'] + opz)
    with open(usc) as g:
        for var, m in json.load(g)['fpga'][0]['varianti'].items():
            print(var, 'con_catene', *(x['vcpl_corsia'] if y is None else x[y]['vcpl'] for x, y in ((m, None), (m, 'migliorato'), (m, 'affinato'))),
                  'pubblicato', *(x['vcpl_corsia'] if y is None else x[y]['vcpl'] for x, y in ((pub[var], None), (pub[var], 'migliorato'), (pub[var], 'affinato'))))

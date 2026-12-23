"""Il conto veloce per i chip grandi: il primo calendario di ogni forma ("A lista", invio `isa`), senza i piani B. Sul Rocket piccolo e sul PicoRV32 il
conto è già quello finale in tutti i calendari, ma il piano B 2 aggiunge istruzioni alla corsia: qui il B 2 NON è contato.
Il calendario deve avere il VCPL "A lista" pubblicato. Con `con_catene` conta solo la divisione, senza rifare il calendario.
Uso: venv-o8/python -I conta_primo.py NOME... [--tsv CARTELLA]        una riga per forma"""
import argparse
import hashlib
import json
import os
import sys
import tempfile
import time

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import conta_riporti as C  # noqa: E402
import corsia_lr10  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument('nomi', nargs='+')
ap.add_argument('--tsv')
o = ap.parse_args()
CC, misura, verifica, divisione, ora, nome = C.CC, C.CC.misura_fpga, C.CC.verifica, C.CC.divisione_con_corsia, {}, ''


def misura_fpga(W, div, L, esporta, P0, aa):
    ora.update(W=W, trovati=[])
    return misura(W, div, L, esporta, P0, aa)


def dividi(W, div, nodi, veloce, modo, nf):
    ora['cc'] = C.conta(W, corsia_lr10.con_catene(divisione)(W, div, nodi, veloce, modo, nf)[0].core, div.NX * div.NY)[0]['legami_spezzati']
    return divisione(W, div, nodi, veloce, modo, nf)


def verifica_e_conta(P, R, modo, vcpl):
    err, core = verifica(P, R, modo, vcpl), {z.k: z.core for z in P.nodi if z.tipo == 'op'}
    n, rotti = C.conta(ora['W'], core, R.base)
    ora['trovati'].append((modo, vcpl, n, err, C.danno(ora['W'], rotti), ora['cc']))
    if o.tsv:
        C.scrivi_tsv(o.tsv, f'{nome}-{modo}', ora['W'], core, R.base)
    return err


CC.misura_fpga, CC.verifica, CC.divisione_con_corsia = misura_fpga, verifica_e_conta, dividi
for nome in o.nomi:
    t0 = time.time()
    C.GIUSTI.clear()
    C.DANNI.clear()
    chip, F, k, Lf, s, nf, _opz = C.corse()[nome]
    with open(chip, 'rb') as h, open(os.path.join(C.CORSIA, 'risultati', nome + '.json')) as g:
        pub = json.load(g)
        assert hashlib.sha256(h.read()).hexdigest()[:16] == pub['sha'], f'{chip}: non è il chip pubblicato'
    with tempfile.TemporaryDirectory() as tmp:
        CC.main([chip, F, k, os.path.join(tmp, 'x.json'), '--Lf', Lf, '--salto', s, '--nf', nf, '--varianti', 'gruppo:isa,separati:isa'])
    assert [t[0] for t in ora['trovati']] == ['gruppo', 'separati']
    for modo, v, n, err, d, cc in ora['trovati']:
        assert v == pub['fpga'][0]['varianti'][modo + ':isa']['vcpl_corsia'], (nome, modo, v, 'non è il VCPL a lista pubblicato')
        print(f"{nome}\t{modo}\ta lista {v}\tspezzati {n['legami_spezzati']} di {n['legami']}\tcatene {n['catene_spezzate']} di {n['catene']}\t{n['da_a']}"
              f"\tcicli sbagliati {d['cicli_sbagliati']} di {d['prove']}\terrori di verifica {err}\tcon_catene {cc}\t{time.time() - t0:.0f} s", flush=True)

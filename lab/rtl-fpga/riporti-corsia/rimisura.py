"""Rifà la forma scelta della corsia (un gruppo da 8 posti, invio `isa`, banchi a 4 copie) con le catene di riporto intere (`con_catene`).

Stesso programma e stesse opzioni della corsa pubblicata (`registri/vincolo.py`), usato da fuori: cambia solo la divisione delle istruzioni.
Per ogni calendario (a lista, piano B 1, piano B 2) si contano i legami spezzati e si rifanno i controlli in due modi: `verifica` e `verifica_banchi`
(quelli del programma) e `corsia-lr10/ricontrolla.py`, che parte dalle istruzioni del chip. Al primo errore il programma salva il calendario
(NOME-errore.pkl) e si ferma.
--giri: piano B, una ricerca più lunga al posto di quella pubblicata, per esempio --giri="--migliora 30 --affina 30 --pazienza 8 --migliora-affina 10"
(la corsa lunga del Rocket a 6 core); il nome dell'uscita finisce in -lunga.
--verilator: rigioca il calendario finale nella corsia in Verilator, come `registri/prova_da_capo.py`.

Uso: venv-o8/python -I rimisura.py NOME [--verilator] [--giri="OPZIONI"] --o CARTELLA [--tsv CARTELLA]"""
import argparse
import hashlib
import inspect
import json
import os
import sys
import tempfile

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import conta_riporti as C  # noqa: E402
import corsia_lr10  # noqa: E402
import ricontrolla  # noqa: E402
import vincolo  # noqa: E402

CC, CV = C.CC, C.CV
COLONNE = ('lista', 'B1', 'B2')
ricontrolla.lr10.o8.PASSO[1] = 0                 # memoria in ogni core, come nelle corse pubblicate


def main():
    a = argparse.ArgumentParser()
    a.add_argument('nome')
    a.add_argument('--verilator', action='store_true')
    a.add_argument('--giri')
    a.add_argument('--o', required=True)
    a.add_argument('--tsv')
    o = a.parse_args()
    corsa = C.corse()[o.nome]
    chip, nome = corsa[0], o.nome + ('-lunga' if o.giri else '')
    if o.giri:                                       # vincolo.py cambia solo la variante che segue --varianti
        vincolo.corse = lambda: {o.nome: (*corsa[:6], ['--varianti', 'gruppo:isa', *o.giri.split()])}
    with open(chip, 'rb') as h, open(os.path.join(C.CORSIA, 'risultati', o.nome + '.json')) as g:
        assert hashlib.sha256(h.read()).hexdigest()[:16] == json.load(g)['sha'], f'{chip}: non è il chip pubblicato'
    ora, trovati, misura, verifica = {}, [], CC.misura_fpga, CC.verifica

    def misura_fpga(W, div, L, esporta, P0, aa):
        ora.update(W=W, div=div, esporta=esporta)
        return misura(W, div, L, esporta, P0, aa)

    def verifica_e_conta(P, R, modo, vcpl):
        err = verifica(P, R, modo, vcpl)
        if any(R.veloce(z.core) for z in P.nodi):
            W = ora['W']
            core = {z.k: z.core for z in P.nodi if z.tipo == 'op'}
            n, _rotti = C.conta(W, core, R.base)
            banchi, regs, mancanti = CV.verifica_banchi(P, R)
            d = dict(corsia_lr10.disegno(P, R, ora['div'], ora['esporta']), vcpl=vcpl)
            altri, num = ricontrolla.controlla(W, ora['esporta'], d, d['NX'] * d['NY'], 1)     # tutti i posti del toro: 128 pezzi stanno su 12 x 11
            n.update(colonna=COLONNE[len(trovati)], vcpl=vcpl, istruzioni_corsia=sum(1 for c in core.values() if c >= R.base),
                     registri_max_banco=max(regs.values()), ricontrolla=num)
            if n['legami_spezzati'] or err or banchi or mancanti or altri:
                corsia_lr10.salva(os.path.join(o.o, nome + '-errore.pkl'), d)
                raise SystemExit(f'{nome} {n}: errori {err} {banchi} {mancanti} {altri}')
            trovati.append(n)
            if o.tsv:
                C.scrivi_tsv(o.tsv, f"{nome}-catene-{n['colonna']}", W, core, R.base)
            A = CV.ULTIMO[id(P)]
            ora['disegno'] = d
            ora['cap'] = dict(P=P, R=R, vcpl=vcpl, posto=dict(A['posto']), porta=dict(A['porta']), banco=dict(A['banco']), t={z.n: z.t for z in P.nodi}, regs=regs)
        return err
    CC.misura_fpga, CC.verifica, CC.divisione_con_corsia = misura_fpga, verifica_e_conta, corsia_lr10.con_catene(CC.divisione_con_corsia)
    with tempfile.TemporaryDirectory() as tmp:
        reg = os.path.join(tmp, 'registri')
        os.makedirs(os.path.join(reg, 'risultati'))
        os.symlink(os.path.realpath(os.path.join(C.CORSIA, 'risultati')), os.path.join(tmp, 'risultati'))
        vincolo.QUI = reg
        sys.argv = ['vincolo.py', o.nome]
        vincolo.main()
        with open(os.path.join(reg, 'risultati', f'vincolo-{o.nome}-gruppo-n4.json')) as h:
            v = json.load(h)
            r = v['fpga'][0]
        out = {'corsa': nome, 'opzioni': v['argv'][4:], 'calendari': trovati, 'vincolo': r}
        assert [n['vcpl'] for n in trovati] == [r['vcpl_lista'], r['vcpl_b1'], r['vcpl_b2']], out
        if o.verilator:
            import prova_da_capo as D
            for f in ('corsia.v', 'tb_dacapo.sv'):
                os.symlink(os.path.realpath(os.path.join(C.REGISTRI, f)), os.path.join(reg, f))
            D.QUI, D.cattura = reg, lambda _nome: [ora['cap']]      # il calendario appena fatto, senza rifarlo
            src, fissa = inspect.getsource(D.main), "f'/tmp/da_capo_{a.nome}'"
            assert src.count(fissa) == 1
            exec(src.replace(fissa, repr(os.path.join(tmp, 'verilator'))), D.__dict__)
            sys.argv = ['prova_da_capo.py', o.nome]
            try:
                D.main()
            except SystemExit as e:
                if e.code:
                    corsia_lr10.salva(os.path.join(o.o, nome + '-errore.pkl'), ora['disegno'])
                    raise SystemExit(f'{nome}: prova in Verilator fallita') from e
            with open(os.path.join(reg, 'risultati', f'da-capo-{o.nome}.txt')) as h:
                out['verilator'] = h.read().split('\n')[:3]
    pub = os.path.join(C.REGISTRI, 'risultati', f'vincolo-{o.nome}-gruppo-n4.json')
    if os.path.exists(pub):
        with open(pub) as h:
            p = json.load(h)['fpga'][0]
        out['pubblicato'] = {x: p[x] for x in ('vcpl_lista', 'vcpl_b1', 'vcpl_b2', 'limite', 'registri_max_banco')}
        out['uguale_al_pubblicato'] = C.senza_tempi(p) == C.senza_tempi(r)
    else:                                            # Rocket piccolo Lf 4: c'è solo la prova da capo, ricontata in questa cartella
        with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'risultati', f'{o.nome}-dacapo.json')) as h:
            out['pubblicato'] = dict(zip(('vcpl_lista', 'vcpl_b1', 'vcpl_b2'), (n['vcpl'] for n in json.load(h)['calendari'])))
        out['uguale_al_pubblicato'] = False
    print(nome, 'prima', *(out['pubblicato'][x] for x in ('vcpl_lista', 'vcpl_b1', 'vcpl_b2')), 'dopo', *(n['vcpl'] for n in trovati), 'spezzati',
          *(f"{n['legami_spezzati']} di {n['legami']}" for n in trovati), 'uguale' if out['uguale_al_pubblicato'] else 'diverso', *out.get('verilator', ()), sep='\t')
    with open(os.path.join(o.o, f'{nome}.json'), 'w') as h:
        json.dump(out, h, indent=1)


if __name__ == '__main__':
    main()

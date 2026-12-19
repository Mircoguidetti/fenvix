"""Tabelle del calendario vero della corsia dai .json di risultati/ (risultati/tabella.txt). Uso: python3 tabella.py

Per ogni corsa e FPGA: VCPL di oggi (compilatore), trovato del modello del giro 4 (VCPL oggi / limite del modello), e
per ogni variante: VCPL del calendario vero a lista, VCPL con il piano B (`migliora`), limite di quel grafo con quelle
regole (sotto il quale nessun calendario scende), e i guadagni. Guadagno = VCPL di oggi / VCPL con la corsia; per
`fuso` anche contro oggi rifatto con l'invio fuso (stesso hardware senza corsia), tra parentesi quadre.
Se il piano B migliora anche il calendario di oggi, il guadagno del piano B si conta contro oggi migliorato."""
import glob
import json
import os

QUI = os.path.dirname(os.path.abspath(__file__))
NOMI = {'m1': 'PicoRV32', 'm16': '16 PicoRV32', 'sr1': 'Rocket piccolo 1 core', 'br1': 'Rocket grande 1 core',
        'br6': 'Rocket grande 6 core', 'r64': 'Rocket 64 core'}
ORD = ['br6', 'sr1', 'br1', 'm16', 'm1', 'r64']
VAR = ('gruppo:isa', 'gruppo:fuso', 'separati:isa', 'separati:fuso')


def righe():
    out = []
    for p in glob.glob(os.path.join(QUI, 'risultati', '*.json')):
        d = json.load(open(p))
        nome = os.path.basename(p)[:-5]
        out.append((ORD.index(nome.split('_')[0]), nome, d))
    out.sort(key=lambda r: (r[0], r[1]))
    return out


def main():
    print('Calendario vero della corsia (MISURATO: calendario a lista costruito e ricontrollato; frequenze NON incluse).')
    print('Colonne per variante: VCPL a lista / VCPL piano B 1 / limite del grafo; guadagno a lista, piano B 1, limite; poi piano B 2 (nodi veloci scelti con il calendario vero)')
    print('(guadagno = VCPL di oggi / VCPL; piano B contro oggi rifatto con il piano B; fuso: [contro oggi fuso, stesso')
    print('trattamento]).')
    for _o, nome, d in righe():
        for i, f in enumerate(d['fpga']):
            assert f['controllo_senza_corsia'] == 'ok'
            for x in ('oggi_migliorato', 'fuso_senza_corsia_migliorato'):
                assert not f.get(x, {}).get('verifica'), (nome, x)
            assert not f.get('verifica_fuso_senza_corsia'), nome
            om = f.get('oggi_migliorato', {}).get('vcpl', f['vcpl_oggi'])
            fu = f.get('fuso_senza_corsia_migliorato', {}).get('vcpl', f.get('vcpl_fuso_senza_corsia'))
            print(f'\n{nome} ({NOMI[nome.split("_")[0]]}, k {d["k"]}, Lf {d["Lf"]}, salto {d["salto"]}, nf {d["nf"]}), '
                  f'FPGA {i}: VCPL oggi {f["vcpl_oggi"]} (piano B {om}); oggi fuso {f.get("vcpl_fuso_senza_corsia")} '
                  f'(piano B {fu}); modello giro 4: limite {f["modello_riga"]["limite"]}, trovato {f["modello_trovato"]:.2f}×, '
                  f'{f["nodi_veloci_modello"]} nodi veloci su {f["nodi_oggi"]}')
            for v in VAR:
                m = f['varianti'].get(v)
                if m is None:
                    continue
                assert not m['verifica'], (nome, v, m['verifica'])
                mb = m.get('migliorato')
                if mb:
                    assert not mb['verifica'], (nome, v, mb['verifica'])
                vb = mb['vcpl'] if mb else None
                g = f['vcpl_oggi'] / m['vcpl_corsia']
                gb = om / vb if vb else None
                gl = f['vcpl_oggi'] / m['limite']
                s = (f'  {v:14} VCPL {m["vcpl_corsia"]:>5} / {vb if vb else "-":>5} / {m["limite"]:>5};  guadagno '
                     + (f'{g:.2f}× / {gb:.2f}× / {gl:.2f}×' if vb else f'{g:.2f}× / - / {gl:.2f}×'))
                if v.endswith('fuso'):
                    s += (f'  [{f["vcpl_fuso_senza_corsia"] / m["vcpl_corsia"]:.2f}× / '
                          f'{(fu / vb) if vb else float("nan"):.2f}×]')
                af = m.get('affinato')
                if af:
                    assert not af['verifica'], (nome, v, af['verifica'])
                    s += (f'\n  {"":14} piano B 2: VCPL {af["vcpl"]:>5} (limite {af["limite"]}), guadagno {om / af["vcpl"]:.2f}×'
                          f', {af["istruzioni_corsia"]} istruzioni nella corsia, {len(af["passi"]) - 2} passi')
                    if v.endswith('fuso'):
                        s += f'  [{fu / af["vcpl"]:.2f}×]'
                print(s)
            for v, m in f['varianti'].items():
                if v.startswith('separati_da_gruppo'):
                    assert not m['verifica'], (nome, v, m['verifica'])
                    print(f'  {v}: VCPL {m["vcpl_corsia"]} / {m["vcpl_migliorato"]} / {m["limite"]}; guadagno piano B 3 '
                          f'{m["guadagno_migliorato"]:.2f}× (separati assegnati dal calendario gruppo migliore)')


def migliori():
    """Rilievi del revisore esterno (giro 1, MEDIO) e del giro 2 (ALTO): il migliore di oggi (compilatore con e senza
    spostamento di alberi, su tutti i k di risultati/oggi/, con e senza il piano B 1; per le varianti `fuso` oggi
    rifatto con l'invio fuso) contro il migliore con la corsia (tutte le corse di quel chip, per variante; piano B 2
    se c'è, altrimenti piano B 1, altrimenti a lista)."""
    print('\n\nMigliore di oggi (tutti i k provati, con e senza spostamento di alberi, con e senza piano B 1; '
          'per fuso: oggi con invio fuso) contro migliore con la corsia')
    oggi = {}
    for p in glob.glob(os.path.join(QUI, 'risultati', 'oggi', '*.json')):
        d = json.load(open(p))
        ok = [r for r in d['righe'] if 'vcpl' in r]
        isa = min(((min(r['vcpl'], r['vcpl_migliorato']), r) for r in ok), key=lambda x: x[0])
        fuso = min(((r['vcpl_fuso_migliorato'], r) for r in ok), key=lambda x: x[0])
        oggi[os.path.basename(p)[:-5]] = {'isa': isa, 'fuso': fuso}
    corsia = {}
    for _o, nome, d in righe():
        chip = nome.split('_')[0]
        if d['F'] != 1:
            continue
        f = d['fpga'][0]
        for v, m in f['varianti'].items():
            if v.startswith('separati_da_gruppo'):
                x = {'vcpl': m['vcpl_migliorato']}
            else:
                x = m.get('affinato') or m.get('migliorato') or {'vcpl': m['vcpl_corsia']}
            if (chip, v) not in corsia or x['vcpl'] < corsia[(chip, v)][0]:
                corsia[(chip, v)] = (x['vcpl'], nome)
    for chip in ORD:
        if chip not in oggi:
            continue
        for invio in ('isa', 'fuso'):
            o, r = oggi[chip][invio]
            print(f'{NOMI[chip]:22} {invio:4} oggi {o} (k {r["k"]}, spostamento {"sì" if r["sposta"] else "no"})', end='')
            for v in VAR + ('separati_da_gruppo:isa', 'separati_da_gruppo:fuso'):
                if v.endswith(':' + invio) and (chip, v) in corsia:
                    c, nome = corsia[(chip, v)]
                    print(f';  {v} {c} ({o / c:.2f}×, {nome})', end='')
            print()


def markdown():
    """Tabella per RISULTATO.md (python3 tabella.py --md): una riga per corsa e variante, guadagni contro oggi allo
    stesso k (piano B contro oggi rifatto con lo stesso piano B; `fuso` contro oggi rifatto con l'invio fuso)."""
    print('| Chip, k, Lf/salto, nf | Variante | VCPL oggi | Modello giro 4 | A lista | Piano B 1 | Piano B 2 | '
          'Limite (B 2) |')
    print('| --- | --- | --- | --- | --- | --- | --- | --- |')
    for _o, nome, d in righe():
        for i, f in enumerate(d['fpga']):
            om = f.get('oggi_migliorato', {}).get('vcpl', f['vcpl_oggi'])
            ch = f'{NOMI[nome.split("_")[0]]}' + (f' FPGA {i}' if d['F'] > 1 else '') + (
                ' (corsa con meno giri, per il piano B 3)' if nome.endswith('_dagruppo') else
                ' (corsa lunga: piano B 1 con 30 giri)' if nome.endswith('_lungo') else '')
            for v, m in f['varianti'].items():
                if v.startswith('separati_da_gruppo'):
                    b0 = f['vcpl_fuso_senza_corsia'] if v.endswith('fuso') else f['vcpl_oggi']
                    bm = (f['fuso_senza_corsia_migliorato']['vcpl'] if v.endswith('fuso') else om)
                    print(f'| {ch}, k {d["k"]}, {d["Lf"]}/{d["salto"]}, {d["nf"]} | {v} (piano B 3: B 1 sul calendario '
                          f'dei separati assegnati dal gruppo) | {b0}' + (f' (B {bm})' if bm != b0 else '') +
                          f' | {f["modello_trovato"]:.2f}× | {m["vcpl_corsia"]} ({b0 / m["vcpl_corsia"]:.2f}×) | '
                          f'{m["vcpl_migliorato"]} (**{bm / m["vcpl_migliorato"]:.2f}×**) | - | {m["limite"]} '
                          f'({bm / m["limite"]:.2f}×) |')
            for v in VAR:
                m = f['varianti'].get(v)
                if m is None:
                    continue
                mb, af = m.get('migliorato'), m.get('affinato')
                b0, bm = f['vcpl_oggi'], om
                if v.endswith('fuso'):           # stesso hardware (invio fuso) senza corsia
                    b0 = f['vcpl_fuso_senza_corsia']
                    bm = f.get('fuso_senza_corsia_migliorato', {}).get('vcpl', b0)
                cel = [f'{m["vcpl_corsia"]} ({b0 / m["vcpl_corsia"]:.2f}×)',
                       f'{mb["vcpl"]} ({bm / mb["vcpl"]:.2f}×)' if mb else '-',
                       f'{af["vcpl"]} (**{bm / af["vcpl"]:.2f}×**)' if af else '-',
                       f'{af["limite"]} ({bm / af["limite"]:.2f}×)' if af else '-']
                print(f'| {ch}, k {d["k"]}, {d["Lf"]}/{d["salto"]}, {d["nf"]} | {v} | {b0}' +
                      (f' (B {bm})' if bm != b0 else '') + ' | '
                      f'{f["modello_trovato"]:.2f}× | ' + ' | '.join(cel) + ' |')


if __name__ == '__main__':
    import sys
    if '--md' in sys.argv:
        markdown()
    else:
        main()
        migliori()

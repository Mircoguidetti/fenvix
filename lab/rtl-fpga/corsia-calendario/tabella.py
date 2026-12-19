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
                          f', {af["istruzioni_corsia"]} istruzioni nella corsia, {len(af["passi"]) - 1} passi')
                    if v.endswith('fuso'):
                        s += f'  [{fu / af["vcpl"]:.2f}×]'
                print(s)


def migliori():
    """Rilievo MEDIO del revisore esterno (giro 1): il migliore di oggi (compilatore con e senza spostamento di
    alberi, su tutti i k di risultati/oggi/) contro il migliore con la corsia (tutte le corse di quel chip, per
    variante; piano B 2 se c'è, altrimenti piano B 1, altrimenti a lista)."""
    print('\n\nMigliore di oggi (tutti i k provati, con e senza spostamento di alberi) contro migliore con la corsia')
    oggi = {}
    for p in glob.glob(os.path.join(QUI, 'risultati', 'oggi', '*.json')):
        d = json.load(open(p))
        ok = [r for r in d['righe'] if 'vcpl' in r]
        oggi[os.path.basename(p)[:-5]] = (min(r['vcpl'] for r in ok),
                                          min(ok, key=lambda r: r['vcpl']))
    corsia = {}
    for _o, nome, d in righe():
        chip = nome.split('_')[0]
        if d['F'] != 1:
            continue
        f = d['fpga'][0]
        for v, m in f['varianti'].items():
            x = m.get('affinato') or m.get('migliorato') or {'vcpl': m['vcpl_corsia']}
            if (chip, v) not in corsia or x['vcpl'] < corsia[(chip, v)][0]:
                corsia[(chip, v)] = (x['vcpl'], nome)
    for chip in ORD:
        if chip not in oggi:
            continue
        o, r = oggi[chip]
        print(f'{NOMI[chip]:22} oggi {o} (k {r["k"]}, spostamento {"sì" if r["sposta"] else "no"})', end='')
        for v in VAR:
            if (chip, v) in corsia:
                c, nome = corsia[(chip, v)]
                print(f';  {v} {c} ({o / c:.2f}×, {nome})', end='')
        print()


if __name__ == '__main__':
    main()
    migliori()

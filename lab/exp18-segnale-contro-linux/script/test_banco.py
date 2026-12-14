"""Test delle parti pure della prova 18. Uso: /opt/ohrt/env/bin/python -m pytest -q test_banco.py"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import analisi  # noqa: E402
import rigioca  # noqa: E402


def passo(rag=0, testo=0, arg=0, tool=None):
    return {'car_ragionamento': rag, 'car_testo': testo, 'car_argomenti': arg, 'tool': tool or []}


def test_tempi_attesa_formula():
    a, p = rigioca.tempi_attesa(passo(rag=3952, testo=0, arg=0), 1)
    assert abs(a - (1.29 + 3952 / 4 / 98.8)) < 1e-9 and p == 0
    a3, p3 = rigioca.tempi_attesa(passo(rag=400, arg=400), 3)
    assert abs(a3 - 3 * (1.29 + 800 / 4 / 98.8)) < 1e-9
    assert abs(p3 - 3 * 400 / 4 / 98.8) < 1e-9


def test_preavviso_non_supera_attesa():
    a, p = rigioca.tempi_attesa(passo(arg=10**6), 1)
    assert p <= a


def test_conversione_bash_e_editor():
    from openhands.events.action import AgentFinishAction, CmdRunAction, FileEditAction, FileReadAction
    az = rigioca.azioni_del_passo(passo(tool=[{'nome': 'execute_bash', 'argomenti': {'command': 'ls'}}]), 0)
    assert isinstance(az[0], CmdRunAction) and az[0].command == 'ls'
    az = rigioca.azioni_del_passo(passo(tool=[{'nome': 'str_replace_editor', 'argomenti': {
        'command': 'str_replace', 'path': '/w/a.py', 'old_str': 'x', 'new_str': 'y'}}]), 1)
    assert isinstance(az[0], FileEditAction) and az[0].old_str == 'x' and az[0].new_str == 'y'
    az = rigioca.azioni_del_passo(passo(tool=[{'nome': 'str_replace_editor', 'argomenti': {
        'command': 'view', 'path': '/w/a.py'}}]), 2)
    assert isinstance(az[0], (FileReadAction, FileEditAction))
    az = rigioca.azioni_del_passo(passo(tool=[{'nome': 'finish', 'argomenti': {'message': 'ok'}}]), 3)
    assert isinstance(az[0], AgentFinishAction)


def test_percentile_interpolato():
    assert analisi.percentile([0, 10], 0.5) == 5
    assert analisi.percentile(list(range(101)), 0.99) == 99


def test_interpola_curva():
    curva = [(0.2, 0.01, 0.1), (0.6, 0.09, 0.5)]
    r, q = analisi.interpola(curva, 0.4)
    assert abs(r - 0.05) < 1e-12 and abs(q - 0.3) < 1e-12
    assert analisi.interpola(curva, 0.7) is None


def test_riferimento_esclude_exit_diversi():
    def prova(ex):
        return {'azioni': {('i', 0, 0): {'durata': 1.0, 'exit': ex, 'errore': False, 'fault': 0},
                           ('i', 1, 0): {'durata': 2.0, 'exit': 0, 'errore': False, 'fault': 5}}}
    rif, esc = analisi.riferimento([prova(0), prova(1), prova(0)])
    assert esc == 1 and ('i', 1, 0) in rif and ('i', 0, 0) not in rif


def test_misura_rallentamento_e_ripristini():
    rif = {('i', 0, 0): {'durata': 1.0, 'fault': 0, 'exit': 0}, ('i', 1, 0): {'durata': 1.0, 'fault': 10, 'exit': 0}}
    p = {'ram_gibs': 50.0, 'anon_gibs': 1.0, 'oom': 0, 'rigioco_ko': 0, 'regolatore_ko': 0, 'reg': {},
         'azioni': {('i', 0, 0): {'durata': 1.1, 'exit': 0, 'errore': False, 'fault': 2000},
                    ('i', 1, 0): {'durata': 1.1, 'exit': 0, 'errore': False, 'fault': 10}}}
    m = analisi.misura(p, rif, 100.0)
    assert abs(m['ram_liberata'] - 0.5) < 1e-12 and abs(m['rall'] - 0.1) < 1e-9
    assert m['ripr_0'] == 1 and m['ripr_1000'] == 1 and m['fault_extra'] == 2000


def test_stato_C_tool_annulla_svuotamento():
    import regolatori
    s = regolatori.Sandbox('x', '/nessuno', '/nessuno')
    st = regolatori.StatoC(pre=False)
    [(az, g)] = st.evento(s, 'attesa')
    assert az == 'svuota' and st.puo_svuotare(s, g)
    assert st.evento(s, 'preavviso') == []          # in C il preavviso non conta
    assert st.puo_svuotare(s, g)
    st.evento(s, 'tool')
    assert not st.puo_svuotare(s, g)                 # il tool ferma lo svuotamento in attesa o in corso


def test_stato_Cpre_preavviso_annulla_e_rilegge():
    import regolatori
    s = regolatori.Sandbox('x', '/nessuno', '/nessuno')
    st = regolatori.StatoC(pre=True)
    [(_, g)] = st.evento(s, 'attesa')
    [(az, ga)] = st.evento(s, 'preavviso')
    assert az == 'rileggi' and not st.puo_svuotare(s, g)
    st.evento(s, 'tool')
    assert s.gen_att == ga                          # la rilettura continua durante il tool
    st.evento(s, 'attesa')
    assert s.gen_att != ga                          # e si ferma alla nuova attesa


def _prova_finta(cartella, nome, cond, usage, durate, esito='finita', oom=0):
    import json
    d = os.path.join(cartella, nome)
    os.makedirs(d)
    json.dump({'condizione': cond, 'parametro': '0', 'scala': 1.0, 't0_rigioco': 0.0, 't1_rigioco': 10.0,
               'indici': [0], 'esito_sandbox': {'i': esito}, 'oom_kill': {'i': oom}}, open(os.path.join(d, 'meta.json'), 'w'))
    with open(os.path.join(d, 'campioni.csv'), 'w') as f:
        f.write('t,chi,usage,total_rss,total_cache,total_swap,total_pgmajfault,total_workingset_refault_file,'
                'total_workingset_refault_anon\n')
        for t in (0, 10, 11):                        # il campione a t=11 e' fuori dalla finestra
            f.write(f'{t},padre,{usage},{usage},0,0,0,0,0\n')
    json.dump({'instance_id': 'i', 'passi': [{'n': n, 'azioni': [{'durata_s': x, 'exit_code': 0}]}
                                             for n, x in enumerate(durate)]}, open(os.path.join(d, 'passi_i.json'), 'w'))


def test_carica_e_validita(tmp_path, capsys):
    c = str(tmp_path)
    for k in range(3):
        _prova_finta(c, f'n{k}', 'N', 2**30, [1.0, 1.0])
    _prova_finta(c, 'c0', 'C', 2**29, [1.02, 1.02])
    _prova_finta(c, 'a0', 'A', 2**28, [1.0, 1.0], oom=1)
    p = analisi.carica(os.path.join(c, 'c0'))
    assert abs(p['ram_gibs'] - 5.0) < 1e-9 and p['rigioco_ko'] == 0
    assert analisi.carica(os.path.join(c, 'a0'))['oom'] == 1
    sys.argv = ['analisi.py', c]
    analisi.main()
    out = capsys.readouterr().out
    assert 'C: parametro 0, RAM liberata 50.0%' in out
    assert 'A: nessun punto sotto soglia' in out and 'valido NO' in out


def test_bootstrap_usa_tutte_le_ripetizioni():
    rif = {('a', n, 0): {'durata': 1.0, 'fault': 0, 'exit': 0} for n in range(100)}
    p1 = {'azioni': {k: {'durata': 1.0} for k in rif}}
    p2 = {'azioni': {k: {'durata': 3.0} for k in rif}}
    lo, hi = analisi.bootstrap_p99([p1, p2], rif, n=50)
    assert lo == hi == 2.0                           # con la sola prima ripetizione sarebbe 0

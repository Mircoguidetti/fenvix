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
    p = {'ram_gibs': 50.0, 'anon_gibs': 1.0, 'oom': 0, 'rigioco_ko': 0, 'reg': {},
         'azioni': {('i', 0, 0): {'durata': 1.1, 'exit': 0, 'errore': False, 'fault': 2000},
                    ('i', 1, 0): {'durata': 1.1, 'exit': 0, 'errore': False, 'fault': 10}}}
    m = analisi.misura(p, rif, 100.0)
    assert abs(m['ram_liberata'] - 0.5) < 1e-12 and abs(m['rall'] - 0.1) < 1e-9
    assert m['ripr_0'] == 1 and m['ripr_1000'] == 1 and m['fault_extra'] == 2000

"""K0: costruisce, prova e misura cocotb davanti a PicoRV32, chip in Verilator e chip dietro il guscio a mano di g0-u0.

Uso (Python dell'ambiente con cocotb 2.0.1; lo prepara rifai.sh):
  python k0.py costruisci LAVORO FISSATO    FISSATO = copia del ramo al commit 7e39d9e0
  python k0.py prove LAVORO                 P1-P10 di docs/rtl-fpga/cocotb-k0/PIANO.md; esce con 1 se una non torna
  python k0.py misura LAVORO                corse cronometrate, una alla volta: LAVORO/misure.csv; esce con 3 se sparse
LAVORO è già preparato da g0-u0/guscio/prepara_pico.py. cocotb, Verilator e il guscio si usano così come sono.
"""
import concurrent.futures
import csv
import json
import os
import pickle
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

from cocotb_tools.runner import get_runner

import banco

TUTTO = '05a0b1b32028b015'       # g0-u0/risultati/traccia.txt: chip in Verilator, banco SystemVerilog
TUTTO_ISTR = 'b642092267ecad95'  # idem, guscio con mem_instr sbagliato
SOTTILE = 'cc24953d101cd4ef'     # g0-u0/risultati/prove_rotte.txt: guscio con mem_valid sbagliato
# idem, guscio con le uscite in ritardo: si ferma al limite dopo aver fatto questi accessi, non per un chip morto
ROTTO = 'nessun trap in 1000000 cicli; accessi 326412, scritture 683, impronta 7b7be821e2cf026e'
CAMBI = 307385                   # cicli in cui mem_valid cambia (revisioni del piano, giro 1)
GUSCI = {'gus': None, 'rotto': 'GUSCIO_ROTTO', 'sottile': 'GUSCIO_SOTTILE', 'istr': 'GUSCIO_ISTR'}
AVVISI = ['-Wno-fatal', '-Wno-lint', '-Wno-style']  # come costruisci.sh
# variante -> (eseguibile, test cocotb o None per il banco SystemVerilog, ripetizioni)
MISURE = {'rtl-senza': ('rtl', None, 5), 'rtl-base': ('rtl', None, 5), 'rtl-banco': ('rtl', 'banco', 5),
          'rtl-discesa': ('rtl', 'banco_discesa', 5), 'rtl-solo_clock': ('rtl', 'solo_clock', 5),
          'rtl-vuoto': ('rtl', 'vuoto', 5), 'puro': (None, None, 5), 'rtl-banco_ts0': ('rtl', 'banco', 3),
          'gus-base': ('gus', None, 3), 'gus-banco': ('gus', 'banco', 3), 'gus-solo_clock': ('gus', 'solo_clock', 3)}


def costruisci(lav, fissato):
    g0 = os.path.join(fissato, 'lab/rtl-fpga/g0-u0')
    pico = os.path.join(os.environ['FNX_STRUMENTI'], 'src-picorv32/picorv32.v')
    guscio = os.path.join(g0, 'guscio/guscio_pico.sv')
    # libmotore.so e il banco SystemVerilog senza le opzioni di cocotb: lo script di G0 così com'è
    subprocess.run(['bash', os.path.join(g0, 'costruisci.sh'), lav, 'rtl-base'], check=True)
    c_guscio = [os.path.join(g0, 'guscio/guscio_pico.cpp'), '-CFLAGS', f'-I{lav}', '-LDFLAGS', f'-L{lav}',
                '-LDFLAGS', '-lmotore', '-LDFLAGS', f'-Wl,-rpath,{lav}']
    # stesso banco, con le opzioni che aggiunge cocotb (runner.py, classe Verilator)
    for nome, chip, c in (('rtl', pico, []), ('gus', guscio, c_guscio)):
        cmd = ['verilator', *AVVISI, '--binary', '-j', str(os.cpu_count()), '--vpi', '--public-flat-rw',
               '--top-module', 'tb', '-Mdir', os.path.join(lav, f'obj-vpi-{nome}'),
               os.path.join(g0, 'uvm-pico/tb_base.sv'), chip, *c]
        with open(os.path.join(lav, f'costruisci-vpi-{nome}.log'), 'w') as f:
            subprocess.run(cmd, check=True, stdout=f, stderr=subprocess.STDOUT)
    for nome in ('rtl', *GUSCI):
        rotto = ['-CFLAGS', f'-D{GUSCI[nome]}'] if GUSCI.get(nome) else []
        get_runner('verilator').build(
            sources=[pico if nome == 'rtl' else guscio], hdl_toplevel='picorv32', timescale=('1ns', '1ps'),
            build_args=AVVISI + ([] if nome == 'rtl' else c_guscio + rotto),
            build_dir=os.path.join(lav, f'coco-{nome}'), log_file=os.path.join(lav, f'costruisci-coco-{nome}.log'))
        print(f'coco-{nome}: costruito', flush=True)


def corsa(lav, eseguibile, test, nome=None, fnxm=True, inerziali='1'):
    """Un test cocotb in un processo suo. Torna secondi, errore (None = passato), esito scritto dal test, log.

    Il giudizio viene da results.xml letto qui: get_results conta anche i test esclusi dal filtro.
    """
    d = os.path.join(lav, 'corse', nome or f'{eseguibile}-{test}')
    os.makedirs(d, exist_ok=True)
    f_esito, f_xml, f_log = (os.path.join(d, x) for x in ('esito.json', 'results.xml', 'corsa.log'))
    for f in (f_esito, f_xml, f_log):
        if os.path.exists(f):
            os.remove(f)
    ambiente = {'K0_ESITO': f_esito, 'K0_FIRMWARE': os.path.join(lav, 'firmware.hex'),
                'K0_REGISTRATE': os.path.join(lav, 'registrate.pkl'), 'COCOTB_TRUST_INERTIAL_WRITES': inerziali,
                'K0_CLOCK': 'gpi' if inerziali == '1' else 'py'}
    codice = (
        'import sys; from cocotb_tools.runner import get_runner; get_runner("verilator").test('
        'test_module="test_pico", hdl_toplevel="picorv32", hdl_toplevel_lang="verilog", build_dir=sys.argv[1], '
        'test_dir=sys.argv[2], results_xml=sys.argv[3], log_file=sys.argv[4], test_filter=sys.argv[5], '
        'plusargs=sys.argv[6:])')
    cmd = [sys.executable, '-c', codice, os.path.join(lav, f'coco-{eseguibile}'), d, f_xml, f_log, rf'\.{test}$']
    if fnxm:
        cmd.append(f'+FNXM={lav}/pico.fnxm')
    qui = os.path.dirname(os.path.abspath(__file__))
    t0 = time.perf_counter()
    p = subprocess.run(cmd, env={**os.environ, **ambiente, 'PYTHONPATH': qui}, capture_output=True, text=True)
    secondi = time.perf_counter() - t0
    log = open(f_log).read() if os.path.exists(f_log) else ''
    esito = json.load(open(f_esito)) if os.path.exists(f_esito) else {}
    return secondi, giudica(f_xml, test, p.returncode), esito, log + p.stdout + p.stderr


def giudica(f_xml, test, uscita):
    if not os.path.exists(f_xml):
        return f'nessun results.xml, uscita {uscita}'
    try:
        casi = [c for c in ET.parse(f_xml).iter('testcase') if c.find('skipped') is None]
    except ET.ParseError as e:
        return f'results.xml non leggibile: {e}'
    if [c.get('name') for c in casi] != [test]:
        return f'test eseguiti {[c.get("name") for c in casi]}, chiesto {test}'
    for tipo in ('failure', 'error'):
        x = casi[0].find(tipo)
        if x is not None:
            return ' '.join([x.get('error_type') or '', x.get('error_msg') or x.get('message') or '', x.text or '']).strip()
    return f'uscita {uscita}' if uscita else None


def prove(lav):
    giusto = banco.ATTESO
    corse = {(e, t): {} for e in ('rtl', 'gus') for t in ('banco', 'banco_discesa', 'traccia', 'sonda', 'sonda_tardi')}
    corse.update({('rotto', 'banco'): {}, ('sottile', 'banco'): {}, ('istr', 'traccia'): {}, ('rtl', 'conta_clock'): {},
                  ('rtl', 'non_esiste'): {}, ('rtl', 'registra'): {},
                  ('gus', 'banco', 'ts0'): {'nome': 'gus-banco_ts0', 'inerziali': '0'},
                  ('gus', 'vuoto'): {'nome': 'gus-senza_fnxm', 'fnxm': False},
                  ('rtl', 'vuoto'): {'nome': 'rtl-senza_fnxm', 'fnxm': False}})
    # le corse sono indipendenti e qui non si cronometra: una per core
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as ex:
        fatte = {c: ex.submit(corsa, lav, *c[:2], **opz) for c, opz in corse.items()}
        ris = {c: f.result() for c, f in fatte.items()}
    righe, tutte = [], True

    def prova(nome, ok, testo):
        nonlocal tutte
        tutte &= bool(ok)
        righe.append(f'{nome}: {"OK" if ok else "NON TORNA"}; {testo}')

    def passa(*c, **attesi):
        _, errore, esito, _ = ris[c]
        attesi = {**giusto, **attesi}
        ok = errore is None and all(esito.get(n) == v for n, v in attesi.items())
        return ok, f'{" ".join(c)}: {errore or "passato"}; ' + ', '.join(f'{n} {esito.get(n)!r}' for n in attesi)

    for p, e in (('P1', 'rtl'), ('P2', 'gus')):
        for t in ('banco', 'banco_discesa'):
            prova(p, *passa(e, t))
    prova('P2', *passa('gus', 'banco', 'ts0', clock='py'))
    errore = ris['rotto', 'banco'][1]
    prova('P3', errore and ROTTO in errore, f'rotto banco: {errore}')
    errore, esito = ris['sottile', 'banco'][1:3]
    solo = {**giusto, 'impronta': SOTTILE}
    prova('P4', errore and 'K0 ERRORE: impronta' in errore and all(esito.get(n) == v for n, v in solo.items()),
          f'sottile banco: {errore.splitlines()[0] if errore else "passato"}')
    prova('P5', *passa('rtl', 'traccia', tutto=TUTTO))
    prova('P5', *passa('gus', 'traccia', tutto=TUTTO))
    prova('P6', *passa('istr', 'traccia', tutto=TUTTO_ISTR))
    for e in ('rtl', 'gus'):
        prova('P7', *passa(e, 'sonda', vecchi=CAMBI, nuovi=0))
        prova('P7', *passa(e, 'sonda_tardi', vecchi=0, nuovi=CAMBI))
    errore = ris['rtl', 'non_esiste'][1]
    prova('P8', errore and 'test eseguiti []' in errore, f'rtl non_esiste: {errore}')
    _, errore, _, log = ris['gus', 'vuoto']
    prova('P9', errore and 'guscio: manca +FNXM=programma.fnxm' in log, f'gus senza +FNXM: {errore}')
    errore = ris['rtl', 'vuoto'][1]
    prova('P9', errore is None, f'rtl senza +FNXM: {errore or "passato"}')
    # lo stesso per i due eseguibili con il banco SystemVerilog, che servono solo alla misura
    errore = corsa_base(lav, 'gus-base', 'gus', fnxm=False)[1]
    prova('P9', errore and 'guscio: manca +FNXM=programma.fnxm' in errore, 'gus-base senza +FNXM: si ferma')
    errore = corsa_base(lav, 'rtl-base', 'rtl', fnxm=False)[1]
    prova('P9', errore is None, f'rtl-base senza +FNXM: {errore or "passato"}')
    _, errore, esito, _ = ris['rtl', 'conta_clock']
    prova('P10', errore is None and esito.get('fronti') == giusto['cicli'], f'rtl conta_clock: {errore or "passato"}; {esito}')
    prova('registra', *passa('rtl', 'registra'))
    righe.append('TUTTE LE PROVE TORNANO' if tutte else 'QUALCOSA NON TORNA')
    testo = '\n'.join(righe) + '\n'
    open(os.path.join(lav, 'prove.txt'), 'w').write(testo)
    print(testo, end='')
    return 0 if tutte else 1


def corsa_base(lav, variante, eseguibile, fnxm=True):
    """Il banco SystemVerilog di G0, che controlla da solo tutti i valori e scrive "G0 base: OK"."""
    d = 'obj-rtl-base' if variante == 'rtl-senza' else f'obj-vpi-{eseguibile}'
    cmd = [os.path.join(lav, d, 'Vtb'), f'+FIRMWARE={lav}/firmware.hex']
    if fnxm:
        cmd.append(f'+FNXM={lav}/pico.fnxm')
    t0 = time.perf_counter()
    p = subprocess.run(cmd, capture_output=True, text=True)
    secondi = time.perf_counter() - t0
    return secondi, None if p.returncode == 0 and 'G0 base: OK' in p.stdout else p.stdout + p.stderr


def corsa_pura(lav):
    """Il nostro Python da solo: banco.py con le uscite registrate, senza cocotb e senza simulatore."""
    with open(os.path.join(lav, 'registrate.pkl'), 'rb') as f:
        uscite = pickle.load(f)
    memoria = banco.leggi_firmware(os.path.join(lav, 'firmware.hex'))
    t0 = time.perf_counter()
    b = banco.ridai(uscite, memoria)
    secondi = time.perf_counter() - t0
    return secondi, '; '.join(b.errori()) or None


def aspetta_macchina_libera():
    for _ in range(60):
        if os.getloadavg()[0] < 0.5:
            return
        time.sleep(5)
    sys.exit(f'macchina occupata da 5 minuti (carico {os.getloadavg()[0]:.2f}): misura non partita')


def misura(lav):
    aspetta_macchina_libera()
    tempi = {v: [] for v in MISURE}
    with open(os.path.join(lav, 'misure.csv'), 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['variante', 'ripetizione', 'secondi', 'interno', 'clock', 'carico'])
        for r in range(1, max(n for _, _, n in MISURE.values()) + 1):
            turno = [v for v, (_, _, n) in MISURE.items() if r <= n]
            for v in turno if r % 2 else reversed(turno):
                eseguibile, test, _ = MISURE[v]
                carico, interno, clock = os.getloadavg()[0], '', ''
                if v == 'puro':
                    secondi, errore = corsa_pura(lav)
                elif test is None:
                    secondi, errore = corsa_base(lav, v, eseguibile)
                else:
                    secondi, errore, esito, _ = corsa(lav, eseguibile, test, nome=f'misura-{v}',
                                                      inerziali='0' if v.endswith('ts0') else '1')
                    interno, clock = f'{esito.get("interno", 0):.4f}', esito.get('clock', '')
                if errore:
                    sys.exit(f'{v}, ripetizione {r}: la corsa non è passata, misura ferma: {errore}')
                tempi[v].append(secondi)
                w.writerow([v, r, f'{secondi:.4f}', interno, clock, f'{carico:.2f}'])
                f.flush()
                print(f'{v} {r}: {secondi:.3f} s', flush=True)
    sparse = [v for v, t in tempi.items() if min(t) > 1 and max(t) > 1.15 * min(t)]
    if sparse:
        print('corse sparse più del 15%:', ', '.join(f'{v} {min(tempi[v]):.2f}-{max(tempi[v]):.2f} s' for v in sparse))
    return 3 if sparse else 0


if __name__ == '__main__':
    comando, lavoro = sys.argv[1], os.path.abspath(sys.argv[2])
    if comando == 'costruisci':
        costruisci(lavoro, os.path.abspath(sys.argv[3]))
    elif comando in ('prove', 'misura'):
        sys.exit({'prove': prove, 'misura': misura}[comando](lavoro))
    else:
        sys.exit(__doc__)

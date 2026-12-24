"""The bridge alone: `core-v4-shell/prove_ponte.py`, in a copy that looks at the bridge of this folder, and the random bench of register 0x30.
The copy goes in a folder outside the repository. Its two fake machines get the new parameters and ports, and leave the exchange alone."""
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..'))
LAB = os.path.normpath(os.path.join(ROOT, '..'))
sys.path[:0] = [ROOT, HERE]
import make_rtl  # noqa: E402

RTL = os.environ.get('XCL_RTL', os.path.join(ROOT, 'rtl'))
BUILD = os.environ.get('XCL_BUILD', '/tmp/cl-v4-exchange')
PORTS = '''  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]  tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic        rx_v,
  input  logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]  rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic        cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic        cred_v, input logic [15:0] cred_lotto,
'''
QUIET = '  assign {tx_v, tx_a, tx_lotto, tx_corsa, tx_k, tx_riga, tx_ultima, tx_d, cr_v, cr_a, cr_lotto} = \'0;\n'
PARAMETERS = ''.join(f', parameter int {x} = 0' for x in ('DP', 'DT', *make_rtl.LIMITS))
FAKE = [("parameter int RIT = 7\n", "parameter int RIT = 7" + PARAMETERS + '\n'), ('  output logic        o_corre,\n', PORTS + '  output logic        o_corre,\n'),
        # its reset, for reset_bench.cpp; banco_ponte.cpp looks at bit 1 only
        ("= {h_req, h_we, 1'b0, h_addr};", '= {h_req, h_we, rst, h_addr};'),
        ('  assign t_wdn = \'0;\n', '  assign t_wdn = \'0;\n' + QUIET)]
SCRIPT = [("FASE3 = os.path.join(QUI, '..', 'fase3')", f'FASE3 = {os.path.join(LAB, "fase3")!r}'),
          # the machine of phase 3 gets the same parameters and ports
          ("    fuori = os.path.join(cartella, 'fnx_macchina.sv')\n", '''    fuori = os.path.join(cartella, 'fnx_macchina.sv')
    head = t[:i]
    assert len(re.findall(r'parameter int NPREP = 4', head)) == 1 and head.count('  output logic        o_corre,') == 1
    head = head.replace('parameter int NPREP = 4', 'parameter int NPREP = 4' + PARAMETERS).replace('  output logic        o_corre,', PORTS + '  output logic        o_corre,')
'''), ('f.write(t[:i] + f"""\n', 'f.write(head + QUIET + f"""\n'), ('import argparse\n', f'import argparse\nPORTS, QUIET, PARAMETERS = {(PORTS, QUIET, PARAMETERS)!r}\n')]


def copy(to):
    """prove_ponte.py and what it needs, in `to`"""
    old = os.path.join(LAB, 'core-v4-shell')
    read = lambda *n: open(os.path.join(old, *n), encoding='utf-8').read()
    shutil.rmtree(to, ignore_errors=True)
    os.makedirs(os.path.join(to, 'rtl'))
    os.makedirs(os.path.join(to, 'banco'))
    shutil.copy(os.path.join(RTL, 'fnx4_cl.sv'), os.path.join(to, 'rtl'))
    shutil.copy(os.path.join(old, 'banco', 'banco_ponte.cpp'), os.path.join(to, 'banco'))
    for name, text in ((('banco', 'macchina_finta.sv'), make_rtl.change(read('banco', 'macchina_finta.sv'), FAKE, 'macchina_finta.sv')),
                       (('prove_ponte.py',), make_rtl.change(read('prove_ponte.py'), SCRIPT, 'prove_ponte.py'))):
        with open(os.path.join(to, *name), 'w', encoding='utf-8') as f:
            f.write(text)


def old_tests(args=()):
    """(passed, last lines)"""
    to = os.path.join(BUILD, 'bridge')
    copy(to)
    r = subprocess.run([sys.executable, os.path.join(to, 'prove_ponte.py'), *args], capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    return r.returncode == 0, (r.stdout + (r.stderr if r.returncode else '')).strip()


PORT = [('A_FRENO = 0xE0000000u', 'A_FRENO = 0x80000008u'), ('{0x80000000u, 0xE0000000u, 5u,', '{0x80000000u, 0x80000008u, 5u,'),
        ('    Vfnx_macchina d;\n', '    Vfnx_macchina d;\n    d.rx_v = d.cred_v = 0; d.tx_pronto = d.cr_pronto = 1;\n')]


def port_exe():
    """the host port of the machine (core-v4-shell/banco/banco_porta.cpp). The register of the ring it used is gone: the stop mask, of 16 bits too, takes its place"""
    to = os.path.join(BUILD, 'port')
    os.makedirs(to, exist_ok=True)
    cpp = os.path.join(to, 'port.cpp')
    with open(cpp, 'w', encoding='utf-8') as f:
        f.write(make_rtl.change(open(os.path.join(LAB, 'core-v4-shell', 'banco', 'banco_porta.cpp'), encoding='utf-8').read(), PORT, 'banco_porta.cpp'))
    sv = [x for x in make_rtl.cl_files(RTL) if not re.search('fnx4_cl.sv|fnx_cl_f2.sv|exchange_|fnxs_', x)]
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '2', '--Mdir', os.path.join(to, 'obj'), '--top-module', 'fnx_macchina', '-Wno-fatal', '--x-assign', 'unique', '--x-initial', 'unique',
                        '-GNX=1', '-GNY=1', '-GL=4', '-GW=64', *sv, cpp], capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('the bench of the host port does not build:\n' + r.stderr[-3000:])
    return os.path.join(to, 'obj', 'Vfnx_macchina')


def reset_exe():
    to = os.path.join(BUILD, 'reset')
    copy(to)
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '2', '--Mdir', os.path.join(to, 'obj'), '--top-module', 'fnx_cl', '-GNX=1', '-GNY=1', '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', '-O3', '-CFLAGS', '-O2', os.path.join(to, 'banco', 'macchina_finta.sv'), os.path.join(to, 'rtl', 'fnx4_cl.sv'), os.path.join(HERE, 'reset_bench.cpp')],
                       capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('the bench of register 0x30 does not build:\n' + r.stderr[-3000:])
    return os.path.join(to, 'obj', 'Vfnx_cl')


def bench(exe, seed, cycles):
    r = subprocess.run([exe, str(seed), str(cycles)], capture_output=True, text=True)
    return r.returncode == 0, r.stdout.strip() or f'rc {r.returncode}'


if __name__ == '__main__':
    if sys.argv[1:2] == ['reset']:
        e = reset_exe()
        ok = [bench(e, s, int(sys.argv[2])) for s in range(int(sys.argv[3]))]
        print('\n'.join(x for _o, x in ok))
        sys.exit(not all(o for o, _x in ok))
    good, text = old_tests(sys.argv[1:])
    print(re.sub(r'(?m)^', '  ', text))
    sys.exit(not good)

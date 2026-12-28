"""Il clock dei core nel circuito che la macchina di AWS costruirebbe. La prova di test_macchina.sh (caso `passa`) lascia il kit vero e la nostra CL come li fa
sulla_macchina.sh con la frequenza chiesta; qui si eseguono gli script veri del kit, build_all.tcl e quelli che chiama, con i comandi di Vivado finti
(cl-v4-clock/aws/fake_build.tcl): dicono loro quali file leggono, circuito e vincoli. Yosys apre quei file, e si guarda:
- la frequenza del generatore, quella del registro 0x34 e quella dei vincoli: tutte e tre quella chiesta;
- ogni filo fra i due clock passa solo dai nostri moduli (cl-v4-clock/bench/crossings.py), e ogni modulo usato è nostro, del kit o un pezzo del chip;
- il controllo dei vincoli gira dopo la sintesi e di nuovo prima del piazzamento, e ferma Vivado se qualcosa non va.
Poi lo stesso con un errore messo apposta in una copia (GUASTI), e kit_clock.py su un kit diverso da quello che conosce (KIT): deve fermarsi.
MISURATO con Yosys e con un Vivado finto: che il vero legga i nomi allo stesso modo si sa solo dalla prima sintesi, dove gira lo stesso controllo.

Uso: FNX_KIT_BASE=<kit> python3 prova_clock.py          (circa 1 minuto)
     python3 prova_clock.py --solo "4 2 32768 41 200"          core in x, core in y, parole, maschera, MHz: solo quello che si vuole costruire, senza errori apposta
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile
from concurrent.futures import ThreadPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
CLOCK = os.path.join(QUI, '..', '..', 'cl-v4-clock')
sys.path[:0] = [QUI, os.path.join(CLOCK, 'bench')]
import crossings  # noqa: E402
import kit_clock  # noqa: E402
import prova_design  # noqa: E402

TCLSH = prova_design.prova_rapporti.TCLSH
CL, BUILD = 'hdk/cl/examples/fnx_cl_f2', 'hdk/common/shell_stable/build'
PROVE = ('2 2 1024 5 187.5', '2 1 2048 3 225')                   # mai la frequenza scritta nei file del repository
ARGOMENTI = 'AggressiveExplore AggressiveExplore AggressiveExplore A1 B0 C0 H0'.split()
# the generator with its real numbers: the reader of Yosys does not write them, so they are turned into eighths
GENERATORE = '''module MMCME4_ADV #(
  parameter BANDWIDTH = "", parameter COMPENSATION = "", parameter real CLKIN1_PERIOD = 0, parameter int DIVCLK_DIVIDE = 1, parameter real CLKFBOUT_MULT_F = 0, parameter real CLKOUT0_DIVIDE_F = 0
) ('''


def corri_kit(kit, celle='-', mult=8.0, div=8.0):
    """(codice, uscita) degli script del kit, con quel circuito"""
    kit = os.path.abspath(kit)
    cl, comune = os.path.join(kit, CL), os.path.join(kit, 'hdk/common')
    env = {**os.environ, 'CL': 'fnx_cl_f2', 'CL_DIR': cl, 'BUILD_TAG': 'prova', 'SHELL_MODE': 'xdma_shell', 'ENCRYPT': '0', 'BUILD_FLOW': 'BuildAll', 'VIVADO_TOOL_VERSION': '2025.2',
           'HDK_COMMON_DIR': comune, 'HDK_SHELL_DIR': f'{comune}/shell_stable', 'HDK_SHELL_DESIGN_DIR': f'{comune}/shell_stable/design', 'HDK_IP_SRC_DIR': f'{comune}/ip', 'HDK_BD_SRC_DIR': f'{comune}/ip',
           'HDK_BD_GEN_DIR': f'{comune}/ip'}
    r = subprocess.run([TCLSH, os.path.join(CLOCK, 'aws', 'fake_build.tcl'), celle, str(mult), str(div), *ARGOMENTI], cwd=os.path.join(cl, 'build', 'scripts'), env=env, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr


def yosys(cartella, file, uscita, comando, *opzioni):
    r = subprocess.run([crossings.YOSYS, '-Q', '-T', '-p', f'read_slang --threads 1 {" ".join(opzioni)} --top fnx_cl_f2 {" ".join(file)}; hierarchy -check -top fnx_cl_f2; proc; {comando}; write_json {uscita}'],
                       cwd=cartella, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError('; '.join(re.findall(r'ERROR: .*', r.stdout + r.stderr)[:3]) or r.stderr[-500:])
    with open(os.path.join(cartella, uscita), encoding='utf-8') as f:
        return crossings.json.load(f)['modules']


def circuito(kit):
    """(la rete, moltiplicatore, divisore) dai file che il kit fa leggere a Vivado, e basta: di fuori ci sono solo le porte della shell e i pezzi del chip"""
    rc, detto = corri_kit(kit)
    letti, top = re.findall(r'^READ (.*)$', detto, re.M), re.findall(r'^TOP (.*)$', detto, re.M)
    if rc or not letti or top != ['fnx_cl_f2']:
        raise RuntimeError(f'il kit non arriva alla sintesi: {detto[-500:]}')
    with tempfile.TemporaryDirectory() as t:
        for f in os.listdir(os.path.dirname(letti[0])):         # with the headers, which are read from the same folder
            shutil.copy(os.path.join(os.path.dirname(letti[0]), f), t)
        for f in ('hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv', 'hdk/common/shell_stable/design/interfaces/cl_ports.vh'):
            shutil.copy(os.path.join(crossings.AWS, f), t)
        nomi = sorted(map(os.path.basename, letti)) + ['sh_ddr.stub.sv']
        with open(os.path.join(CLOCK, 'bench', 'netlist_stubs.sv'), encoding='utf-8') as f:
            pezzi = f.read()
        with open(os.path.join(t, 'pezzi.sv'), 'w', encoding='utf-8') as f:
            f.write(pezzi)
        vero = pezzi[:pezzi.index('module MMCME4_ADV')] + GENERATORE + pezzi[pezzi.index('  input  logic CLKIN1'):].replace(
            'endmodule', "  VISTO #(.MULT8(int'(CLKFBOUT_MULT_F * 8)), .DIV8(int'(CLKOUT0_DIVIDE_F * 8)), .PERIOD8(int'(CLKIN1_PERIOD * 8)), .DIVCLK(DIVCLK_DIVIDE)) visto (.i(CLKIN1));\nendmodule", 1)
        with open(os.path.join(t, 'vero.sv'), 'w', encoding='utf-8') as f:
            f.write(vero + '\n(* keep *) module VISTO #(parameter int MULT8 = 0, parameter int DIV8 = 0, parameter int PERIOD8 = 0, parameter int DIVCLK = 0) (input logic i);\nendmodule\n')
        with ThreadPoolExecutor(2) as ex:
            rete = ex.submit(yosys, t, nomi + ['pezzi.sv'], 'rete.json', 'flatten; opt_clean; check -assert', '--blackboxed-module MMCME4_ADV', '--blackboxed-module BUFG')
            numeri = ex.submit(yosys, t, nomi + ['vero.sv'], 'numeri.json', 'check', '--keep-hierarchy', '--blackboxed-module VISTO', '--blackboxed-module BUFG')
            rete, numeri = rete.result()['fnx_cl_f2'], numeri.result()
    visti = [c['parameters'] for m in numeri.values() for c in m['cells'].values() if c['type'] == 'VISTO']
    if len(visti) != 1:
        raise RuntimeError(f'{len(visti)} generatori di clock nel circuito, non uno')
    v = {k: int(x, 2) if set(x) <= {'0', '1'} else int(x) for k, x in visti[0].items()}
    if (v['PERIOD8'], v['DIVCLK']) != (80, 1):
        raise RuntimeError(f'il generatore non parte da 100 MHz: {v}')
    return rete, v['MULT8'] / 8, v['DIV8'] / 8


def registro_34(rete):
    """i MHz scritti nel registro 0x34: la costante nei 16 bit alti, scelta contro BAADC1DF"""
    out = set()
    for c in rete['cells'].values():
        if c['type'] == '$mux':
            a, b = (''.join(map(str, reversed(c['connections'][x]))) for x in 'AB')
            for x, altro in ((c['connections']['A'], b), (c['connections']['B'], a)):
                if altro == f'{0xBAADC1DF:032b}' and set(x[16:]) <= {'0', '1'}:
                    out.add(int(''.join(reversed(x[16:])), 2) / 10)
    return out


def controlla(kit, mhz, fatto=None):
    """l'elenco di quello che non va. `fatto`: il circuito già letto, se il guasto è altrove"""
    try:
        rete, mult, div = fatto or circuito(kit)
    except RuntimeError as e:
        return [f'circuito non letto: {e}']
    male = [f'il generatore fa {100 * mult / div:g} MHz, chiesti {mhz}'] * (100 * mult / div != float(mhz))
    male += [f'il registro 0x34 dice {sorted(registro_34(rete))} MHz, chiesti {mhz}'] * (registro_34(rete) != {float(mhz)})
    net = crossings.Net(rete)
    trovati = crossings.crossings(net)
    fuori = crossings.judge(net, trovati)[1][:3]
    if fuori:
        return male + fuori
    with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
        crossings.write_cells(net, trovati, f.name)
        rc, detto = corri_kit(kit, f.name, mult, div)
    fasi = re.findall(r'^(?:STAGE (\S+)|FNXK CROSSING (OK \(.*?\)))', detto, re.M)
    fasi = [a or b for a, b in fasi]
    male += re.findall(r'^FNXK CROSSING WRONG.*|^FAKE VIVADO: .*|^CRITICAL WARNING: (?:set_|\[).*', detto, re.M)[:3]
    vuole = ['synth_design', 'OK (after the synthesis)', 'fnx_cl_f2.prova.post_synth.dcp', 'link_design', 'fnx_cl_f2.prova.post_link.dcp', 'OK (before the placement)', 'opt_design', 'fnx_cl_f2.prova.post_opt.dcp',
             'place_design']
    male += [f'le fasi sono {fasi}'] * (fasi != vuole)
    male += [f'gli script del kit si fermano con {rc}: {detto[-300:]}'] * (rc != 0 and not male)
    return male


def copia(kit, dove):
    """solo quello che si cambia: gli script e i vincoli del kit, e la nostra CL. Il resto (le sorgenti della shell) resta un collegamento"""
    shutil.copytree(os.path.join(kit, CL), os.path.join(dove, CL), symlinks=True)
    shutil.copytree(os.path.join(kit, BUILD), os.path.join(dove, BUILD), symlinks=True)
    for x in ('common/ip', 'common/shell_stable/design', 'common/lib'):
        if os.path.exists(os.path.join(kit, 'hdk', x)):
            os.symlink(os.path.abspath(os.path.join(kit, 'hdk', x)), os.path.join(dove, 'hdk', x))
    return dove


def cambia(kit, nome, vecchio, nuovo):
    p = os.path.join(kit, nome)
    with open(p, encoding='utf-8') as f:
        t = f.read()
    assert t.count(vecchio) == 1, (nome, vecchio, t.count(vecchio))
    kit_clock.write(p, t.replace(vecchio, nuovo))


def originale(kit, nome):
    """quel file com'è nel kit appena scaricato"""
    r = subprocess.run(['git', '-C', BASE, 'show', f'HEAD:{nome}'], capture_output=True, text=True, check=True)
    kit_clock.write(os.path.join(kit, nome), r.stdout)


def shell(kit, righe, vuota=False):
    """la shell con quelle righe in più fra i vincoli, o al posto di tutti"""
    p = os.path.join(kit, DCP)
    with zipfile.ZipFile(p) as z:
        testo = '' if vuota else z.read('top_late.xdc').decode()
    with zipfile.ZipFile(p, 'w') as z:
        z.writestr('top_late.xdc', testo + righe)


BASE = os.environ.get('FNX_KIT_BASE', '/tmp/p10/af-p10')
MODELLO = 'hdk/cl/examples/CL_TEMPLATE/build/'
SYNTH, LEVEL, XDC, DDR = f'{CL}/build/scripts/synth_fnx_cl_f2.tcl', f'{CL}/build/scripts/build_level_1_cl.tcl', f'{CL}/build/constraints/cl_timing_user.xdc', f'{BUILD}/constraints/cl_ddr_timing_aws.xdc'
D, R = f'{CL}/design/', '`define FNXK_'
DCP = f'{BUILD}/checkpoints/from_aws/cl_bb_routed.xdma_shell.dcp'
CONTROLLO = 'fnxk_check_or_stop 187.5 {%s}\n'
# nome: (il circuito cambia?, che cosa si fa alla copia, che cosa si deve leggere)
GUASTI = {
    'il circuito a 200 MHz, tutto il resto a 187.5': (True, lambda k: (cambia(k, D + 'fnxk_clock_cfg.vh', R + 'MULT 15.000', R + 'MULT 16.000')), 'the clock of the cores has a period of 5.0 ns: asked for 187.5'),
    'il top non guarda la frequenza': (True, lambda k: cambia(k, D + 'fnx_cl_f2.sv', '.MULT(`FNXK_MULT), .DIV(`FNXK_DIV)', '.MULT(10.0), .DIV(5.0)'), 'il generatore fa 200 MHz'),
    'il registro 0x34 dice un altro numero': (True, lambda k: cambia(k, D + 'fnxk_clock_cfg.vh', R + 'MHZ10 1875', R + 'MHZ10 2000'), 'il registro 0x34 dice [200.0]'),
    'costruito senza il passaggio': (True, lambda k: cambia(k, D + 'fnxk_clock_cfg.vh', R + 'CROSSING 1', R + 'CROSSING 0'), '0 generatori di clock'),
    'un file del passaggio non arriva in design/': (True, lambda k: os.remove(os.path.join(k, D + 'fnxk_flush.sv')), 'fnxk_flush'),
    'il generatore di una IP di Xilinx, che lo script non legge': (True, lambda k: cambia(k, D + 'fnxk_clock.sv', 'MMCME4_ADV #(', 'clk_mmcm_a #('), 'clk_mmcm_a'),
    'un filo che non passa dalle code': (True, lambda k: cambia(k, D + 'fnx_cl_f2.sv', '.clk(clk_core), .rst_n(rst_n_core),', '.clk(clk_core), .rst_n(rst_n_core && rst_main_n),'), 'outside the modules of the crossing'),
    'nessun file dei vincoli': (False, lambda k: os.remove(os.path.join(k, XDC)), 'cl_timing_user.xdc does not exist'),
    'il file dei vincoli vuoto del modello': (False, lambda k: kit_clock.write(os.path.join(k, XDC), git(MODELLO + 'constraints/cl_timing_user.xdc')), 'the constraints of the crossing have not been read'),
    'i vincoli con un altro nome': (False, lambda k: (os.rename(os.path.join(k, XDC), os.path.join(k, XDC).replace('timing_user', 'timing_core')), kit_clock.write(os.path.join(k, XDC), '# niente\n')), 'the constraints of the crossing have not been read'),
    'i vincoli senza il clock dei core': (False, lambda k: cambia(k, XDC, 'create_generated_clock ', '# create_generated_clock '), 'the constraints of the crossing have not been read'),
    # the run of 28/12/2026, with the name of that day in the constraints and in the check: right after the synthesis, stopped before the placement
    'il clock dei core con il nome di un clock della shell': (False, lambda k: (cambia(k, XDC, 'create_generated_clock -name fnx_core_clk ', 'create_generated_clock -name clk_core '),
                                                                              *[cambia(k, f, CONTROLLO % x, 'set fnxk_clock clk_core\n' + CONTROLLO % x) for f, x in ((SYNTH, 'after the synthesis'), (LEVEL, 'before the placement'))]),
                                                             'FNXK CROSSING WRONG (before the placement): the clock of the cores is called clk_out_auto, not clk_core: another clock already has that name'),
    'il controllo chiede 200 MHz': (False, lambda k: cambia(k, SYNTH, CONTROLLO % 'after the synthesis', 'fnxk_check_or_stop 200 {after the synthesis}\n'), 'asked for 200 MHz'),
    'set_clock_groups del kit rimasto': (False, lambda k: originale(k, DDR), 'are not timed at all'),
    'nessun controllo dopo la sintesi': (False, lambda k: cambia(k, SYNTH, CONTROLLO % 'after the synthesis', ''), 'le fasi sono'),
    'nessun controllo prima del piazzamento': (False, lambda k: cambia(k, LEVEL, CONTROLLO % 'before the placement', ''), 'le fasi sono'),
    'i vincoli persi nel collegamento': (False, lambda k: cambia(k, LEVEL, 'print "Writing post-link design checkpoint"', 'set ::exceptions {}'), 'FNXK CROSSING WRONG (before the placement)'),
}


def git(nome):
    return subprocess.run(['git', '-C', BASE, 'show', f'HEAD:{nome}'], capture_output=True, text=True, check=True).stdout


# kit_clock.py su un kit cambiato: nome: (che cosa si cambia nel kit appena scaricato, che cosa deve dire). None: va bene
KIT = {
    'il kit di oggi': (lambda k: None, None),
    'il kit legge i vincoli con un altro nome': (lambda k: (cambia(k, SYNTH, '${constraints_dir}/cl_timing_user.xdc', '${constraints_dir}/cl_timing_nuovo.xdc'), cambia(k, SYNTH, 'LATE [get_files cl_timing_user.xdc]', 'LATE [get_files cl_timing_nuovo.xdc]'),
                                                            os.rename(os.path.join(k, XDC), os.path.join(k, XDC).replace('_user', '_nuovo'))), None),
    'il kit non legge vincoli dei tempi': (lambda k: cambia(k, SYNTH, '  ${constraints_dir}/cl_synth_user.xdc \\\n  ${constraints_dir}/cl_timing_user.xdc\n', '  ${constraints_dir}/cl_synth_user.xdc\n'), 'the timing constraints'),
    'il file che il kit legge non c\'è': (lambda k: os.remove(os.path.join(k, XDC)), 'is not in the kit'),
    'il kit non chiama opt_design': (lambda k: cambia(k, LEVEL, '\nopt_design\n', '\nopt_design -directive Explore\n'), 'opt_design in build_level_1_cl.tcl: found 0'),
    'il kit non ha più la sua riga set_clock_groups': (lambda k: cambia(k, DDR, 'set_clock_groups -asynchronous', 'set_false_path'), 'set_clock_groups in cl_ddr_timing_aws.xdc: found 0'),
    'set_clock_groups di altri clock': (lambda k: cambia(k, DDR, 'IS_DDR_PRESENT', 'ALTRO'), 'is not the one of the DDR'),
    'la shell ha già un clock con il nome del nostro': (lambda k: shell(k, 'create_generated_clock -name fnx_core_clk [get_pins x/O]\n'), 'the shell already has a clock called fnx_core_clk'),
    'la shell usa quel nome in una sua riga': (lambda k: shell(k, 'set_clock_groups -asynchronous -group [get_clocks {clk_spi fnx_core_clk {pll_clk[0]}}]\n'), 'the shell already has a clock called fnx_core_clk'),
    'la shell senza nomi di clock': (lambda k: shell(k, '', True), 'clk_main_a0 is not in'),
    'la shell che non si apre': (lambda k: kit_clock.write(os.path.join(k, DCP), 'x'), 'the shell cannot be read'),
    'la DDR accesa nel nostro top': (lambda k: cambia(k, D + 'fnx_cl_f2.sv', 'parameter EN_DDR = 0,', 'parameter EN_DDR = 1,'), 'EN_DDR = 0'),
    'lo script della sintesi finisce in un altro modo': (lambda k: cambia(k, SYNTH, '# Common footer', '# The end'), 'the end of synth'),
}


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--solo')
    a = a.parse_args()
    prove = [a.solo] if a.solo else PROVE
    with ThreadPoolExecutor(2) as ex:
        partite = [ex.submit(prova_design.prepara, t) for t in prove]
    pronte = [p.result()[1] for p in partite if not p.exception()]
    buono = True

    def di(ok, testo):
        nonlocal buono
        buono &= ok
        print(('ok        ' if ok else 'SBAGLIATO ') + testo, flush=True)
    try:
        for p in partite:
            p.result()
        kit = os.path.join(pronte[0], 'af')
        with ThreadPoolExecutor(3) as ex:
            fatti = list(ex.map(lambda t: circuito(os.path.join(t, 'af')), pronte))
            for prova, t, fatto in zip(prove, pronte, fatti):
                mhz = prova.split()[-1]
                male = controlla(os.path.join(t, 'af'), mhz, fatto)
                di(not male, f'{prova}: ' + ('; '.join(male) or f'generatore, registro 0x34 e vincoli a {mhz} MHz; il kit legge i nostri file e i due controlli passano'))
            if a.solo:
                return not buono

            def guasto(nome):
                cambia_circuito, fai, atteso = GUASTI[nome]
                with tempfile.TemporaryDirectory() as d:
                    k = copia(kit, d)
                    fai(k)
                    male = controlla(k, '187.5', None if cambia_circuito else fatti[0])
                return any(atteso in x for x in male), f'{nome}: {(next((x for x in male if atteso in x), None) or "; ".join(male) or "non visto")[:260]}'

            def del_kit(nome):
                fai, atteso = KIT[nome]
                with tempfile.TemporaryDirectory() as d:
                    k = copia(kit, d)
                    for f, da in ((SYNTH, MODELLO + 'scripts/synth_CL_TEMPLATE.tcl'), (LEVEL, BUILD + '/scripts/build_level_1_cl.tcl'), (XDC, MODELLO + 'constraints/cl_timing_user.xdc'), (DDR, DDR)):
                        kit_clock.write(os.path.join(k, f), git(da))
                    fai(k)
                    file = next(os.path.join(pronte[0], x, 'fnx', 'file') for x in os.listdir(pronte[0]) if x.startswith('caso-'))
                    r = subprocess.run([sys.executable, os.path.join(QUI, 'kit_clock.py'), k, os.path.join(k, CL), file, '187.5', *['cascade'] * (nome == 'il kit di oggi')], capture_output=True, text=True)
                    male = [r.stderr.strip()] if r.returncode else controlla(k, '187.5', fatti[0])
                    if not male and nome == 'il kit di oggi':
                        with open(os.path.join(k, LEVEL), encoding='utf-8') as f:
                            male = ['la riga di mmcm_cascade.xdc non si accende'] * (not re.search(r'^read_xdc \S+/mmcm_cascade.xdc$', f.read(), re.M))
                return (not male) if atteso is None else any(atteso in x for x in male), f'kit_clock.py, {nome}: {"; ".join(male)[:260] or "va bene"}'
            for ok, testo in [*ex.map(guasto, GUASTI), *ex.map(del_kit, KIT)]:
                di(ok, testo)
    finally:
        for t in pronte:
            shutil.rmtree(t, ignore_errors=True)                # fatte da questa prova
    print('TUTTO PASSATO' if buono else 'NON PASSATO')
    return not buono


if __name__ == '__main__':
    sys.exit(main())

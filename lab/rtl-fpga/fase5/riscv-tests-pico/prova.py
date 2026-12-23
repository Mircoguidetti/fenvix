"""I 45 programmi di prova RISC-V del repository di PicoRV32 (`tests/`, presi da riscv-tests) sul modello C++ del motore,
confrontati con Verilator (docs/rtl-fpga/fase5/riscv-tests-pico/PIANO.md).

Ogni programma gira due volte:
1. contro Verilator, con `confronta` della fase 1: uscite e stato uguali a ogni ciclo sui bit stretti (regola P1);
2. con il banco guidato dal solo modello, senza Verilator: stesso testo, valore di fine, cicli e accessi.
Chip `base`: PicoRV32 già convertito in fase 1, 37 programmi. Chip `muldiv`: `chip_muldiv.v`, tutti i 45.
In più, contato a parte, `nostri/sltu.S`: nei 45 l'istruzione sltu non c'è mai.

Uso:  source /home/claude/strumenti/ambiente.sh
      $FNX_STRUMENTI/venv/bin/python lab/rtl-fpga/fase5/riscv-tests-pico/prova.py [--lavoro DIR] [--scrivi FILE]
Esce con 1 se un programma non passa, manca o è in più, o se un nome non dichiarato non è mai stato confrontato.
"""
import argparse
import concurrent.futures
import glob
import os
import subprocess
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..', '..')
sys.path[:0] = [os.path.join(RTL, 'fase2', 'modello')]
import confronto_verilator as CV  # noqa: E402  (aggiunge al percorso fase1 e il compilatore della fase 2)
import converti  # noqa: E402
import veloce  # noqa: E402
import verilator as V  # noqa: E402
from banco_pico import BancoPico  # noqa: E402
from confronto import Differenza  # noqa: E402

PICO_CARTELLA = os.path.join(CV.STRUMENTI, 'src-picorv32')
PICO = os.path.join(PICO_CARTELLA, 'picorv32.v')
TESTS = os.path.join(PICO_CARTELLA, 'tests')
PICO_COMMIT = 'ef203c2b0a3fb793280f5114941416c425c5b461'
FNX_COMMIT = '83607f9c38114f8aecf9b9c60b22f30752bb213f'      # fase1/ e fase2/ si leggono a questo commit
LINK = os.path.join(RTL, 'fase1', 'banco', 'firmware', 'link.ld')
FINE = 0x600D                                                   # avvio.S
TETTO = 20000                                                   # cicli; il programma più lungo ne usa meno di 3.000
K = 4                                                           # come fase2/risultati/confronto-verilator-oggi.txt

SENZA_M = ('add addi and andi auipc beq bge bgeu blt bltu bne j jal jalr lb lbu lh lhu lui lw or ori sb sh simple '
           'sll slli slt slti sra srai srl srli sub sw xor xori').split()
CON_M = 'div divu mul mulh mulhsu mulhu rem remu'.split()
NOSTRI = ['sltu']                                               # nostri/<nome>.S, non fra i 45
CARTELLA_NOSTRI = os.path.join(QUI, 'nostri')
# nomi sempre X in Verilator, con il motivo. base: `pcpi_insn <= WITH_PCPI ? ... : 'bx` con WITH_PCPI = 0 e
# `trace_data <= 'bx` con ENABLE_TRACE = 0; muldiv: solo il secondo (qui PCPI è acceso)
CHIP = {'base': {'top': 'picorv32', 'file': [PICO], 'programmi': SENZA_M + NOSTRI,
                 'mai_stretti': {'uscita pcpi_insn', 'uscita trace_data'}},
        'muldiv': {'top': 'chip_muldiv', 'file': [PICO, os.path.join(QUI, 'chip_muldiv.v')],
                   'programmi': sorted(SENZA_M + CON_M) + NOSTRI, 'mai_stretti': {'uscita trace_data'}}}


def segna_non_finita(percorso):
    """il file dei risultati di prima non resta se questa corsa si ferma a metà."""
    if percorso:
        with open(percorso, 'w') as f:
            f.write('CORSA NON FINITA\n')


def controlla_sorgenti():
    """fase1/, fase2/ e contratti/isa.csv uguali al commit fissato; PicoRV32 al suo commit, senza modifiche."""
    r = subprocess.run(['git', '-C', RTL, 'status', '--porcelain', '--', 'fase1', 'fase2',
                        '../../docs/rtl-fpga/contratti/isa.csv'], capture_output=True, text=True, check=True)
    d = subprocess.run(['git', '-C', RTL, 'diff', '--name-only', FNX_COMMIT, '--', 'fase1', 'fase2',
                        '../../docs/rtl-fpga/contratti/isa.csv'], capture_output=True, text=True, check=True)
    if r.stdout or d.stdout:
        raise SystemExit(f'fase1/, fase2/ o isa.csv diversi dal commit {FNX_COMMIT[:8]}:\n{r.stdout}{d.stdout}')
    h = subprocess.run(['git', '-C', PICO_CARTELLA, 'rev-parse', 'HEAD'], capture_output=True, text=True, check=True)
    s = subprocess.run(['git', '-C', PICO_CARTELLA, 'status', '--porcelain'], capture_output=True, text=True, check=True)
    if h.stdout.strip() != PICO_COMMIT or s.stdout:
        raise SystemExit(f'PicoRV32 non è al commit {PICO_COMMIT[:7]} pulito: {h.stdout}{s.stdout}')


def controlla_elenco(cartella):
    """i programmi nella cartella sono esattamente i 45 attesi: uno perso non passa in silenzio."""
    trovati = {os.path.basename(x)[:-2] for x in glob.glob(os.path.join(cartella, '*.S'))}
    attesi = set(SENZA_M + CON_M)
    if len(SENZA_M) != 37 or len(attesi) != 45 or trovati != attesi:
        raise SystemExit(f'programmi diversi dai 45 attesi: mancano {sorted(attesi - trovati)}, in più '
                         f'{sorted(trovati - attesi)}')


def compila_programma(nome, uscita, cartella=TESTS):
    """<cartella>/<nome>.S (o nostri/) con avvio.S, come il Makefile di PicoRV32 (stesse definizioni): i byte da
    mettere a 0."""
    sorgente = os.path.join(CARTELLA_NOSTRI if nome in NOSTRI else cartella, nome + '.S')
    os.makedirs(uscita, exist_ok=True)
    base = os.path.join(uscita, nome)
    cc = ['clang', '--target=riscv32', '-march=rv32im', '-mabi=ilp32', '-c']
    for cmd in ([*cc, f'-DPROVA={nome}', f'-DPROVA_RET={nome}_ret', os.path.join(QUI, 'avvio.S'), '-o', base + '.avvio.o'],
                [*cc, f'-I{cartella}', f'-DTEST_FUNC_NAME={nome}', f'-DTEST_FUNC_TXT="{nome}"',
                 f'-DTEST_FUNC_RET={nome}_ret', sorgente, '-o', base + '.o'],
                ['ld.lld', '-m', 'elf32lriscv', '-T', LINK, base + '.avvio.o', base + '.o', '-o', base + '.elf'],
                ['llvm-objcopy', '-O', 'binary', base + '.elf', base + '.bin']):
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f'{nome}: {" ".join(cmd)}\n{r.stderr}')
    with open(base + '.bin', 'rb') as f:
        return f.read()


def prepara_chip(chip, lavoro):
    """converte il chip, lo compila per il motore e costruisce i due Verilator."""
    c = CHIP[chip]
    cart = os.path.join(lavoro, chip)
    os.makedirs(cart, exist_ok=True)
    testo, _info = converti.mlir_da_verilog(c['file'], c['top'])
    f, _r = converti.converti_testo(testo, 'verilog')
    with open(os.path.join(cart, 'chip.fnx'), 'w') as g:
        g.write(f.testo())
    ing = [(n, w) for _i, n, w in f.ingressi]
    usc = [(n, f.larghezza(v)) for n, v in f.uscite]
    with concurrent.futures.ThreadPoolExecutor(2) as pool:       # due compilazioni in cartelle diverse
        so = list(pool.map(lambda xi: V.compila(c['file'], c['top'], os.path.join(cart, f'vl{xi[0]}'), ing, usc, f.clock,
                                                x_assign=xi[0], x_initial=xi[1]), (('0', '0'), ('1', 'unique'))))
    programma, info = CV.compila_programma(f, 1, K)
    return {'chip': chip, 'fnx': f, 'so': so, 'ing': ing, 'usc': usc, 'programma': programma, 'info': info}


def pronto_per(pr, firmware):
    """il dizionario che `confronto_verilator.corri` vuole, con il nostro firmware nel banco."""
    top, f = CHIP[pr['chip']]['top'], pr['fnx']

    def vl():
        return tuple(V.ModelloVerilator(so, top, pr['ing'], pr['usc'], f.clock, rand_reset=k)
                     for k, so in enumerate(pr['so']))
    return {'fnx': f, 'vl': vl, 'banco': lambda: BancoPico(firmware), 'top': top, 'strada': 'verilog', 'nomi': None}


def corri_solo_modello(programma, firmware, tetto=TETTO):
    """corsa 2: il banco vede solo le uscite del modello, come nel prodotto."""
    m, banco = veloce.Macchina(programma), BancoPico(firmware)
    k = 0
    while k < tetto and not banco.finito:
        m.scrivi_ingressi(banco.ingressi(k))
        banco.osserva(k, m.vcycle()['uscite'])
        k += 1
    return banco, k


def giudica(nome, banco):
    """i motivi per cui un programma non è passato (lista vuota: passato)."""
    e = []
    if not banco.finito:
        e.append('il chip non si è fermato entro il tetto di cicli')
    if banco.testo != f'{nome}..OK\n':
        e.append(f'testo {banco.testo!r}')
    if banco.fine != FINE:
        e.append(f'valore di fine {banco.fine}')
    return e


def prova_uno(pr, nome, firmware, programma=None, tetto=TETTO):
    """le due corse di un programma. Dà un dizionario: errori (lista), cicli, accessi, hash, mai_stretti."""
    programma = programma or pr['programma']
    r = {'nome': nome, 'errori': [], 'tipo': None, 'mai_stretti': None, 'testo': None}
    try:
        c, banco, _mod = CV.corri(pronto_per(pr, firmware), programma, tetto)
    except Differenza as x:
        # un nome che il banco non sa leggere è un limite del banco, non un risultato sbagliato del modello
        r['tipo'] = 'copertura' if '(H5)' in str(x) else 'differenza'
        r['errori'].append(f'{"COPERTURA DEI NOMI" if r["tipo"] == "copertura" else "DIFFERENZA CON VERILATOR"}: {x}')
        return r
    except veloce.ErroreModello as x:        # il modello si ferma da solo (regole strette dell'ISA)
        r['tipo'] = 'errore del modello'
        r['errori'].append(f'ERRORE DEL MODELLO: {x}')
        return r
    r.update(cicli=c['cicli'], accessi=banco.accessi, hash=c['hash_finale'], mai_stretti=set(c['mai_stretti']),
             bit_stretti=c['bit_ciclo_stretti'], bit_x=c['bit_ciclo_x'], testo=banco.testo)
    r['errori'] += giudica(nome, banco)
    solo, cicli = corri_solo_modello(programma, firmware, tetto)
    a = (solo.testo, solo.fine, cicli, solo.accessi, bytes(solo.mem))
    b = (banco.testo, banco.fine, c['cicli'], banco.accessi, bytes(banco.mem))
    if a != b:
        r['errori'].append(f'la corsa con il solo modello è diversa: {a[:4]} contro {b[:4]}')
    return r


def verdetto(chip, rr):
    """(nomi mai confrontati in modo stretto in nessuna corsa, errori del chip intero)."""
    c, e = CHIP[chip], []
    if sorted(r['nome'] for r in rr) != sorted(c['programmi']):
        e.append('i programmi corsi non sono quelli attesi')
    if any(r['errori'] for r in rr):
        e.append('programmi non passati')
    # un nome stretto in almeno una corsa è stato confrontato: contano quelli mai stretti in nessuna
    finiti = [r['mai_stretti'] for r in rr if r['mai_stretti'] is not None]
    mai = set.intersection(*finiti) if finiti else set()
    if mai != c['mai_stretti']:
        e.append(f'nomi mai stretti diversi da quelli dichiarati {sorted(c["mai_stretti"])}')
    return mai, e


PRONTO = {}                                  # riempito prima di creare i processi (fork): i modelli non si copiano


def _lavoro(x):
    chip, nome, firmware = x
    return chip, prova_uno(PRONTO[chip], nome, firmware)


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--lavoro', default='/tmp/riscv-tests-pico')
    p.add_argument('--scrivi')
    a = p.parse_args()
    segna_non_finita(a.scrivi)
    controlla_sorgenti()
    controlla_elenco(TESTS)
    fuori = []

    def di(s):
        print(s, flush=True)
        fuori.append(s)
    di(f'# Test RISC-V del PicoRV32 sul modello C++ contro Verilator (prova.py; fase1 e fase2 al commit '
       f'{FNX_COMMIT[:8]}, PicoRV32 {PICO_COMMIT[:7]}); tutto MISURATO')
    firmware = {n: compila_programma(n, os.path.join(a.lavoro, 'programmi')) for n in SENZA_M + CON_M + NOSTRI}
    veloce.libreria()                        # la compila una volta sola, prima dei processi
    t0 = time.time()
    for chip in CHIP:
        PRONTO[chip] = prepara_chip(chip, a.lavoro)
    t_prep = time.time() - t0
    lavori = [(chip, n, firmware[n]) for chip in CHIP for n in CHIP[chip]['programmi']]
    t0 = time.time()
    esiti = {chip: [] for chip in CHIP}
    with concurrent.futures.ProcessPoolExecutor(os.cpu_count()) as pool:
        for chip, r in pool.map(_lavoro, lavori):
            esiti[chip].append(r)
    t_corse = time.time() - t0
    sbagliato = False
    for chip, rr in esiti.items():
        pr = PRONTO[chip]
        di(f'## {chip}: modulo {CHIP[chip]["top"]}, FNX-IR {len(pr["fnx"].nodi)} operazioni, {len(pr["fnx"].regs)} '
           f'registri; k = {pr["info"]["k"]}, VCPL {pr["info"]["vcpl"]}')
        di('programma cicli accessi hash_finale bit_stretti bit_X esito')
        for r in rr:
            if r['errori']:
                di(f'{r["nome"]} NON PASSATO: {"; ".join(r["errori"])}')
            else:
                di(f'{r["nome"]} {r["cicli"]} {r["accessi"]} {r["hash"]} {r["bit_stretti"]} {r["bit_x"]} passato')
        buoni = [r for r in rr if not r['errori']]
        mai, errori = verdetto(chip, rr)
        n = [sum(x in NOSTRI for x in xs) for xs in ([r['nome'] for r in buoni], CHIP[chip]['programmi'])]
        di(f'{chip}: passati {len(buoni) - n[0]} su {len(CHIP[chip]["programmi"]) - n[1]} della raccolta e {n[0]} su {n[1]} '
           f'nostri {NOSTRI}; cicli confrontati '
           f'{sum(r["cicli"] for r in buoni)}; nomi mai confrontati in modo stretto in nessuna corsa: {sorted(mai)}')
        if errori:
            sbagliato = True
            di(f'ERRORE: {"; ".join(errori)}')
    di(f'esito: {"NON PASSATO" if sbagliato else "TUTTO PASSATO"} (preparazione {t_prep:.0f} s, corse {t_corse:.0f} s)')
    if a.scrivi:
        with open(a.scrivi, 'w') as g:
            g.write('\n'.join(fuori) + '\n')
    return 1 if sbagliato else 0


if __name__ == '__main__':
    sys.exit(main())

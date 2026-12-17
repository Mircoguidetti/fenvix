"""T5 (CONFRONTO-VERILATOR.md): il modello C++ con il programma compilato, confrontato direttamente con Verilator.

Stesso banco, stessi due Verilator (`--x-assign 0` e `1`, regola P1) e stessa funzione `confronta` della fase 1, usati
così come sono: al posto dell'interprete c'è `ModelloComeInterprete`, che ha la sua interfaccia sopra
`veloce.Macchina`. Il modello non vede mai l'interprete: la sola verità è Verilator.

Uso (venv con KaHyPar se F > 1):
  venv/python modello/confronto_verilator.py pico [--cicli N] [--F F] [--lavoro DIR]
  venv/python modello/confronto_verilator.py piccolo|grande [--cicli N] [--F F] [--lavoro DIR]
Rocket: FIR della fase 1 (`gen-tiny-prova2`, `gen-default-prova2`), reset alto nei cicli [0, 20) e [N/2, N/2 + 20),
controllo del programma di prova e nomi mai stretti dichiarati in `fase1/rocket/mai-stretti-*.txt` (come
`fase1/prova_rocket.py --controllo --mai-stretti-permessi`). PicoRV32: firmware della fase 1 fino alla fine.
Esce con 1 se qualcosa non torna.
"""
import argparse
import os
import resource
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
FASE1 = os.path.join(QUI, '..', '..', 'fase1')
sys.path[:0] = [QUI, os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', 'motore'),
                os.path.join(FASE1, 'fnxir'), os.path.join(FASE1, 'banco'), FASE1]
import compila_fpga  # noqa: E402
import compila  # noqa: E402
import converti  # noqa: E402
import isa as ISA  # noqa: E402
import modello_rif  # noqa: E402
import veloce  # noqa: E402
import verilator as V  # noqa: E402
from confronto import Differenza, confronta  # noqa: E402

STRUMENTI = os.environ.get('FNX_STRUMENTI', '/home/claude/strumenti')
FIR = {'piccolo': os.path.join(STRUMENTI, 'src-rocket', 'gen-tiny-prova2'),
       'grande': os.path.join(STRUMENTI, 'src-rocket', 'gen-default-prova2')}
MAI_STRETTI = {'piccolo': os.path.join(FASE1, 'rocket', 'mai-stretti-piccolo.txt'),
               'grande': os.path.join(FASE1, 'rocket', 'mai-stretti-grande.txt')}
MAI_STRETTI_PICO = {'uscita pcpi_insn', 'uscita trace_data'}     # come fase1/prova_pico.py
HASH_FASE1 = {'piccolo': (24000, '19924d6d90606a1a'), 'grande': (26000, '931e949ea7e58ada'),
              'pico': (621533, '32d346e3f6534847')}             # fase1/risultati/*: hash finale sui bit stretti


class ErroreAdattatore(Exception):
    pass


class ModelloComeInterprete:
    """L'interfaccia dell'interprete (imposta, valuta, fronte, stato) sopra veloce.Macchina. Un Vcycle fa insieme la
    valutazione e il fronte: `valuta` lo esegue e ne tiene il risultato, `fronte` controlla solo l'ordine."""

    def __init__(self, f, macchina):
        self.m = macchina
        self.uscite = [n for n, _v in f.uscite]
        self.w_uscita = {n: f.larghezza(v) for n, v in f.uscite}
        self.registri = [d['nome'] for d in f.regs.values() if not d['interno']]
        self.w_reg = {d['nome']: d['larghezza'] for d in f.regs.values() if not d['interno']}
        self.memorie = [d['nome'] for d in f.mems.values()]
        self.forma_mem = {d['nome']: (d['profondita'], d['larghezza']) for d in f.mems.values()}
        self.ingressi = {}
        self.ultimo = None
        self.valutato = False

    def imposta(self, valori):
        self.ingressi = dict(valori)

    def valuta(self):
        if self.valutato:
            raise ErroreAdattatore('valuta chiamato due volte nello stesso ciclo (farebbe due Vcycle)')
        if self.ingressi:
            self.m.scrivi_ingressi(self.ingressi)
        s = self.m.vcycle()
        self.ultimo = s
        self.valutato = True
        u = s['uscite']
        if set(u) != set(self.uscite):
            raise ErroreAdattatore(f'uscite del modello diverse da quelle del FNX-IR: mancano '
                                   f'{sorted(set(self.uscite) - set(u))[:5]}, in più {sorted(set(u) - set(self.uscite))[:5]}')
        for n in self.uscite:
            if u[n] >> self.w_uscita[n]:
                raise ErroreAdattatore(f'uscita {n}: bit accesi oltre la larghezza {self.w_uscita[n]}')
        return {n: u[n] for n in self.uscite}

    def fronte(self):
        if not self.valutato:
            raise ErroreAdattatore('fronte senza valuta in questo ciclo')
        self.valutato = False

    def stato(self):
        if self.ultimo is None or self.valutato:
            raise ErroreAdattatore('stato prima del fronte')
        r, m = self.ultimo['registri'], self.ultimo['memorie']
        mancano = [n for n in self.registri if n not in r] + [n for n in self.memorie if n not in m]
        if mancano:
            raise ErroreAdattatore(f'nomi del FNX-IR che il modello non ha (copertura, H5): {mancano[:5]}')
        out = {}
        for n in self.registri:                   # confronta guarda solo i bit sotto la larghezza: qui quelli sopra
            if r[n] >> self.w_reg[n]:
                raise ErroreAdattatore(f'registro {n}: bit accesi oltre la larghezza {self.w_reg[n]}')
            out[n] = r[n]
        for n in self.memorie:                    # confronta usa zip: una memoria corta passerebbe
            prof, w = self.forma_mem[n]
            voci = list(m[n])
            if len(voci) != prof:
                raise ErroreAdattatore(f'memoria {n}: {len(voci)} voci nel modello, {prof} nel FNX-IR')
            if any(x >> w for x in voci):
                raise ErroreAdattatore(f'memoria {n}: bit accesi oltre la larghezza {w}')
            out[n] = voci
        return out


def compila_programma(f, F=1, k=None, L=14):
    """come le prove lunghe: F = 1 prepara (catene, legalizzazione, C5a) e compila; F > 1 compila_fpga. Il programma passa dal file."""
    tab = ISA.leggi_tabella()
    if F > 1:
        doc, prog, info = compila_fpga.compila_fpga(f, F, k=k, L=L, tab=tab)
    else:
        W = compila_fpga.prepara(f)          # T6: catene di mux ad albero, legalizzazione, C5a
        doc, prog, info = compila.compila(W, k=k, L=L, tab=tab)
    with tempfile.TemporaryDirectory() as d:
        nome = os.path.join(d, 'chip')
        modello_rif.scrivi_file(nome, doc, prog, tab)
        p = modello_rif.Programma.da_file(nome, tab)
    return p, info


def prepara_pico(lavoro):
    """FNX-IR, due Verilator e firmware del PicoRV32 come fase1/prova_pico.py."""
    from banco_pico import BancoPico
    os.makedirs(lavoro, exist_ok=True)
    subprocess.run(['bash', os.path.join(FASE1, 'banco', 'firmware', 'compila.sh'), os.path.join(lavoro, 'fw')],
                   capture_output=True, text=True, check=True)
    with open(os.path.join(lavoro, 'fw', 'firmware.bin'), 'rb') as fw:
        firmware = fw.read()
    pico = os.path.join(STRUMENTI, 'src-picorv32', 'picorv32.v')
    testo, _info = converti.mlir_da_verilog([pico], 'picorv32')
    f, _r = converti.converti_testo(testo, 'verilog')
    ingressi = [(n, w) for _i, n, w in f.ingressi]
    uscite = [(n, f.larghezza(v)) for n, v in f.uscite]
    so0 = V.compila([pico], 'picorv32', os.path.join(lavoro, 'vl0'), ingressi, uscite, f.clock, x_assign='0')
    so1 = V.compila([pico], 'picorv32', os.path.join(lavoro, 'vl1'), ingressi, uscite, f.clock, x_assign='1',
                    x_initial='unique')
    vl = lambda: (V.ModelloVerilator(so0, 'picorv32', ingressi, uscite, f.clock),  # noqa: E731
                  V.ModelloVerilator(so1, 'picorv32', ingressi, uscite, f.clock, rand_reset=1))
    return {'fnx': f, 'vl': vl, 'banco': lambda: BancoPico(firmware), 'top': 'picorv32', 'strada': 'verilog',
            'nomi': None}


def prepara_rocket(chip, lavoro, cicli, reset=20):
    """FNX-IR, Verilog di firtool, nomi e due Verilator come fase1/prova_rocket.py."""
    import nomi_firtool
    from prova_rocket import BancoReset
    os.makedirs(lavoro, exist_ok=True)
    fir, anno = os.path.join(FIR[chip], 'FnxRocketTop.fir'), os.path.join(FIR[chip], 'FnxRocketTop.anno.json')
    sv = os.path.join(lavoro, 'rocket.sv')
    converti._esegui(converti.comando_firtool(fir, anno, True, '-o', sv))
    testo, _info = converti.mlir_da_firrtl(fir, anno, ignora_sconosciute=True)
    f, _r = converti.converti_testo(testo, 'firrtl')
    nomi = nomi_firtool.leggi(fir, anno, ignora_sconosciute=True)
    if [n for _i, n, _w in f.ingressi] != ['reset']:
        raise SystemExit(f'ingressi attesi: solo reset; trovati {[n for _i, n, _w in f.ingressi]}')
    ingressi = [(n, w) for _i, n, w in f.ingressi]
    uscite = [(n, f.larghezza(v)) for n, v in f.uscite]
    top = 'FnxRocketTop'
    so0 = V.compila([sv], top, os.path.join(lavoro, 'vl0'), ingressi, uscite, f.clock, definizioni=('SYNTHESIS',),
                    x_assign='0')
    so1 = V.compila([sv], top, os.path.join(lavoro, 'vl1'), ingressi, uscite, f.clock, definizioni=('SYNTHESIS',),
                    x_assign='1', x_initial='unique')
    vl = lambda: (V.ModelloVerilator(so0, top, ingressi, uscite, f.clock),  # noqa: E731
                  V.ModelloVerilator(so1, top, ingressi, uscite, f.clock, rand_reset=1))
    return {'fnx': f, 'vl': vl, 'banco': lambda: BancoReset(reset, cicli // 2), 'top': top, 'strada': 'firrtl',
            'nomi': nomi}


def corri(pronto, programma, cicli, adattatore=ModelloComeInterprete, registro=None):
    """un confronto da capo (Verilator nuovi a ogni chiamata: un modello di Verilator ha stato e si ricrea dalla stessa
    libreria; vlib.cpp ne tiene uno per libreria, quindi si crea solo dopo aver chiuso il precedente): dà (risultato
    di confronta, banco, adattatore)."""
    banco = pronto['banco']()
    mod = adattatore(pronto['fnx'], veloce.Macchina(programma))
    vl0, vl1 = pronto['vl']()
    try:
        r = confronta(mod, vl0, vl1, pronto['fnx'], pronto['top'], banco, cicli, pronto['strada'],
                      registro=registro, nomi=pronto['nomi'])
    finally:
        vl0.chiudi()
        vl1.chiudi()
    return r, banco, mod


def main():
    a = argparse.ArgumentParser()
    a.add_argument('chip', choices=['pico', 'piccolo', 'grande'])
    a.add_argument('--cicli', type=int)
    a.add_argument('--F', type=int, default=1)
    a.add_argument('--k', type=int)
    a.add_argument('--lavoro')
    a = a.parse_args()
    cicli = a.cicli or (1000000 if a.chip == 'pico' else HASH_FASE1[a.chip][0])
    lavoro = a.lavoro or f'/tmp/confronto_verilator/{a.chip}'
    t0 = time.time()
    if a.chip == 'pico':
        pronto = prepara_pico(lavoro)
    else:
        pronto = prepara_rocket(a.chip, lavoro, cicli)
    t_vl = time.time() - t0
    t0 = time.time()
    p, info = compila_programma(pronto['fnx'], a.F, a.k)
    t_comp = time.time() - t0
    print(f'{a.chip}: FNX-IR {len(pronto["fnx"].nodi)} operazioni; F = {a.F}, k = {info["k"]}, VCPL {info["vcpl"]}; '
          f'firtool, conversione e Verilator {t_vl:.0f} s, compilazione {t_comp:.0f} s', flush=True)
    t0 = time.time()
    errori = []
    try:
        with open(os.path.join(lavoro, f'hash-F{a.F}.txt'), 'w') as reg:
            r, banco, mod = corri(pronto, p, cicli, registro=reg)
    except Differenza as e:
        print(f'DIFFERENZA con Verilator: {e}')
        return 1
    t_conf = time.time() - t0
    print(f'cicli confrontati: {r["cicli"]} (uscite e stato del modello uguali a Verilator sui bit stretti a ogni '
          f'ciclo), hash finale {r["hash_finale"]}; registri {r["registri_confrontati"]}, memorie '
          f'{r["memorie_confrontate"]}; bit-ciclo stretti {r["bit_ciclo_stretti"]}, dipendenti da X {r["bit_ciclo_x"]}; '
          f'confronto {t_conf:.0f} s ({r["cicli"] / t_conf:.0f} cicli/s, modello e due Verilator insieme) (MISURATO)')
    if a.chip == 'pico':
        permessi = MAI_STRETTI_PICO
        print(f'firmware: testo {banco.testo!r}, valore di fine {banco.fine}, accessi {banco.accessi}')
        if banco.testo != 'ok\n' or not banco.finito:
            errori.append('firmware non finito con ok')
    else:
        from prova_rocket import MEMORIA_MMIO, controllo_atteso
        with open(MAI_STRETTI[a.chip]) as fm:
            permessi = {x.split('#', 1)[0].strip() for x in fm} - {''}
        parole = mod.stato()[MEMORIA_MMIO]
        fine, valore = parole[0] & 0xFFFFFFFF, parole[0] >> 32
        print(f'programma di prova (memoria MMIO del modello): segno di fine {fine:#x} (atteso 0xc0ffee01), valore '
              f'{valore:#x} (atteso {controllo_atteso():#x})')
        if fine != 0xC0FFEE01 or valore != controllo_atteso():
            errori.append('programma di prova sbagliato')
    non_dichiarati = sorted(set(r['mai_stretti']) - permessi)
    print(f'nomi mai confrontati in modo stretto: {len(r["mai_stretti"])}, non dichiarati: {non_dichiarati[:20]}')
    if non_dichiarati:
        errori.append('nomi mai stretti non dichiarati')
    n1, h1 = HASH_FASE1[a.chip]
    if r['cicli'] == n1:
        uguale = r['hash_finale'] == h1
        print(f'hash finale della fase 1 (interprete contro Verilator, stessi cicli): {h1}: '
              f'{"uguale" if uguale else "DIVERSO"}')
        if not uguale:
            errori.append('hash finale diverso dalla fase 1')
    print(f'picco di memoria del processo {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss // 1024} MiB, dei '
          f'processi figli (firtool, Verilator) {resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss // 1024} MiB')
    if errori:
        print(f'ERRORE: {errori}')
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())

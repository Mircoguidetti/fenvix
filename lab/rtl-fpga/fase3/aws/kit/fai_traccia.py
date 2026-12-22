"""Fase 3, P10: traccia della simulazione con il kit AWS (docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §5).

Corre un programma di `genera.py` (8 x 8 core, L = 14, W = 16.384, come il top `f2/fnx_cl_f2.sv`) con il banco di
P9 (`banco/rtl_cl.py`: CL in Verilator, shell finta, host `host/fnx_host.c`), con in mezzo il registratore
`registra.cpp`, che scrive ogni chiamata dell'host alla piattaforma. I file di P9 non cambiano: la libreria si
costruisce qui, con `piattaforma_cl.cpp` compilato con -Dpf_xxx=vero_pf_xxx.

Passi registrati: caricamento di tutti i core con XDMA (come il banco), VCICLI Vcycle (il banco li confronta con il
modello ciclo per ciclo e con lo stato delle memorie simulate), poi letture finali con XDMA (registri di tutti i core,
memoria di alcuni), poi una scrittura con BAR4 e la sua rilettura.

Uscita (`traccia.txt.gz`), una operazione per riga, numeri in esadecimale:
  FNXTRACCIA 1 <operazioni>          prima riga
  W off val | R off val              OCL: scrittura; lettura da confrontare
  P off val                          OCL: rileggi finché vale val (attesa attiva dell'host)
  DW|DR|BW byte parole               XDMA in scrittura, XDMA in lettura (da confrontare), BAR4 in scrittura;
                                     seguono righe "Z k" (k parole a zero) o "V k w1 .. wk" (k <= 8 parole da 64 bit)
  BR byte val                        BAR4: lettura da 32 bit da confrontare
  E                                  fine
Regole della conversione: le letture fatte in un giro di attesa (fra l'ultima operazione che non è una lettura e un
`pf_rilassa`) si tolgono, perché in XSIM il numero di giri cambia; le letture dei registri che l'host aspetta
(0x0C parole scritte dal PCIS, 0x48 stato della macchina) diventano P, così anche un'attesa che in Verilator è finita
al primo giro in XSIM può aspettare.

Uso: python fai_traccia.py [--seme N] [--vcicli N] [--uscita FILE] [--grezzo FILE]
"""
import argparse
import ctypes
import gzip
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
BANCO = os.path.normpath(os.path.join(QUI, '..', '..', 'banco'))
sys.path.insert(0, BANCO)
import genera  # noqa: E402
import rtl  # noqa: E402
import rtl_cl  # noqa: E402

NX, NY, L, W = 8, 8, 14, 16384          # come f2/fnx_cl_f2.sv
NOMI_PF = ['pf_apri', 'pf_apri_n', 'pf_scegli', 'pf_chiudi', 'pf_nome', 'pf_ocl_scrivi', 'pf_ocl_leggi',
           'pf_bar4_scrivi', 'pf_bar4_leggi32', 'pf_buffer', 'pf_dma', 'pf_metriche', 'pf_ns', 'pf_rilassa']
ATTESE = {0x0C, 0x40 + 4 * 2}            # OCL_PAROLE, OCL_MACCH + 4 * M_STATO
REGISTRA = os.path.join(QUI, 'registra.cpp')


def a_core(c, sp, o):
    return (c << 20) | (sp << 18) | o


def costruisci(cartella):
    """come rtl_cl.costruisci(8, 8, 14, 16384), con il registratore fra host e shell finta"""
    sha_mod = rtl_cl.veloce.sha_sorgente()
    tutti = rtl_cl.SORGENTI_RTL + [rtl_cl.BANCO_CPP, rtl_cl.FINTA_CPP, rtl_cl.HOST_C, REGISTRA] + rtl_cl.INTESTAZIONI
    etichetta = hashlib.sha256((rtl._sha(tutti) + sha_mod + rtl_cl.OPZIONI + repr((NX, NY, L, W))).encode()
                               ).hexdigest()[:16]
    dove = os.path.join(cartella, f'kit-{etichetta}')
    lib = os.path.join(dove, 'libbanco_kit.so')
    if not os.path.exists(lib):
        obj = os.path.join(dove, f'obj-{os.getpid()}')
        os.makedirs(obj, exist_ok=True)
        maschera = (1 << 2048) - 1
        cmd = ['verilator', '--cc', '--build', '-j', '4', '--Mdir', obj, '--top-module', 'fnx_cl',
               '-Wno-fatal', '--x-assign', '0', '--x-initial', '0', f'-GNX={NX}', f'-GNY={NY}', f'-GL={L}',
               f'-GW={W}', f"-GMEM_MASK=2048'h{maschera:x}", '-CFLAGS', f'-fPIC {rtl_cl.OPZIONI}',
               *rtl_cl.SORGENTI_RTL]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'Verilator fallito:\n{r.stdout[-3000:]}\n{r.stderr[-3000:]}')
        root = subprocess.run(['verilator', '--getenv', 'VERILATOR_ROOT'], capture_output=True,
                              text=True).stdout.strip()
        inc = ['-I', rtl.MOD, '-I', obj, '-I', BANCO, '-I', rtl_cl.HOST,
               '-I', os.path.join(root, 'include'), '-I', os.path.join(root, 'include', 'vltstd')]
        host_o = os.path.join(obj, 'fnx_host.o')
        r = subprocess.run(['gcc', '-std=c11', *rtl_cl.OPZIONI.split(), '-fPIC', '-Wall', '-Wextra', '-Werror',
                            '-I', rtl_cl.HOST, '-c', rtl_cl.HOST_C, '-o', host_o], capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione dell\'host fallita:\n{r.stderr[-5000:]}')
        reg_o = os.path.join(obj, 'registra.o')
        r = subprocess.run(['g++', '-std=c++17', *rtl_cl.OPZIONI.split(), '-fPIC', '-Wall', '-Wextra', '-Werror',
                            '-I', rtl_cl.HOST, '-c', REGISTRA, '-o', reg_o], capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione del registratore fallita:\n{r.stderr[-5000:]}')
        cfg = [f'-DCFG_NX={NX}', f'-DCFG_NY={NY}', f'-DCFG_L={L}', f'-DCFG_W={W}']
        rinomina = [f'-D{n}=vero_{n}' for n in NOMI_PF]
        # la shell finta da sola, con i nomi cambiati; il banco a parte, con i nomi veri (chiama solo fnxh_ e finta_)
        finta_o = os.path.join(obj, 'finta.o')
        r = subprocess.run(['g++', '-std=c++17', *rtl_cl.OPZIONI.split(), '-fPIC', *cfg, *rinomina, *inc, '-c',
                            rtl_cl.FINTA_CPP, '-o', finta_o], capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione della shell finta fallita:\n{r.stderr[-5000:]}')
        tmp = lib + f'.{os.getpid()}.tmp'
        cmd = ['g++', '-std=c++17', *rtl_cl.OPZIONI.split(), '-shared', '-fPIC', f'-DSORGENTE_SHA="{sha_mod}"', *cfg,
               *inc, rtl_cl.BANCO_CPP, finta_o, reg_o, host_o, os.path.join(obj, 'Vfnx_cl__ALL.a'),
               os.path.join(obj, 'libverilated.a'), '-Wl,-Bsymbolic', '-pthread', '-latomic', '-o', tmp]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode:
            raise RuntimeError(f'compilazione del banco fallita:\n{r.stderr[-5000:]}')
        os.replace(tmp, lib)
        shutil.rmtree(obj, ignore_errors=True)
    return lib


def carica_libreria(lib):
    """la libreria del kit con i tipi di rtl_cl, messa al posto di quella di rtl_cl per 8 x 8"""
    so = _tipi(lib)
    rtl_cl._LIBRERIE[(NX, NY, L, W, ())] = so
    return so


def _tipi(lib):
    # rtl_cl.costruisci carica la .so e le dà i tipi alla fine: per non ricopiare l'elenco, si fa credere a
    # costruisci che la libreria esista già in una cartella con la sua etichetta
    vero = rtl_cl.CARTELLA
    tmp = tempfile.mkdtemp(prefix='kit-tipi-')
    try:
        sha_mod = rtl_cl.veloce.sha_sorgente()
        tutti = rtl_cl.SORGENTI_RTL + [rtl_cl.BANCO_CPP, rtl_cl.FINTA_CPP, rtl_cl.HOST_C] + rtl_cl.INTESTAZIONI
        etichetta = hashlib.sha256((rtl._sha(tutti) + sha_mod + rtl_cl.OPZIONI + repr((NX, NY, L, W, ()))).encode()
                                   ).hexdigest()[:16]
        os.makedirs(os.path.join(tmp, f'cl-{etichetta}'))
        os.symlink(lib, os.path.join(tmp, f'cl-{etichetta}', 'libbanco_cl.so'))
        rtl_cl.CARTELLA = tmp
        return rtl_cl.costruisci(NX, NY, L, W)
    finally:
        rtl_cl.CARTELLA = vero
        shutil.rmtree(tmp, ignore_errors=True)


def corri(seme, vcicli, grezzo, cartella):
    lib = costruisci(cartella)
    os.environ['FNX_TRACCIA'] = grezzo
    so = carica_libreria(lib)
    g = genera.Generatore(seme, NX, NY, L, W=W, F=1)
    p = g.programma()
    m = rtl_cl.Macchina(p, seme=seme, ogni_n1=0, ogni_dma=0)
    for _ in range(vcicli):
        m.scrivi_ingressi(g.valori_ingressi())
        m.vcycle()
    f = m.finta()
    assert f[2] == 0 and f[3] == 0, f'shell finta: {f}'
    # letture finali con XDMA: registri di tutti i core, memoria dei primi 4 (gli altri sono uguali per costruzione:
    # azzerati e scritti solo da LST, che il banco ha confrontato con il modello)
    buf = (ctypes.c_uint64 * 2048)()
    for c in range(NX * NY):
        assert so.fnxh_leggi_blocco(0, a_core(c, 0, 0), buf, 2048) == 0
    mem = (ctypes.c_uint64 * W)()
    for c in range(4):
        assert so.fnxh_leggi_blocco(0, a_core(c, 1, 0), mem, W) == 0
    # BAR4 (seconda strada di CL.md §3): 16 parole nella memoria del core 1, rilette con XDMA e una con BAR4
    d = (ctypes.c_uint64 * 16)(*[(0x1111 * (i + 1)) & 0xFFFF for i in range(16)])
    assert so.fnxh_scrivi_bar4(0, a_core(1, 1, 8), d, 16, 10 ** 9) == 0
    assert so.fnxh_leggi_blocco(0, a_core(1, 1, 8), mem, 16) == 0
    assert list(mem[:16]) == list(d), 'BAR4: rilettura diversa'
    v = ctypes.c_uint32()
    assert so.pf_bar4_leggi32(a_core(1, 1, 8) * 8, ctypes.byref(v)) == 0
    so.pf_chiudi()
    return p, m


def converti(grezzo, uscita):
    ops = []
    letture = []          # letture dopo l'ultima operazione che non è una lettura

    def svuota():
        for off, val in letture:
            ops.append(('P' if off in ATTESE else 'R', off, val))
        letture.clear()

    for riga in open(grezzo):
        t = riga.split()
        if not t:
            continue
        k = t[0]
        if k == 'X':
            raise RuntimeError(f'chiamata fallita nella traccia: {riga.strip()}')
        if k == 'F':
            if int(t[1], 16) != 0:
                raise RuntimeError('una sola FPGA nella traccia')
            continue
        if k == 'S':
            letture.clear()
            continue
        if k == 'R':
            letture.append((int(t[1], 16), int(t[2], 16)))
            continue
        svuota()
        if k == 'W':
            ops.append(('W', int(t[1], 16), int(t[2], 16)))
        elif k == 'BR':
            ops.append(('BR', int(t[1], 16), int(t[2], 16)))
        elif k in ('DW', 'DR', 'BW'):
            byte, n = int(t[1], 16), int(t[2], 16)
            parole = [int(x, 16) for x in t[3:]]
            if n % 8 or len(parole) != n // 8 or byte % 8:
                raise RuntimeError(f'operazione {k} non a parole: {riga[:80]}')
            ops.append((k, byte, parole))
        else:
            raise RuntimeError(f'riga sconosciuta: {riga[:80]}')
    svuota()
    with gzip.open(uscita, 'wt', compresslevel=9) as o:
        o.write(f'FNXTRACCIA 1 {len(ops)}\n')
        for op in ops:
            if op[0] in ('W', 'R', 'P', 'BR'):
                o.write(f'{op[0]} {op[1]:x} {op[2]:x}\n')
                continue
            k, byte, parole = op
            o.write(f'{k} {byte:x} {len(parole):x}\n')
            i = 0
            while i < len(parole):
                j = i
                while j < len(parole) and parole[j] == 0:
                    j += 1
                if j > i:
                    o.write(f'Z {j - i:x}\n')
                    i = j
                    continue
                v = []
                while i < len(parole) and parole[i] != 0 and len(v) < 8:
                    v.append(parole[i])
                    i += 1
                o.write(f'V {len(v):x} ' + ' '.join(f'{x:x}' for x in v) + '\n')
        o.write('E\n')
    return ops


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--seme', type=int, default=10)
    a.add_argument('--vcicli', type=int, default=3)
    a.add_argument('--uscita', default=os.path.join(QUI, 'traccia.txt.gz'))
    a.add_argument('--grezzo', default='/tmp/p10/traccia-grezza.txt')
    a.add_argument('--cartella', default=os.environ.get('FNXK_CARTELLA', '/tmp/p10/costruito'))
    a = a.parse_args()
    os.makedirs(os.path.dirname(a.grezzo), exist_ok=True)
    p, m = corri(a.seme, a.vcicli, a.grezzo, a.cartella)
    ops = converti(a.grezzo, a.uscita)
    conta = {}
    parole = 0
    for op in ops:
        conta[op[0]] = conta.get(op[0], 0) + 1
        if op[0] in ('DW', 'DR', 'BW'):
            parole += len(op[2])
    print(f'traccia {a.uscita}: {len(ops)} operazioni {dict(sorted(conta.items()))}, {parole} parole in DMA e BAR4 '
          f'({parole * 8 / 2 ** 20:.1f} MiB), {os.path.getsize(a.uscita)} byte compressi; programma seme {a.seme}, '
          f'{a.vcicli} Vcycle, VCPL {p.vcpl}, {rtl_cl.Macchina.finta(m)[0]} transazioni nella shell finta')


if __name__ == '__main__':
    main()

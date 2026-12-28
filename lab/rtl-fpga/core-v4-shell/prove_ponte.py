"""Il ponte `rtl/fnx4_cl.sv` da solo, con tutte le prove del ponte della fase 3 (`fase3/banco/test_cl.py`, usate da fuori e non cambiate).

Quelle prove hanno dentro la macchina di oggi, che risponde il ciclo dopo: qui le si mettono davanti dei registri, così risponde RIT cicli
dopo come quella v4. In più: i cicli di una chiamata XDMA da 4 e 8 KB, che devono restare quelli di oggi (`CL.md` §3, limite 8 µs); e un banco a caso
(`banco/banco_ponte.cpp`) con letture, scritture, OCL e reset insieme e la shell che si ferma quando vuole: le prove di P9 non la fermano
abbastanza a lungo da riempire le due battute aperte.
Con --guasti: i guasti di `test_guasti_cl.py` che valgono anche per questo ponte e quelli scritti qui, con il banco a caso e, se non basta, con le prove dirette.

Uso: python3 prove_ponte.py [--caso 28] [--seme 1]
     python3 prove_ponte.py --guasti [--parte K/N] [--solo TESTO]
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
FASE3 = os.path.join(QUI, '..', 'fase3')
sys.path.insert(0, os.path.join(FASE3, 'banco'))
import rtl  # noqa: E402
import rtl_cl  # noqa: E402
import test_cl  # noqa: E402
import test_guasti_cl  # noqa: E402

PONTE = os.path.join(os.environ.get('FNX4CL_RTL', os.path.join(QUI, 'rtl')), 'fnx4_cl.sv')      # another folder: cl-v4-exchange/run_faults.py
# the machine of phase 3 gets the ports and the parameters that the bridge connects, and leaves the exchange alone, like banco/macchina_finta.sv
PORTE = '''  output logic        tx_v, input logic tx_pronto,
  output logic [7:0]  tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]  tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic        rx_v,
  input  logic [15:0] rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]  rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic        cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic        cred_v, input logic [15:0] cred_lotto,
'''
ZITTE = "  assign {tx_v, tx_a, tx_lotto, tx_corsa, tx_k, tx_riga, tx_ultima, tx_d, cr_v, cr_a, cr_lotto} = '0;\n"
MISURE = ''.join(f', parameter int {x} = 0' for x in 'DP DT CP XF CN NLOT NAG NRAC NCON NRIGHE P LANE LF SC LPC'.split()) + ', parameter CAS_STYLE = ""'
RIT = int(re.search(r'localparam int RIT = (\d+);', open(PONTE).read())[1])
OGGI = {'w': {4096: 540, 8192: 1070}, 'r': {4096: 660, 8192: 1310}}      # cicli al più: CL.md §3 dice 527 e 648 per 4 KB
# quelli di oggi che nominano righe riscritte: qui sotto ci sono i loro gemelli
RISCRITTI = {'lettura: dato nella corsia sbagliata', 'lettura: riga della battuta dopo uguale', 'rlast una battuta prima', 'arready alto mentre aspetta rready',
             'errori: si spengono tutti', 'AxSIZE non guardato', 'burst non guardato in lettura',
             'corsia: indirizzo della corsia dopo', 'corsia parziale scritta', 'corsia a 0 scritta', 'battuta dopo presa durante le corsie',
             'scrittura: riga della battuta dopo uguale', 'finestra di 512 GiB', 'bit 0 mai acceso', 'OCL: versione letta come identità', "avvio dall'OCL bloccato solo durante le corsie", "avvio dall'OCL non bloccato"}
CORSO = 'wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP || write_ahead;'
NUOVI = {
    'lettura: dato nella corsia sbagliata': ('p_componi[p_va_corsia[RIT]*64 +: 64]', 'p_componi[p_corsia*64 +: 64]'),
    'lettura: riga della battuta dopo uguale': ("p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\n                if (aperte_n",
                                                "p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\n                if (aperte_n"),
    'scrittura: riga della battuta dopo uguale': ("p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\n                if (pcis_wvalid",
                                                  "p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\n                if (pcis_wvalid"),
    'AxSIZE non guardato': ("p_cattivo <= pcis_awburst != INCR || pcis_awsize != SIZE64; p_fuori <= pcis_awaddr[63:35] != 0;\n            p_dentro <= !(pcis_awburst != INCR || pcis_awsize != SIZE64 || ",
                            "p_cattivo <= pcis_awburst != INCR; p_fuori <= pcis_awaddr[63:35] != 0;\n            p_dentro <= !(pcis_awburst != INCR || "),
    'burst non guardato in lettura': ("p_cattivo <= pcis_arburst != INCR || pcis_arsize != SIZE64; p_fuori <= pcis_araddr[63:35] != 0;\n            p_dentro <= !(pcis_arburst != INCR || pcis_arsize != SIZE64 || ",
                                      "p_cattivo <= 1'b0; p_fuori <= pcis_araddr[63:35] != 0;\n            p_dentro <= !("),
    'corsia: indirizzo della corsia dopo': ("parola_c = {p_riga[28:0], p_corsia};", "parola_c = {p_riga[28:0], 3'(p_corsia + 1)};"),
    'corsia parziale scritta': ("w_corsia_va = p_dentro && p_piena[0];", "w_corsia_va = p_dentro && !p_vuota[0];"),
    'corsia a 0 scritta': ("w_corsia_va = p_dentro && p_piena[0];", "w_corsia_va = p_dentro && (p_piena[0] || p_vuota[0]);"),
    'battuta dopo presa durante le corsie': ("(p_finisce && !(p_dentro && p_piena[0] && o_req))", "(ps == P_WCORSIE && !p_ultima)"),
    'finestra di 512 GiB': ("addr[63:35] != 0", "addr[63:39] != 0", 4),
    'bit 0 mai acceso': ("!p_piena[0] && !p_vuota[0]) err_set[0] = 1'b1;", "!p_piena[0] && !p_vuota[0]) err_set[0] = 1'b0;"),
    'OCL: versione letta come identità': ('OCL_VERSIONE[5:0]: o_rdata <= VERSIONE;', 'OCL_VERSIONE[5:0]: o_rdata <= ID;'),
    'rlast una battuta prima': ('pcis_rlast = p_uscita == p_len;', 'pcis_rlast = p_uscita + 1 == p_len || p_len == 0;'),
    'arready alto mentre aspetta rready': ('pcis_arready = ps == P_LIBERO && !pcis_awvalid && !rst;', 'pcis_arready = (ps == P_LIBERO || p_rv) && !pcis_awvalid && !rst;'),
    'errori: si spengono tutti': ('aw_a == OCL_ERRORI[5:0]) err_spegni = w_d[4:0];', "aw_a == OCL_ERRORI[5:0]) err_spegni = 5'h1F;"),
    "avvio dall'OCL bloccato solo durante le corsie": (CORSO, 'wire p_scrittura_in_corso = ps == P_WCORSIE;'),
    "avvio dall'OCL non bloccato": (CORSO, "wire p_scrittura_in_corso = 1'b0;"),
    'lettura: risposta presa un ciclo prima': ('if (p_va[RIT]) p_componi[p_va_corsia[RIT]', 'if (p_va[RIT-1]) p_componi[p_va_corsia[RIT-1]'),
    'lettura: corsia fuori finestra non a zero': ("p_va_porta[RIT] ? h_rd : 64'b0", 'h_rd'),
    'lettura: battuta mandata prima che sia intera': ("if (p_va[RIT] && p_va_corsia[RIT] == 3'd7)", "if (p_va[RIT] && p_va_corsia[RIT] == 3'd6)"),
    'lettura: battuta in p_rbuf sovrascritta': ('if (p_composta && (!p_rv || r_presa))', 'if (p_composta)'),
    'lettura: tre battute aperte': ("aperte_n < 2'd2", "aperte_n < 2'd3", 2),
    'lettura: una battuta aperta alla volta': ("aperte_n < 2'd2", "aperte_n < 2'd1", 2),
    'lettura: la battuta dopo si apre un ciclo più tardi': ("if (aperte_n < 2'd2) begin p_chiede <= 1'b1; p_aperte <= aperte_n + 2'd1; end\n              end", 'end'),
    'lettura: la battuta che aspettava non parte': ("else if (!p_chiede && !p_tutte && aperte_n < 2'd2)", "else if (1'b0)"),
    'lettura: letture in viaggio al reset': ("p_va <= '0; p_composta <= 1'b0; p_rv <= 1'b0;", "p_composta <= 1'b0;"),
    'lettura: una battuta persa ogni tanto': ('if (r_presa) begin p_rv <= 1\'b0;', "if (r_presa || (o_req && p_uscita[3:0] == 5)) begin p_rv <= 1'b0;"),
    'OCL: una risposta persa ogni tanto': ('O_RISPOSTA: if (o_atteso[RIT])', "O_RISPOSTA: if (o_atteso[RIT] && !(p_composta && p_rv && p_uscita[1:0] == 3))"),
    'bloccato dopo certe letture': ('if (r_presa && pcis_rlast) ps', 'if (r_presa && pcis_rlast && !(o_req && p_len == 2)) ps'),
    'OCL: risposta un ciclo prima': ('O_RISPOSTA: if (o_atteso[RIT])', 'O_RISPOSTA: if (o_atteso[RIT-1])'),
    'OCL: risposta senza aspettare': ('O_RISPOSTA: if (o_atteso[RIT])', "O_RISPOSTA: if (1'b1)"),
}


def macchina_lenta(cartella):
    """la macchina di oggi con 2 registri sulla porta all'andata e RIT - 3 al ritorno: porte e gerarchia uguali, dentro vede i segnali v_*."""
    t = open(os.path.join(rtl.RTL, 'fnx_macchina.sv')).read()
    i = t.index('\n);\n', t.index('\nmodule fnx_macchina #(')) + 4
    corpo = re.sub(r'(?<!\.)\bh_(req|we|addr|wd|ack|rd)\b', r'v_\1', t[i:])
    testa = t[:i]
    assert testa.count('parameter int NPREP = 4') == 1 and testa.count('  output logic        o_corre,') == 1
    testa = testa.replace('parameter int NPREP = 4', 'parameter int NPREP = 4' + MISURE).replace('  output logic        o_corre,', PORTE + '  output logic        o_corre,')
    fuori = os.path.join(cartella, 'fnx_macchina.sv')
    with open(fuori, 'w') as f:
        f.write(testa + ZITTE + f"""
  logic [97:0] v_a [1:2];
  logic [64:0] v_r [1:{RIT - 3}];
  logic        v_req, v_we, v_ack;
  logic [31:0] v_addr;
  logic [63:0] v_wd, v_rd;
  assign {{v_req, v_we, v_addr, v_wd}} = v_a[2];
  assign {{h_ack, h_rd}} = v_r[{RIT - 3}];
  always_ff @(posedge clk) begin
    v_a[1] <= {{h_req && !rst, h_we, h_addr, h_wd}};
    v_a[2] <= {{v_a[1][97] && !rst, v_a[1][96:0]}};
    v_r[1] <= {{v_ack, v_rd}};
    for (int d = 2; d <= {RIT - 3}; d++) v_r[d] <= v_r[d-1];
  end
""" + corpo)
    return fuori


def usa(cartella, guasto=None):
    testo = open(PONTE).read()
    if guasto:
        n = testo.count(guasto[0])
        assert n == (guasto[2] if len(guasto) > 2 else 1), f'guasto non applicabile: «{guasto[0]}» c\'è {n} volte'
        testo = testo.replace(*guasto[:2])
    ponte = os.path.join(cartella, 'fnx4_cl.sv')
    with open(ponte, 'w') as f:
        f.write(testo)
    rtl_cl.SORGENTI_RTL = [x for x in rtl.SORGENTI_RTL if not x.endswith('/fnx_macchina.sv')] + [macchina_lenta(cartella), ponte]
    rtl_cl._LIBRERIE.clear()


def tempi():
    m = test_cl.macchina()
    p, a, out = test_cl.Porta(m), test_cl.byte(test_cl.ind(0, 2, 0)), []
    for verso, fai in (('w', lambda n: p.dma_w(a, bytes(n), intero=True)), ('r', lambda n: p.dma_r(a, n, intero=True))):
        for n, al_piu in OGGI[verso].items():
            c0 = m.so.br_cicli_f(0)
            fai(n)
            c = m.so.br_cicli_f(0) - c0
            assert c <= al_piu, f'{verso} {n} B: {c} cicli, al più {al_piu}'
            out.append(f'{verso} {n} B {c} cicli')
    return ', '.join(out)


def a_caso(cartella, semi, cicli):
    """il ponte che sta in `cartella` con la macchina finta e tutto a caso (banco_ponte.cpp)."""
    dove = os.path.join(cartella, 'a_caso')
    r = subprocess.run(['verilator', '--cc', '--exe', '--build', '-j', '2', '--Mdir', dove, '--top-module', 'fnx_cl', '-GNX=1', '-GNY=1', '-Wno-fatal', '--x-assign', 'unique',
                        '--x-initial', 'unique', os.path.join(QUI, 'banco', 'macchina_finta.sv'), os.path.join(cartella, 'fnx4_cl.sv'), os.path.join(QUI, 'banco', 'banco_ponte.cpp')],
                       capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(f'il banco a caso non compila:\n{r.stderr[-3000:]}')
    conti = []
    for s in semi:
        r = subprocess.run([os.path.join(dove, 'Vfnx_cl'), str(s), str(cicli)], capture_output=True, text=True)
        assert r.returncode == 0, f'a caso, seme {s}: {r.stdout.strip() or r.returncode}'
        conti.append([int(x) for x in re.findall(r'\d+', r.stdout)])
    return [sum(x) for x in zip(*conti)]


def guasti(parte, solo):
    k, n = (int(x) for x in parte.split('/'))
    tutti = {**{x: g[1:] for x, g in test_guasti_cl.GUASTI.items() if g[0] == 'fnx_cl.sv' and x not in RISCRITTI}, **NUOVI}
    male, t0 = 0, time.time()
    scelti = [x for x in tutti.items() if solo in x[0]][k::n]
    for nome, g in [('senza guasti', None), *scelti]:
        with tempfile.TemporaryDirectory(prefix='guasto-ponte-') as d:
            rtl_cl.CARTELLA = os.path.join(d, 'costruito')
            usa(d, g)
            t, preso = time.time(), ''
            try:
                a_caso(d, range(1, 4), 2000000)
                for p in test_cl.PROVE:
                    p()
                tempi()
            except (rtl.DifferenzaRTL, AssertionError) as e:
                preso = f'{type(e).__name__}: {str(e)[:140]}'
        bene = bool(preso) == bool(g)
        male += not bene
        print(f'{"bene" if bene else "MALE"} {time.time() - t:4.0f} s  {nome}: {preso or "nessun errore"}', flush=True)
    print(f'{len(scelti)} guasti, {male} righe non a posto, {time.time() - t0:.0f} s')
    return male


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--caso', type=int, default=28)
    a.add_argument('--seme', type=int, default=1)
    a.add_argument('--guasti', action='store_true')
    a.add_argument('--parte', default='0/1')
    a.add_argument('--solo', default='')
    a = a.parse_args()
    if a.guasti:
        sys.exit(bool(guasti(a.parte, a.solo)))
    with tempfile.TemporaryDirectory(prefix='ponte-') as d:
        rtl_cl.CARTELLA = os.path.join(d, 'costruito')
        usa(d)
        print('a caso: {} letture ({} battute), {} scritture, {} accessi OCL, {} reset, tutto giusto'.format(*a_caso(d, range(1, 9), 10000000)), flush=True)
        for p in test_cl.PROVE:
            p()
        print(f'{len(test_cl.PROVE)} prove dirette passate; {tempi()}', flush=True)
        sys.exit(bool(a.caso and test_cl.caso(a.caso, a.seme)))

"""I due pezzi di logica riscritti ad albero nel core v4 fanno quello che facevano le catene di prima: dimostrato da Yosys (SAT) per tutti
gli ingressi, non provato a caso. Il testo nuovo si prende dal RTL, quello di prima è qui sotto.

  scegli (fnx4_consegna.sv)  il primo lotto candidato dopo l'ultimo servito, girando
  a_cd   (fnx4_raccolta.sv)  la parola del core scritto nella corsia, 0 se il core non c'è

Uso: python3 equivalenze.py
"""
import os
import re
import subprocess
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
RTL = os.path.join(QUI, '..', 'core-v4', 'rtl')
YOSYS = os.environ.get('FNX_YOSYS', '/home/claude/strumenti/venv-yosys/bin/yowasp-yosys')


def dimostra(sv, *par):
    """un modulo `m` con le uscite a (di prima) e b (nuova): True se sono uguali sempre."""
    with tempfile.TemporaryDirectory() as t:
        with open(os.path.join(t, 'm.sv'), 'w') as f:
            f.write(sv)
        r = subprocess.run([YOSYS, '-Q', '-T', '-p', f'read_slang --threads 1 --top m {" ".join(par)} m.sv; proc; flatten; opt; memory; opt; '
                            'sat -verify -prove-asserts -prove diverso 0 m'], cwd=t, capture_output=True, text=True)
        assert ('SUCCESS!' in r.stdout) != ('FAIL!' in r.stdout), r.stdout[-1500:] + r.stderr[-1500:]
        return 'SUCCESS!' in r.stdout


def scegli(guasto=('', '')):
    testo = open(os.path.join(RTL, 'fnx4_consegna.sv')).read()
    nuova = re.search(r'  function automatic logic \[LB:0\] primo.*endfunction\n', testo, re.S)[0]
    assert guasto[0] in nuova
    return f'''module m #(parameter int NLOT = 64, parameter int LB = $clog2(NLOT)) (input logic [NLOT-1:0] c, input logic [LB-1:0] u, output logic diverso);
{nuova.replace(*guasto) if guasto[0] else nuova}
  function automatic logic [LB:0] prima(input logic [NLOT-1:0] c, input logic [LB-1:0] ultimo);
    prima = '0;
    for (int i = NLOT - 1; i >= 0; i--) if (c[i]) prima = {{1'b1, LB'(i)}};
    for (int i = NLOT - 1; i >= 0; i--) if (c[i] && i > 32'(ultimo)) prima = {{1'b1, LB'(i)}};
  endfunction
  assign diverso = scegli(c, oltre(u)) != prima(c, u);
endmodule
'''


def a_cd(guasto=('', ''), gruppi=False):
    testo = open(os.path.join(RTL, 'fnx4_raccolta.sv')).read()
    # con DT = 1 una scelta sola; con DT >= 2 (`gruppi`) prima fra i 16 core di ogni gruppo e un ciclo dopo fra i gruppi: qui senza i registri, che sono provati ciclo per ciclo
    pezzo = lambda r: re.sub(r'passo\[[^]]*\]', 'p', re.search(r, testo)[1].replace('18*i + ', '')).replace('testa[DT-1]', 'testa[1]').replace('[i]', '')
    if gruppi:
        assert testo.count("assign vicini[n] = '0;") == 1 and testo.count('valore[i] |= scelto[g][i];') == 1
        nuova = f"""'0;
    for (int g = 0; g < NG; g++) begin
      logic [15:0] vicini [1 << GB];
      logic [GB-1:0] da;
      for (int n = 0; n < 1 << GB; n++) if ((g << GB) + n < N) vicini[n] = {pezzo(r'g_core assign vicini.n. = (.*?);')}; else vicini[n] = '0;
      da = {pezzo(r'da.i. <= (.*?);')};
      if ({pezzo(r'suo.i. <= (.*?);')}) b |= {pezzo(r'del_gruppo.i. <= (.*?);')};
    end
    b = b"""
    else:
        nuova = pezzo(r'always_comb for .int i = 0; i < CN; i...\n +valore.i. = (.*);')
    assert testo.count('a_cd[i] <= valore[i];') == 1 and guasto[0] in nuova, nuova
    return f'''module m #(parameter int N = 64) (input logic [N*16-1:0] w, input logic [11:0] corsie, output logic diverso);
  localparam int NB = N > 1 ? $clog2(N) : 1, DT = 1, GB = 4, NG = (N + 15) >> 4;
  typedef struct packed {{ logic [11:0] corsie; }} p_t;
  wire p_t p = corsie;
  logic [15:0] testa [1:1][N];
  logic [15:0] a, b;
  always_comb begin
    for (int n = 0; n < N; n++) testa[1][n] = w[16*n +: 16];
    a = '0;
    for (int n = 0; n < N; n++) if (p.corsie[1 +: 11] == 11'(n)) a = testa[1][n];
    b = {nuova.replace(*guasto) if guasto[0] else nuova};
  end
  assign diverso = a != b;
endmodule
'''


if __name__ == '__main__':
    for n in (64, 16, 5):
        assert dimostra(scegli(), f'-GNLOT={n}'), f'scegli, {n} lotti: diversa'
    for n in (64, 9, 6, 1):
        assert dimostra(a_cd(), f'-GN={n}') and dimostra(a_cd(gruppi=True), f'-GN={n}'), f'a_cd, {n} core: diversa'
    # e la dimostrazione sa dire di no
    assert not dimostra(scegli(('i > 32', 'i >= 32'))) and not dimostra(scegli(('p[LB] ? p : q', 'q')))
    assert not dimostra(a_cd(('[1 +: NB]', '[0 +: NB]')))
    assert not dimostra(a_cd(("== (11-GB)'(g)", "!= (11-GB)'(g)"), True)) and not dimostra(a_cd(('+ n];', '];'), True))
    print('equivalenze: scegli (64, 16, 5 lotti) e a_cd (64, 9, 6, 1 core) uguali a prima per tutti gli ingressi; 5 guasti presi')

#!/usr/bin/env python3
"""The graft of clock-250/rtl into the real files, ready and tried in a copy (stages_copy.py --rtl uses these same changes), NOT done: it waits for the one of the lane.

   graft.py TREE     TREE: a copy of the repository, or, the day of the graft, the working copy itself. Puts the new files at the place of the real ones, and with them what looks
                     for their exact lines: for every fault of today whose line is gone, the same fault on the line that does that work now. No fault goes away."""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PLACE = {'fnx4_raccolta.sv': 'core-v4/rtl', 'fnx4_consegna.sv': 'core-v4/rtl', 'fnx_nodo.sv': 'fase3/rtl'}     # the bridge is written by fai_ponte.py

WHEN = "atterra ? !atterra_fine && ta >= q[i].d[15:0] : ta > q[i].d[15:0]"
LISTS = {                                                            # file: [(text of today, new text)], each text once
    'core-v4/guasti4.py': [
        ('(R, "ta > p_quando", "ta >= p_quando")', f'(R, "{WHEN}", "atterra ? !atterra_fine && 17\'(ta) + 17\'d1 >= 17\'(q[i].d[15:0]) : ta >= q[i].d[15:0]")'),
        ('(R, "(rel == 0 && ta > p_quando)", "rel == 0")', '(R, "(rel_n == 0 && (parte ? oltre[1] : oltre[0]))", "rel_n == 0")'),
        ('(R, "fr <= \'0; riga <= \'0; tx_v", "fr <= \'0; tx_v")', '(R, "h1_v <= 1\'b0; h2_v <= 1\'b0; tx_v", "h1_v <= 1\'b0; tx_v")'),
        ('(R, "a_cp[i] <= p.corsie[18*i + 13 +: 5]", "a_cp[i] <= p.corsie[18*i + 13 +: 5] ^ 5\'d1")', '(R, "+: 5] == 5\'(w) && !p_doppia[i]", "+: 5] == (5\'(w) ^ 5\'d1) && !p_doppia[i]")'),
        ('(R, "inizio[a_lotto] + HB\'(a_riga)", "inizio[a_lotto]")', '(R, "b_ind <= a_inizio + HB\'(a_riga)", "b_ind <= a_inizio")'),
        ('(R, "a_giro ? 2\'d0 : copia[a_lotto] + 2\'d1;\\n      inizio[a_lotto] <= a_giro ?", "2\'d0;\\n      inizio[a_lotto] <= 1\'b1 ?")', '(R, "wire a_giro = {1\'b0, a_copia} + 3\'d1 == q_max", "wire a_giro = 1\'b1")'),
        ('(R, "tx_corsa <= ft[LB+HB+32 +: 16]", "tx_corsa <= corsa + 16\'d1")', '(R, "tx_corsa <= h2_corsa", "tx_corsa <= corsa + 16\'d1")'),
        ('(R, "riga <= ultima_r ? \'0 : riga + 1\'b1", "riga <= riga + 1\'b1")', '(R, "riga <= \'0; m_ra <=", "m_ra <=")'),
        ('(R, "pw[i*64 +: 64] <= tr[ir_n];", "pw[i*64 +: 64] <= tr[RB\'(ir_n[10:0])];")', '(R, "pw[i*64 +: 64] <= tr[ia];", "pw[i*64 +: 64] <= tr[RB\'(ia[10:0])];")'),
        ('(R, "rel <= rel + (atterra_fine ? 3\'sd1 : 3\'sd0) - ((parte && finale) ? 3\'sd1 : 3\'sd0);",', '(R, "rel_n = rel + (atterra_fine ? 3\'sd1 : 3\'sd0) - ((parte && finale) ? 3\'sd1 : 3\'sd0);",'),
        ('"rel <= atterra_fine ? rel + 3\'sd1 : rel - ((parte && finale) ? 3\'sd1 : 3\'sd0);"', '"rel_n = atterra_fine ? rel + 3\'sd1 : rel - ((parte && finale) ? 3\'sd1 : 3\'sd0);"'),
        ('(R, "p_quando = pu[15:0]", "p_quando = {4\'b0, pu[11:0]}")', f'(R, "{WHEN}", "{WHEN}".replace("q[i].d[15:0]", "{{4\'b0, q[i].d[11:0]}}"))'),
        ('(K, "cr_v <= cc[LB]", "cr_v <= 1\'b0")', '(K, "cr_v <= cs_v;", "cr_v <= 1\'b0;")'),
        ('(K, "else if (!cr_v || cr_pronto) begin", "else begin")', '(K, "if (!cr_v || cr_pronto) begin", "begin")'),
        ('(K, "cr_lotto <= d_capo[cc[LB-1:0]][23:8]", "cr_lotto <= d_capo[cc[LB-1:0]][23:8] ^ 16\'d1")', '(K, "cr_lotto <= d_capo[cs_l][23:8]", "cr_lotto <= d_capo[cs_l][23:8] ^ 16\'d1")'),
        ('(K, "if (rst) begin quanti[i] <= \'0; chiuso[i] <= 1\'b0; end", "if (rst) chiuso[i] <= 1\'b0;")', '(K, "if (rst) begin quanti[i] <= \'0; ce[i] <= 1\'b0; chiuso[i] <= 1\'b0; end", "if (rst) chiuso[i] <= 1\'b0;")')],
    'cl-v4-exchange/run_faults.py': [
        ("'OCL_RST_CORE: rst_core <= w_d[0];', 'OCL_RST_CORE: rst_core <= |w_d;'", "'OCL_RST_CORE[5:0]: rst_core <= w_d[0];', 'OCL_RST_CORE[5:0]: rst_core <= |w_d;'"),
        ("'OCL_RST_CORE: rst_core <= w_d[0];', \"OCL_RST_CORE: if", "'OCL_RST_CORE[5:0]: rst_core <= w_d[0];', \"OCL_RST_CORE[5:0]: if"),
        ("'&& aw_a == OCL_RST_CORE && w_d[0];', '&& aw_a == OCL_RST_CORE;'", "'&& aw_a == OCL_RST_CORE[5:0] && w_d[0];', '&& aw_a == OCL_RST_CORE[5:0];'"),
        ("'OCL_RST_CORE: rst_core <= w_d[0];', \"OCL_RST_CORE: begin", "'OCL_RST_CORE[5:0]: rst_core <= w_d[0];', \"OCL_RST_CORE[5:0]: begin")],
    'core-v4-shell/fai_ponte.py': [
        ("import os\nimport sys\n", "import os\nimport sys\n\nsys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'clock-250'))\nimport make_bridge  # noqa: E402  (i percorsi più corti)\n"),
        ("        t = t.replace(vecchio, nuovo)\n    return t\n", "        t = t.replace(vecchio, nuovo)\n    return make_bridge.shorter(t)\n")],
    'core-v4-shell/prove_ponte.py': [
        ("             'errori: si spengono tutti',", "             'errori: si spengono tutti', 'corsia: indirizzo della corsia dopo', 'corsia parziale scritta', 'corsia a 0 scritta', 'battuta dopo presa durante le corsie',\n"
         "             'scrittura: riga della battuta dopo uguale', 'finestra di 512 GiB', 'bit 0 mai acceso', 'OCL: versione letta come identità',"),
        ("""    'lettura: riga della battuta dopo uguale': ("p_riga <= p_riga + 1; p_battuta <= p_battuta + 1;\\n                if (aperte_n", "p_battuta <= p_battuta + 1;\\n                if (aperte_n"),\n""",
         """    'lettura: riga della battuta dopo uguale': ("p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\\n                if (aperte_n",
                                                "p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\\n                if (aperte_n"),
    'scrittura: riga della battuta dopo uguale': ("p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\\n                if (pcis_wvalid",
                                                  "p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;\\n                if (pcis_wvalid"),
    'corsia: indirizzo della corsia dopo': ("parola_c = {p_riga[28:0], p_corsia};", "parola_c = {p_riga[28:0], 3'(p_corsia + 1)};"),
    'corsia parziale scritta': ("w_corsia_va = p_dentro && p_piena[0];", "w_corsia_va = p_dentro && !p_vuota[0];"),
    'corsia a 0 scritta': ("w_corsia_va = p_dentro && p_piena[0];", "w_corsia_va = p_dentro && (p_piena[0] || p_vuota[0]);"),
    'battuta dopo presa durante le corsie': ("(p_finisce && !(p_dentro && p_piena[0] && o_req))", "(ps == P_WCORSIE && !p_ultima)"),
    'finestra di 512 GiB': ("addr[63:35] != 0", "addr[63:39] != 0", 4),
    'bit 0 mai acceso': ("!p_piena[0] && !p_vuota[0]) err_set[0] = 1'b1;", "!p_piena[0] && !p_vuota[0]) err_set[0] = 1'b0;"),
    'OCL: versione letta come identità': ('OCL_VERSIONE[5:0]: o_rdata <= VERSIONE;', 'OCL_VERSIONE[5:0]: o_rdata <= ID;'),
"""),
        ("""('aw_a == OCL_ERRORI) err_spegni = w_d[4:0];', "aw_a == OCL_ERRORI) err_spegni = 5'h1F;")""", """('aw_a == OCL_ERRORI[5:0]) err_spegni = w_d[4:0];', "aw_a == OCL_ERRORI[5:0]) err_spegni = 5'h1F;")""")],
    'core-v4-shell/equivalenze.py': [
        ("  assign diverso = scegli(c, u) != prima(c, u);", "  assign diverso = scegli(c, oltre(u)) != prima(c, u);"),
        ("""    nuova = re.search(r'a_cd\\[i\\] <= (.*);', testo)[1].replace('18*i + ', '')
    assert testo.count('a_cd[i] <=') == 1 and guasto[0] in nuova
""", """    # con DT = 1 una scelta sola; con DT >= 2 (`gruppi`) prima fra i 16 core di ogni gruppo e un ciclo dopo fra i gruppi: qui senza i registri, che sono provati ciclo per ciclo
    pezzo = lambda r: re.sub(r'passo\\[[^]]*\\]', 'p', re.search(r, testo)[1].replace('18*i + ', '')).replace('testa[DT-1]', 'testa[1]').replace('[i]', '')
    if gruppi:
        assert testo.count("assign vicini[n] = '0;") == 1 and testo.count('valore[i] |= scelto[g][i];') == 1
        nuova = f\"\"\"'0;
    for (int g = 0; g < NG; g++) begin
      logic [15:0] vicini [1 << GB];
      logic [GB-1:0] da;
      for (int n = 0; n < 1 << GB; n++) if ((g << GB) + n < N) vicini[n] = {pezzo(r'g_core assign vicini.n. = (.*?);')}; else vicini[n] = '0;
      da = {pezzo(r'da.i. <= (.*?);')};
      if ({pezzo(r'suo.i. <= (.*?);')}) b |= {pezzo(r'del_gruppo.i. <= (.*?);')};
    end
    b = b\"\"\"
    else:
        nuova = pezzo(r'always_comb for .int i = 0; i < CN; i...\\n +valore.i. = (.*);')
    assert testo.count('a_cd[i] <= valore[i];') == 1 and guasto[0] in nuova, nuova
"""),
        ("def a_cd(guasto=('', '')):", "def a_cd(guasto=('', ''), gruppi=False):"),
        ("  localparam int NB = N > 1 ? $clog2(N) : 1, DT = 1;", "  localparam int NB = N > 1 ? $clog2(N) : 1, DT = 1, GB = 4, NG = (N + 15) >> 4;"),
        ("        assert dimostra(a_cd(), f'-GN={n}'), f'a_cd, {n} core: diversa'\n", "        assert dimostra(a_cd(), f'-GN={n}') and dimostra(a_cd(gruppi=True), f'-GN={n}'), f'a_cd, {n} core: diversa'\n"),
        ("    print('equivalenze:", "    assert not dimostra(a_cd((\"== (11-GB)'(g)\", \"!= (11-GB)'(g)\"), True)) and not dimostra(a_cd(('+ n];', '];'), True))\n    print('equivalenze:"),
        ("uguali a prima per tutti gli ingressi; 3 guasti presi", "uguali a prima per tutti gli ingressi; 5 guasti presi")],
}


def graft(lab, lists=True):
    for f, place in PLACE.items():
        shutil.copy(os.path.join(HERE, 'rtl', f), os.path.join(lab, place, f))
    for name, changes in LISTS.items():
        path = os.path.join(lab, name)
        with open(path, encoding='utf-8') as f:
            text = f.read()
        for old, new in changes:
            if text.count(old) != 1:
                raise SystemExit(f'{name}: this text is there {text.count(old)} times, not once: {old}')
            text = text.replace(old, new)
        with open(path, 'w', encoding='utf-8') as f:
            f.write(text)
    subprocess.run([sys.executable, os.path.join(lab, 'core-v4-shell', 'fai_ponte.py')], check=True, stdout=subprocess.DEVNULL)
    subprocess.run([sys.executable, os.path.join(lab, 'cl-v4-exchange', 'make_rtl.py')], check=True, stdout=subprocess.DEVNULL)


if __name__ == '__main__':
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    graft(os.path.join(os.path.abspath(sys.argv[1]), 'lab', 'rtl-fpga'))
    print('the new files are in place, with the faults that look for their lines')

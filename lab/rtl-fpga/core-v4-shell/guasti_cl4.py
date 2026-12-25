"""FERMA dal 24/12/2026: la CL non ha più l'anello, ha lo scambio fra FPGA. I guasti di oggi sono in lab/rtl-fpga/cl-v4-exchange/run_faults.py,
compresi quelli della porta dell'host in fnx4_macchina.sv, che prima erano solo qui. Il testo resta per la storia della sintesi del 24/12.

Guasti messi apposta nell'adattatore, nell'anello e nei registri della porta dell'host (HR = 1 in fnx4_macchina.sv): le prove rapide di `prove_cl4.py` se ne devono accorgere.

Per ogni guasto: una copia di `rtl/` con un testo cambiato (deve esserci una volta sola), le librerie costruite da lì in una
cartella a parte, e `prove_cl4.py --rapide`. Senza guasti le stesse prove passano (prima riga). Gli altri guasti del core v4 sono
in `core-v4/guasti4.py`, quelli del ponte in `prove_ponte.py --guasti`.

Uso: python3 guasti_cl4.py [--processi 4] [--solo TESTO]
"""
import sys
sys.exit('guasti_cl4.py is no longer run: the CL has the exchange, not the test ring. Run lab/rtl-fpga/cl-v4-exchange/run_faults.py')

import argparse  # noqa: E402
import multiprocessing
import os
import shutil
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
A, P, M = 'fnx4_anello.sv', 'fnx4_per_cl.sv', 'fnx4_macchina.sv'
GUASTI = {
    'righe: la fila non ferma mai la macchina': (A, 'tx_pronto <= dentro < SOGLIA;', "tx_pronto <= 1'b1;"),
    'righe: la fila ferma tardi': (A, 'tx_pronto <= dentro < SOGLIA;', 'tx_pronto <= dentro < SOGLIA + 3;'),
    'righe: prese anche se non pronto': (A, 'e_v <= tx_v && tx_pronto;', 'e_v <= tx_v;'),
    'righe: una persa quando la fila si riempie': (A, 'if (e_v) fw <= fw', 'if (e_v && tx_pronto) fw <= fw'),
    'righe: numero di riga': (A, 'tx_ultima, tx_riga,', "tx_ultima, tx_riga ^ 8'd1,"),
    'righe: numero di corsa': (A, 'tx_k, tx_corsa,', "tx_k, tx_corsa + 16'd1,"),
    'righe: Vcycle': (A, 'tx_riga, tx_k,', "tx_riga, tx_k + 1,"),
    'righe: lotto': (A, 'tx_corsa, tx_lotto, tx_d}', "tx_corsa, tx_lotto ^ 16'd1, tx_d}"),
    'righe: un bit dei dati': (A, 'tx_lotto, tx_d}', "tx_lotto, tx_d ^ 512'd1}"),
    'righe: quelle per l\'host arrivano alla macchina': (A, 'rx_v = u_v && !u_host', 'rx_v = u_v'),
    'freno mai usato': (A, 'attesa <= togli ? freno :', "attesa <= togli ? 16'd0 :"),
    'piena non azzerata al reset': (A, "tx_pronto <= 1'b0; piena <= 1'b0;", "tx_pronto <= 1'b0;"),
    'piena sempre accesa': (A, 'if (tx_v && !tx_pronto) piena', 'if (tx_v) piena'),
    'piena mai accesa': (A, "piena <= 1'b1;", "piena <= 1'b0;"),
    'crediti: quelli dell\'host mai resi': (A, 'cred_v <= host_fine || gw != gr;', 'cred_v <= gw != gr;'),
    'crediti: quelli dell\'host a ogni riga': (A, 'u_v && u_host && rx_ultima;', 'u_v && u_host;'),
    'crediti: numero sbagliato per l\'host': (A, 'host_fine ? rx_lotto :', "host_fine ? rx_lotto ^ 16'd1 :"),
    'crediti: quelli per l\'host tornano alla macchina': (A, " && cr_a != 8'd255;", ';'),
    'crediti: uno perso quando passa l\'host': (A, 'if (!host_fine && gw != gr) gr', 'if (gw != gr) gr'),
    'crediti: numero sbagliato': (A, 'c_d <= cr_lotto;', "c_d <= cr_lotto ^ 16'd1;"),
    'crediti: la fila non ferma mai la macchina': (A, 'cr_pronto <= g_dentro < SOGLIA;', "cr_pronto <= 1'b1;"),
    'crediti: presi anche se non pronto': (A, 'c_v <= cr_v && cr_pronto &&', 'c_v <= cr_v &&'),
    'conto delle righe per l\'host': (A, 'if (u_v && u_host) n_host', 'if (u_v) n_host'),
    'maschera delle memorie al contrario': (P, '.SENZA_MEM(~MEM_MASK)', '.SENZA_MEM(MEM_MASK)'),
    'zona dell\'anello': (P, "4'hE", "4'hF"),
    'freno scritto in corsa': (P, ' && o_stato == 0) freno', ') freno'),
    'freno scritto a ogni registro della zona': (P, ' && n_addr[27:0] == 0;', ';'),
    'letture dell\'anello': (P, "m_rd | {32'b0, q_reg[3]}", 'm_rd'),
    'letture dell\'anello un ciclo prima': (P, 'q_reg[3]}', 'q_reg[2]}'),
    'letture dell\'anello anche per gli altri': (P, "if (!z_leggi) q_reg[0] <= '0;", ''),
    'freno guardato un ciclo prima della macchina': (P, 'z_scrivi && o_stato == 0) freno <= z_wd', 'y_scrivi && o_stato == 0) freno <= y_wd'),
    'porta senza i registri della macchina': (P, '.HR(1)', '.HR(0)'),
    'porta: comando al core di dopo': (M, "d_core <= rst ? '0 : va_core;", "d_core <= rst ? '0 : {va_core[N-2:0], va_core[N-1]};"),
    'porta: rispondono tutti i core': (M, "r_rd <= r_letto ? k_rd : '0;", 'r_rd <= k_rd;'),
    'porta: risposta del core presa un ciclo prima': (M, 'r_letto <= r_req;', 'r_letto <= d_core[n];'),
    'porta: registri letti un ciclo prima': (M, 'b_reg <= a_reg;', "b_reg <= q_macch ? q_reg : '0;"),
    'porta: registri letti anche con un core': (M, "a_reg <= q_macch ? q_reg : '0;", 'a_reg <= q_reg;'),
    'porta: avvio un ciclo prima del suo dato': (M, 'r_avvio <= d_avvio && !rst;', 'r_avvio <= va_avvio && !rst;'),
    'reset: richiesta del ciclo prima': (P, 'v_req = n_req && !rst;', 'v_req = n_req;'),
    'reset: un ciclo dopo ancora': (P, 'm_rst <= rst;', 'm_rst0 <= rst; m_rst <= m_rst0;', '  (* keep = "true" *) logic m_rst;', '  logic m_rst, m_rst0;'),
    'reset: n_req non lo guarda': (P, 'n_req <= h_req && !rst;', 'n_req <= h_req;'),
    'reset: errori dei core subito dopo': (M, 'r_rst == 0 ? e_tutti', "1'b1 ? e_tutti"),
    'porta: una riga di core muta': (M, 'for (int y = 0; y < NY; y++) somma', 'for (int y = 1; y < NY; y++) somma'),
    'un registro in meno verso i core': (P, '.DP(DP)', '.DP(DP - 1)'),
    'un registro in più nella raccolta': (P, '.DT(DT)', '.DT(DT + 1)'),
}

# Cambi che nessuna prova può vedere, perché non cambiano niente: il reset sui registri d_* e r_* di fnx4_macchina.sv (con `m_rst` acceso
# `v_req` è già 0 da due cicli), e su attivo_d, prep_inizio_d e av_d di fnx4_passo.sv (i registri da cui nascono si azzerano nello stesso
# ciclo: la copia si spegne un ciclo dopo, a macchina già ferma).


def prova(x):
    nome, guasto = x
    t0, tmp = time.time(), tempfile.mkdtemp(prefix='guasto-cl4-')
    try:
        rtl = shutil.copytree(os.path.join(QUI, 'rtl'), os.path.join(tmp, 'rtl'))
        if guasto:
            f, *cambi = guasto
            testo = open(os.path.join(rtl if f != M else os.path.join(QUI, '..', 'core-v4', 'rtl'), f)).read()
            for vero, falso in zip(cambi[::2], cambi[1::2]):
                if testo.count(vero) != 1:
                    return nome, f'ERRORE DELLA LISTA: «{vero}» c\'è {testo.count(vero)} volte in {f}', 0
                testo = testo.replace(vero, falso)
            with open(os.path.join(rtl, f), 'w') as g:
                g.write(testo)
        r = subprocess.run([sys.executable, os.path.join(QUI, 'prove_cl4.py'), '--rapide', '--processi', '1'], capture_output=True, text=True,
                           env=dict(os.environ, FNX4CL_RTL=rtl, FNX4CL_CARTELLA=os.path.join(tmp, 'costruito')))
        righe = [z for z in r.stdout.splitlines() if z.startswith('ERRORE')]
        if r.returncode and (not righe or 'RuntimeError' in righe[0]):
            return nome, f'ERRORE DELLA LISTA: non compila: {(r.stdout + r.stderr)[-1500:]}', 0
        return nome, righe[0][:170] if righe else '', time.time() - t0
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    a = argparse.ArgumentParser()
    a.add_argument('--processi', type=int, default=4)
    a.add_argument('--solo', default='')
    a = a.parse_args()
    t0, male = time.time(), 0
    lavori = [('senza guasti', None)] + [x for x in GUASTI.items() if a.solo in x[0]]
    with multiprocessing.get_context('fork').Pool(a.processi) as pool:
        for nome, preso, s in pool.imap(prova, lavori):
            bene = not preso if nome == 'senza guasti' else bool(preso) and not preso.startswith('ERRORE DELLA LISTA')
            male += not bene
            print(f'{"bene" if bene else "MALE"} {s:4.0f} s  {nome}: {preso or "nessun errore"}', flush=True)
    print(f'{len(lavori) - 1} guasti, {male} righe non a posto, {time.time() - t0:.0f} s')
    sys.exit(bool(male))

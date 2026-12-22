"""Guasti messi apposta nella CL (fnx_cl.sv), nel programma dell'host (fnx_host.c) e nel top F2 (fase 3, P9 §4).

Per ogni guasto: una copia dei sorgenti con una sola stringa cambiata, la libreria ricostruita, le prove di
`test_cl.py` (tutte le prove dirette e `--programmi` programmi a caso). Il guasto è preso solo se una prova lo vede:
una differenza col modello (DifferenzaRTL) o una prova fallita (AssertionError). Un altro errore ferma tutto. Prima,
le stesse prove senza guasti devono passare. Il guasto del top F2 si prova con il lint (lint_f2.sh su una copia).

Uso: python test_guasti_cl.py [--programmi 6] [--solo TESTO] [--parte K/N]
"""
import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import rtl  # noqa: E402
import rtl_cl  # noqa: E402
import test_cl  # noqa: E402

C, H = 'fnx_cl.sv', 'fnx_host.c'

GUASTI = {
    # ponte PCIS, scritture
    'corsia: dato della corsia vicina': (C, "p_wd = p_dati[p_corsia*64 +: 64];", "p_wd = p_dati[(p_corsia ^ 3'd1)*64 +: 64];"),
    'corsia: indirizzo della corsia dopo': (C, "wire [60:0] parola_c = {p_riga, p_corsia};",
                                            "wire [60:0] parola_c = {p_riga, 3'(p_corsia + 1)};"),
    'corsia parziale scritta': (C, "wire        w_corsia_va = !(p_cattivo || fuori_c || strb_c != 8'hFF);",
                                "wire        w_corsia_va = !(p_cattivo || fuori_c || strb_c == 8'h00);"),
    'corsia a 0 scritta': (C, "wire        w_corsia_va = !(p_cattivo || fuori_c || strb_c != 8'hFF);",
                           "wire        w_corsia_va = !(p_cattivo || fuori_c || (strb_c != 8'hFF && strb_c != 8'h00));"),
    'battuta dopo presa durante le corsie': (C, "(w_ultima_corsia && w_corsia_fatta && !p_ultima)", "(ps == P_WCORSIE && !p_ultima)"),
    'scrittura: riga della battuta dopo uguale': (C, """                p_riga <= p_riga + 1; p_battuta <= p_battuta + 1;
                if (pcis_wvalid)""", """                p_battuta <= p_battuta + 1;
                if (pcis_wvalid)"""),
    'bvalid prima della fine': (C, "pcis_bvalid = ps == P_BRESP;", "pcis_bvalid = ps == P_BRESP || ps == P_WDATO;"),
    'bid sbagliato': (C, "pcis_bid = p_id;", "pcis_bid = p_id ^ 16'h1;"),
    'ponte lento (una parola ogni 2 cicli)': (C, "wire        w_corsia_fatta = ps == P_WCORSIE && (!w_corsia_va || p_grant);",
                                              "logic lento; always_ff @(posedge clk) lento <= !lento;\n"
                                              "  wire        w_corsia_fatta = ps == P_WCORSIE && lento && (!w_corsia_va || p_grant);"),
    # ponte PCIS, letture
    'lettura: dato nella corsia sbagliata': (C, "if (p_atteso) p_rbuf[p_atteso_corsia*64 +: 64] <= h_rd;",
                                            "if (p_atteso) p_rbuf[p_corsia*64 +: 64] <= h_rd;"),
    'lettura: riga della battuta dopo uguale': (C, "p_battuta <= p_battuta + 1; p_riga <= p_riga + 1; p_corsia <= '0;",
                                               "p_battuta <= p_battuta + 1; p_corsia <= '0;"),
    'rid sbagliato': (C, "pcis_rid = p_id;", "pcis_rid = p_id ^ 16'h1;"),
    'rlast una battuta prima': (C, "pcis_rlast = p_battuta == p_len;", "pcis_rlast = p_battuta + 1 == p_len || p_len == 0;"),
    # finestra, burst, errori, contatore
    'finestra di 512 GiB': (C, "wire        fuori_c = parola_c[60:32] != 0;", "wire        fuori_c = parola_c[60:36] != 0;"),
    'AxSIZE non guardato': (C, "p_cattivo <= pcis_awburst != INCR || pcis_awsize != SIZE64;", "p_cattivo <= pcis_awburst != INCR;"),
    'burst non guardato in lettura': (C, "p_cattivo <= pcis_arburst != INCR || pcis_arsize != SIZE64;", "p_cattivo <= 1'b0;"),
    'bit 0 mai acceso': (C, "strb_c != 8'hFF && strb_c != 8'h00) err_set[0] = 1'b1;", "strb_c != 8'hFF && strb_c != 8'h00) err_set[0] = 1'b0;"),
    'errori: si spengono tutti': (C, "aw_a == OCL_ERRORI) err_spegni = w_d[3:0];", "aw_a == OCL_ERRORI) err_spegni = 4'hF;"),
    'contatore: la corsia 0 non conta': (C, "if (parola_scritta) parole <= parole + 1;",
                                         "if (parola_scritta && p_corsia != 0) parole <= parole + 1;"),
    'contatore non azzerato dal reset': (C, "err <= '0; parole <= '0;", "err <= '0;"),
    # arbitro
    'arbitro: il PCIS servito anche con l\'OCL': (C, "wire p_grant = p_req && !o_req;", "wire p_grant = p_req;"),
    # canali AXI (prova_canali, M1 dei due revisori del giro 1)
    'arready senza guardare awvalid': (C, "pcis_arready = ps == P_LIBERO && !pcis_awvalid && !rst;",
                                       "pcis_arready = ps == P_LIBERO && !rst;"),
    'wready alto anche senza indirizzo': (C, "pcis_wready = (ps == P_WDATO) ||", "pcis_wready = (ps == P_WDATO || ps == P_LIBERO) ||"),
    'awready alto mentre aspetta bready': (C, "pcis_awready = ps == P_LIBERO && !rst;",
                                           "pcis_awready = (ps == P_LIBERO || ps == P_BRESP) && !rst;"),
    'arready alto mentre aspetta rready': (C, "pcis_arready = ps == P_LIBERO && !pcis_awvalid && !rst;",
                                           "pcis_arready = (ps == P_LIBERO || ps == P_RVALID) && !pcis_awvalid && !rst;"),
    # avvio
    'avvio dall\'OCL non bloccato con l\'AW preso nello stesso ciclo': (C, "(ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO",
                                                                    "ps == P_WDATO"),
    'avvio dall\'OCL bloccato solo durante le corsie': (
        C, "wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP;",
        "wire p_scrittura_in_corso = ps == P_WCORSIE;"),
    'avvio dall\'OCL non bloccato': (
        C, "wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP;",
        "wire p_scrittura_in_corso = 1'b0;"),
    'avvio indiretto non bloccato con l\'AW preso nello stesso ciclo': (
        C, "if (!(w_d[0] && p_scrittura_in_corso && e_avvio(ind_addr))) os <= O_PORTA;",
        "if (!(w_d[0] && (p_scrittura_in_corso && !(ps == P_LIBERO && pcis_awvalid)) && e_avvio(ind_addr))) os <= O_PORTA;"),
    'avvio: bit 31 non guardato (registri dei core con i bit bassi a 1 rifiutati)': (
        C, "return a[31] && a[3:0] == 4'd1;", "return a[3:0] == 4'd1;"),
    'avvio: bit bassi non guardati (tutti i registri della macchina rifiutati)': (
        C, "return a[31] && a[3:0] == 4'd1;", "return a[31];"),
    'avvio: guardato solo il bit 0 (errori rifiutati)': (C, "return a[31] && a[3:0] == 4'd1;", "return a[31] && a[0];"),
    'avvio diretto: rifiutati tutti i registri della macchina': (
        C, "if (!(p_scrittura_in_corso && e_avvio(32'h8000_0000 | 32'(aw_a[5:2])))) os <= O_PORTA;",
        "if (!p_scrittura_in_corso) os <= O_PORTA;"),
    'avvio indiretto: rifiutati tutti i registri della macchina': (
        C, "if (!(w_d[0] && p_scrittura_in_corso && e_avvio(ind_addr))) os <= O_PORTA;",
        "if (!(w_d[0] && p_scrittura_in_corso && ind_addr[31])) os <= O_PORTA;"),
    'lettura diretta di avvio rifiutata durante il PCIS': (
        C, "              o_cmd_lettura <= 1'b0;\n              os <= O_PORTA;",
        "              o_cmd_lettura <= 1'b0;\n              if (!(p_scrittura_in_corso && e_avvio(32'h8000_0000 | 32'(ar_a[5:2])))) os <= O_PORTA;"),
    'avvio indiretto: rifiutata anche la lettura': (
        C, "if (!(w_d[0] && p_scrittura_in_corso && e_avvio(ind_addr))) os <= O_PORTA;",
        "if (!(p_scrittura_in_corso && e_avvio(ind_addr))) os <= O_PORTA;"),
    'avvio indiretto non bloccato': (C, "if (!(w_d[0] && p_scrittura_in_corso && e_avvio(ind_addr))) os <= O_PORTA;",
                                     "os <= O_PORTA;"),
    # OCL
    'OCL: lettura indiretta con la parte bassa in alto': (C, "ind_rhi <= h_rd[63:32];", "ind_rhi <= h_rd[31:0];"),
    'OCL: risposta prima del dato della porta': (C, "O_PORTA: os <= O_RISPOSTA;", "O_PORTA: os <= o_scrive ? O_BRESP : O_RRESP;"),
    'OCL: registri della macchina 8-15 come 0-7': (C, "o_q_we <= 1'b0; o_q_addr <= 32'h8000_0000 | 32'(ar_a[5:2]);",
                                                    "o_q_we <= 1'b0; o_q_addr <= 32'h8000_0000 | 32'(ar_a[4:2]);"),
    'OCL: indirizzo indiretto non azzerato dal reset': (C, "ind_addr <= '0; ind_wlo <= '0;", "ind_wlo <= '0;"),
    'OCL: posto sconosciuto letto come identità': (C, "              default: o_rdata <= '0;", "              default: o_rdata <= ID;"),
    'OCL: versione letta come identità': (C, "OCL_VERSIONE: o_rdata <= VERSIONE;", "OCL_VERSIONE: o_rdata <= ID;"),
    'OCL: dato indiretto con le due parti scambiate': (C, "o_q_wd <= {ind_whi, ind_wlo};", "o_q_wd <= {ind_wlo, ind_whi};"),
    # programma dell'host
    'host: scritture XDMA non spezzate a 8 KB': (H, "int fnxh_scrivi_blocco(int f, uint32_t a, const uint64_t *d, size_t n) {\n"
                                                 "  int e = scegli(f); if (e) return e;\n  size_t passo = XDMA_MAX_BYTE / 8;",
                                                 "int fnxh_scrivi_blocco(int f, uint32_t a, const uint64_t *d, size_t n) {\n"
                                                 "  int e = scegli(f); if (e) return e;\n  size_t passo = 1u << 20;"),
    'host: letture XDMA non spezzate a 8 KB': (H, "int fnxh_leggi_blocco(int f, uint32_t a, uint64_t *d, size_t n) {\n"
                                               "  int e = scegli(f); if (e) return e;\n  size_t passo = XDMA_MAX_BYTE / 8;",
                                               "int fnxh_leggi_blocco(int f, uint32_t a, uint64_t *d, size_t n) {\n"
                                               "  int e = scegli(f); if (e) return e;\n  size_t passo = 1u << 20;"),
    'host: fnxh_aspetta guarda solo lo stato': (H, "      if (nvc == nvc_prima + 1) break;\n      return FNXH_EAVVIO;",
                                                "      (void)nvc_prima; break;"),
    'host: attesa del contatore senza tempo massimo né errori': (
        H, "    PROVA(pf_ocl_leggi(OCL_ERRORI, &err));\n    if (err) return FNXH_ECL;\n    if (pf_ns() - t0 > ns) return FNXH_ETEMPO;",
        "    (void)t0; (void)ns;"),
    'host: fnxh_aspetta senza tempo massimo': (
        H, "    if (pf_ns() - t0 > ns) return FNXH_ETEMPO;\n    pf_rilassa();\n  }\n  if ((e = fnxh_errori",
        "    (void)t0; (void)ns;\n    pf_rilassa();\n  }\n  if ((e = fnxh_errori"),
    'host: BAR4 senza tempo massimo (con gli errori guardati)': (
        H, "    if (err) return FNXH_ECL;\n    if (pf_ns() - t0 > ns) return FNXH_ETEMPO;", "    if (err) return FNXH_ECL;\n    (void)t0; (void)ns;"),
    'host: BAR4 senza gli errori della CL dopo l\'attesa': (
        H, "  PROVA(pf_ocl_leggi(OCL_ERRORI, &err));\n  if (err) return FNXH_ECL;\n  /* una parola", "  /* una parola"),
    'host: BAR4 senza gli errori della macchina': (H, "  return err ? FNXH_EMACCHINA : FNXH_OK;\n}", "  return FNXH_OK;\n}"),
    'host: BAR4 guarda lo stato al posto degli errori della macchina': (H, "PROVA(pf_ocl_leggi(OCL_MACCH + 4u * M_ERR, &err));",
                                                                      "PROVA(pf_ocl_leggi(OCL_MACCH + 4u * M_STATO, &err));"),
    'host: secondo pezzo degli XSEND dall\'inizio': (H, "A_CORE(c, SP_TAB, TAB_XSEND + j)", "A_CORE(c, SP_TAB, TAB_XSEND)"),
    'host: lunghezza del programma a 0': (H, "t[TAB_LUNGHEZZA] = np;", "t[TAB_LUNGHEZZA] = 0;"),
    'host: memoria non azzerata': (H, "for (size_t a = 0; a < w; a += BLOCCO)", "for (size_t a = w; a < w; a += BLOCCO)"),
    'host: riporto dei registri perso': (H, "reg[r + j] & 0x1FFFFu", "reg[r + j] & 0xFFFFu"),
    'host: lettura indiretta solo la parte bassa': (H, "*d = ((uint64_t)hi << 32) | lo;", "*d = lo;"),
    'host: errori della CL non guardati dopo il Vcycle': (H, "  if (ec) return FNXH_ECL;\n  if (em) return FNXH_EMACCHINA;",
                                                         "  if (em) return FNXH_EMACCHINA;"),
}

# il top F2: una porta della shell collegata male si deve vedere nel lint
GUASTI_TOP = {
    'top: rready dell\'OCL scollegato': (".ocl_rready(ocl_cl_rready)", ".ocl_rready(ocl_cl_rready_x)"),
    'top: una porta della CL che non c\'è': (".pcis_rlast(cl_sh_dma_pcis_rlast)", ".pcis_rultima(cl_sh_dma_pcis_rlast)"),
}

ORIG = {C: os.path.join(rtl.RTL, C), H: rtl_cl.HOST_C}


def prepara(cartella, guasto):
    nuovi = {}
    for n, p in ORIG.items():
        q = os.path.join(cartella, n)
        shutil.copy(p, q)
        nuovi[n] = q
    if guasto:
        f, vecchio, nuovo = guasto
        testo = open(nuovi[f]).read()
        if testo.count(vecchio) != 1:
            raise SystemExit(f'guasto non applicabile: "{vecchio}" compare {testo.count(vecchio)} volte in {f}')
        open(nuovi[f], 'w').write(testo.replace(vecchio, nuovo))
    rtl_cl.SORGENTI_RTL = rtl.SORGENTI_RTL + [nuovi[C]]
    rtl_cl.HOST_C = nuovi[H]
    rtl_cl._LIBRERIE.clear()


def prove(programmi):
    for p in test_cl.PROVE:
        p()
    if programmi and test_cl.caso(programmi, 9, vcycle=2):
        raise AssertionError('prove a caso non passate')


def guasto_top(nome, vecchio, nuovo):
    """lint_f2.sh su una copia di f2/ con fai_top.py cambiato: deve fallire"""
    f2 = os.path.join(os.path.dirname(QUI), 'f2')
    with tempfile.TemporaryDirectory() as d:
        fase3 = os.path.join(d, 'fase3')
        os.makedirs(fase3)
        shutil.copytree(f2, os.path.join(fase3, 'f2'))
        os.symlink(rtl.RTL, os.path.join(fase3, 'rtl'))
        os.symlink(os.path.normpath(os.path.join(rtl.FASE3, '..', 'n4-memoria')), os.path.join(d, 'n4-memoria'))
        ft = os.path.join(fase3, 'f2', 'fai_top.py')
        t = open(ft).read()
        assert t.count(vecchio) == 1, nome
        open(ft, 'w').write(t.replace(vecchio, nuovo))
        aws = subprocess.run(['bash', os.path.join(f2, 'prendi_aws_cl.sh')], capture_output=True, text=True).stdout.strip()
        subprocess.run(['python3', ft, aws], check=True)
        # lint_f2.sh rifà il top con la copia cambiata e lo confronta con quello appena fatto (uguali): resta il lint
        r = subprocess.run(['bash', os.path.join(fase3, 'f2', 'lint_f2.sh')], capture_output=True, text=True)
        return r.returncode != 0, (r.stdout + r.stderr)[-300:]


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--programmi', type=int, default=6)
    a.add_argument('--solo')
    a.add_argument('--parte', default='0/1')
    a = a.parse_args()
    k_parte, n_parti = (int(x) for x in a.parte.split('/'))
    scelti = [(k, v) for k, v in GUASTI.items() if not a.solo or a.solo in k]
    elenco = [(None, None)] + scelti[k_parte::n_parti]
    presi, non_presi = 0, []
    t0 = time.time()
    with tempfile.TemporaryDirectory() as d:
        rtl_cl.CARTELLA = os.path.join(d, 'costruito')
        for nome, g in elenco:
            prepara(d, g)
            try:
                prove(a.programmi)
                esito = None
            except (rtl.DifferenzaRTL, AssertionError) as e:
                esito = f'{type(e).__name__}: {str(e)[:160]}'
            if nome is None:
                if esito:
                    raise SystemExit(f'le prove senza guasti non passano: {esito}')
                print('senza guasti: tutte le prove passano', flush=True)
                continue
            if esito:
                presi += 1
                print(f'preso     {nome}  ({esito})', flush=True)
            else:
                non_presi.append(nome)
                print(f'NON PRESO {nome}', flush=True)
    n_top = 0
    if k_parte == 0:
        for nome, (v, n) in GUASTI_TOP.items():
            if a.solo and a.solo not in nome:
                continue
            n_top += 1
            ok, coda = guasto_top(nome, v, n)
            if ok:
                presi += 1
                print(f'preso     {nome}  (lint fallito)', flush=True)
            else:
                non_presi.append(nome)
                print(f'NON PRESO {nome}  ({coda})', flush=True)
    tot = len(elenco) - 1 + n_top
    print(f'test_guasti_cl: {tot} guasti, {presi} presi, {len(non_presi)} non presi {non_presi} '
          f'({time.time() - t0:.0f} s)')
    return 0 if not non_presi else 1


if __name__ == '__main__':
    sys.exit(main())

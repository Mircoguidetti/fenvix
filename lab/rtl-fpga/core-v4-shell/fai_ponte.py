"""Il ponte della CL con il core v4, come copia di quello della fase 3 (`fase3/rtl/fnx_cl.sv`, che non si tocca).

Il ponte di oggi vuole la risposta della porta dell'host il ciclo dopo la richiesta. Qui arriva RIT cicli dopo, perché sul filo fra il
ponte e i core ci sono dei registri (PIANO-sintesi-v4.md §2). Cambia chi aspetta la risposta, e le letture PCIS si chiedono in fila: se
no ogni battuta costerebbe RIT cicli in più, e una lettura da 8 KB passerebbe gli 8 µs della shell. Ogni cambio è scritto qui sotto
(testo di oggi, testo nuovo) e ogni testo deve esserci una volta sola. Se il ponte di oggi cambia, il programma si ferma e lo dice.

Uso: python3 fai_ponte.py              riscrive rtl/fnx4_cl.sv
     python3 fai_ponte.py --controlla  rc 1 se quello nel repository non è questo
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
OGGI, MIO = os.path.join(QUI, '..', 'fase3', 'rtl', 'fnx_cl.sv'), os.path.join(QUI, 'rtl', 'fnx4_cl.sv')


class Tra:
    """tutto il testo da `da` (compreso) ad `a` (escluso)."""

    def __init__(self, da, a):
        self.da, self.a = da, a


CAMBI = [
    ('// CL della fase 3 senza la shell (P9,',
     '// Fatto da fai_ponte.py da fase3/rtl/fnx_cl.sv: non si cambia a mano. La risposta della macchina arriva dopo, e le letture si chiedono in fila.\n// CL della fase 3 senza la shell (P9,'),
    ('// Arbitro: una richiesta alla porta per ciclo; l\'OCL prima del PCIS; la risposta (ciclo dopo) torna a chi l\'ha chiesta.\n',
     '// Arbitro: una richiesta alla porta per ciclo; l\'OCL prima del PCIS; la risposta (RIT cicli dopo) torna a chi l\'ha chiesta.\n'),
    ("  localparam logic [2:0] SIZE64 = 3'd6;\n",
     "  localparam logic [2:0] SIZE64 = 3'd6;\n  localparam int RIT = 7;                      // cicli fra una richiesta alla porta e la sua risposta (fnx4_per_cl.sv)\n"),
    ("  // la risposta della porta arriva il ciclo dopo la richiesta: la prende chi l'ha chiesta (O_RISPOSTA per l'OCL,\n"
     "  // p_atteso per il PCIS, che è alto solo dopo un p_grant)\n",
     "  // la risposta della porta arriva RIT cicli dopo la richiesta: la prende chi l'ha chiesta (l'OCL la aspetta in O_RISPOSTA;\n"
     "  // per il PCIS p_va segue le letture in viaggio, una per ciclo al più)\n"),
    ('  logic         p_atteso;                      // risposta di una lettura in arrivo questo ciclo\n  logic [2:0]   p_atteso_corsia;\n'
     '  logic         p_fatte;                       // tutte le corsie della battuta chieste\n',
     # le letture: si chiedono le corsie della battuta dopo mentre le risposte di quella prima sono in viaggio
     '  // letture: le richieste vanno avanti senza aspettare le risposte, al più due battute aperte (chieste e non ancora prese dalla shell):\n'
     '  // una in p_rbuf e una che si compone in p_componi. Così una battuta costa sempre circa 8 cicli, qualunque sia RIT\n'
     '  logic [RIT:1] p_va;                          // corsie chieste, in viaggio: la risposta della [RIT] arriva questo ciclo\n'
     '  logic [RIT:1] p_va_porta;                    // 0: corsia non andata alla porta, vale zero\n'
     '  logic [2:0]   p_va_corsia [1:RIT];\n'
     '  logic [511:0] p_componi;\n'
     '  logic         p_composta;                    // p_componi è intera\n'
     '  logic         p_rv;                          // p_rbuf ha una battuta per la shell\n'
     '  logic [7:0]   p_uscita;                      // battuta in p_rbuf\n'
     '  logic [1:0]   p_aperte;\n'
     '  logic         p_chiede;                      // una battuta si sta chiedendo\n'
     '  logic         p_tutte;                       // tutte le battute chieste\n'),
    ("  wire        r_corsia_va = !(p_cattivo || fuori_c);\n",
     "  wire        r_corsia_va = !(p_cattivo || fuori_c);\n"
     "  wire        r_corsia_fatta = ps == P_RCORSIE && p_chiede && (!r_corsia_va || p_grant);\n"
     "  wire        r_presa = p_rv && pcis_rready;     // la shell prende una battuta\n"
     "  wire [1:0]  aperte_n = p_aperte - {1'b0, r_presa};\n"),
    ('    pcis_rvalid = ps == P_RVALID;\n', '    pcis_rvalid = p_rv;\n'),
    ('    pcis_rlast = p_battuta == p_len;\n', '    pcis_rlast = p_uscita == p_len;\n'),
    ('    if (ps == P_RCORSIE && !p_fatte && r_corsia_va) p_req', '    if (ps == P_RCORSIE && p_chiede && r_corsia_va) p_req'),
    ('P_RCORSIE, P_RVALID} p_stato_t;', 'P_RCORSIE} p_stato_t;'),
    ("      ps <= P_LIBERO; p_atteso <= 1'b0; p_fatte <= 1'b0; p_corsia <= '0; p_battuta <= '0;\n",
     "      ps <= P_LIBERO; p_corsia <= '0; p_battuta <= '0;\n      p_va <= '0; p_composta <= 1'b0; p_rv <= 1'b0; p_aperte <= '0; p_chiede <= 1'b0;\n"),
    ('      // risposta di una lettura chiesta il ciclo prima\n      if (p_atteso) p_rbuf[p_atteso_corsia*64 +: 64] <= h_rd;\n      p_atteso <= 1\'b0;\n',
     """      // risposte delle letture chieste RIT cicli prima; una battuta intera passa in p_rbuf appena è libero
      p_va <= {p_va[RIT-1:1], r_corsia_fatta};
      p_va_porta <= {p_va_porta[RIT-1:1], r_corsia_va};
      p_va_corsia[1] <= p_corsia;
      for (int d = 2; d <= RIT; d++) p_va_corsia[d] <= p_va_corsia[d-1];
      if (p_va[RIT]) p_componi[p_va_corsia[RIT]*64 +: 64] <= p_va_porta[RIT] ? h_rd : 64'b0;
      if (r_presa) begin p_rv <= 1'b0; p_uscita <= p_uscita + 1; end
      if (p_composta && (!p_rv || r_presa)) begin p_rbuf <= p_componi; p_rv <= 1'b1; p_composta <= 1'b0; end
      if (p_va[RIT] && p_va_corsia[RIT] == 3'd7) p_composta <= 1'b1;
"""),
    ("            p_corsia <= '0; p_fatte <= 1'b0;\n", "            p_corsia <= '0; p_uscita <= '0; p_aperte <= 2'd1; p_chiede <= 1'b1; p_tutte <= 1'b0;\n"),
    (Tra('          if (!p_fatte) begin\n', '        default: ps <= P_LIBERO;\n'),
     """          p_aperte <= aperte_n;
          if (r_corsia_fatta) begin
            p_corsia <= p_corsia + 1;
            if (p_corsia == 3'd7) begin                // battuta chiesta: la prossima, se c'è, appena c'è posto
              p_chiede <= 1'b0;
              if (p_battuta == p_len) p_tutte <= 1'b1;
              else begin
                p_riga <= p_riga + 1; p_battuta <= p_battuta + 1;
                if (aperte_n < 2'd2) begin p_chiede <= 1'b1; p_aperte <= aperte_n + 2'd1; end
              end
            end
          end else if (!p_chiede && !p_tutte && aperte_n < 2'd2) begin p_chiede <= 1'b1; p_aperte <= aperte_n + 2'd1; end
          if (r_presa && pcis_rlast) ps <= P_LIBERO;
        end
"""),
    ("    if (ps == P_RCORSIE && !p_fatte && !p_cattivo", "    if (ps == P_RCORSIE && p_chiede && !p_cattivo"),
    ('  logic        o_cmd_lettura;                  // la risposta della porta va in ind_rlo/ind_rhi (comando indiretto)\n',
     '  logic        o_cmd_lettura;                  // la risposta della porta va in ind_rlo/ind_rhi (comando indiretto)\n'
     '  logic [RIT:1] o_atteso;                      // la richiesta in viaggio: la risposta arriva quando è in [RIT]\n'),
    ("      o_q_we <= 1'b0; o_q_addr <= '0; o_q_wd <= '0; o_cmd_lettura <= 1'b0; o_scrive <= 1'b0;\n    end else begin\n",
     "      o_q_we <= 1'b0; o_q_addr <= '0; o_q_wd <= '0; o_cmd_lettura <= 1'b0; o_scrive <= 1'b0; o_atteso <= '0;\n    end else begin\n"
     "      o_atteso <= {o_atteso[RIT-1:1], o_req};\n"),
    ('        O_RISPOSTA: begin                              // h_ack e h_rd di questa richiesta\n',
     '        O_RISPOSTA: if (o_atteso[RIT]) begin           // h_ack e h_rd di questa richiesta\n'),
    ('  // h_ack serve solo a fnx_macchina: la risposta arriva sempre il ciclo dopo la richiesta\n',
     '  // h_ack qui non si usa: la risposta arriva sempre RIT cicli dopo la richiesta\n'),
]


def fai():
    t = open(OGGI).read()
    for vecchio, nuovo in CAMBI:
        if isinstance(vecchio, Tra):
            assert t.count(vecchio.da) == 1, f'«{vecchio.da}» c\'è {t.count(vecchio.da)} volte nel ponte di oggi'
            i = t.index(vecchio.da)
            vecchio = t[i:t.index(vecchio.a, i)]
        assert t.count(vecchio) == 1, f'«{vecchio}» c\'è {t.count(vecchio)} volte nel ponte di oggi'
        t = t.replace(vecchio, nuovo)
    return t


if __name__ == '__main__':
    if '--controlla' in sys.argv:
        uguale = os.path.exists(MIO) and open(MIO).read() == fai()
        print('ponte: uguale a quello che esce da fase3/rtl/fnx_cl.sv' if uguale else 'DIVERSO: rtl/fnx4_cl.sv non è quello che esce da fai_ponte.py')
        sys.exit(not uguale)
    with open(MIO, 'w') as f:
        f.write(fai())
    print('fatto rtl/fnx4_cl.sv')

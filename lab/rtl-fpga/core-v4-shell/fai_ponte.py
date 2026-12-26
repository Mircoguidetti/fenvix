"""Il ponte della CL con il core v4, come copia di quello della fase 3 (`fase3/rtl/fnx_cl.sv`, che non si tocca).

Il ponte di oggi vuole la risposta della porta dell'host il ciclo dopo la richiesta. Qui arriva RIT cicli dopo, perché sul filo fra il
ponte e i core ci sono dei registri (PIANO-sintesi-v4.md §2). Cambia chi aspetta la risposta, e le letture PCIS si chiedono in fila: se
no ogni battuta costerebbe RIT cicli in più, e una lettura da 8 KB passerebbe gli 8 µs della shell. In più, in fondo alla lista, le porte
dello scambio fra FPGA e il registro 0x30, che azzera solo macchina e core. Ogni cambio è scritto qui sotto
(testo di oggi, testo nuovo) e ogni testo deve esserci una volta sola. Se il ponte di oggi cambia, il programma si ferma e lo dice.

Uso: python3 fai_ponte.py              riscrive rtl/fnx4_cl.sv
     python3 fai_ponte.py --controlla  rc 1 se quello nel repository non è questo
"""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'clock-250'))
import make_bridge  # noqa: E402  (i percorsi più corti)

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
    # ---- The exchange between FPGAs (docs/rtl-fpga/cl-v4-exchange/RISULTATI.md): its ports, the sizes of the machine as parameters, register 0x30
    # (reset of the cores only) and bit 4 of 0x08. These come after the ones above, on the text they give
    ('''  parameter int NPREP = 4
) (
''',
     '''  parameter int NPREP = 4,
  parameter int DP = 3, parameter int DT = 2,
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
  parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter int P = 4096, parameter CAS_STYLE = "block",
  parameter int LANE = 0, parameter int LF = 4, parameter int SC = 4, parameter int LPC = 4096
) (
'''),
    ('  input  logic          pcis_rready,\n',
     '''  input  logic          pcis_rready,
  // lots and credits between the machine and the exchange (SCAMBIO.md §4)
  output logic          tx_v, input logic tx_pronto,
  output logic [7:0]    tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]    tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic          rx_v,
  input  logic [15:0]   rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]    rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic          cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic          cred_v, input logic [15:0] cred_lotto,
'''),
    ("                          OCL_IND_RLO = 32'h20, OCL_IND_RHI = 32'h24, OCL_MACCH = 32'h40;\n",
     "                          OCL_IND_RLO = 32'h20, OCL_IND_RHI = 32'h24, OCL_RST_CORE = 32'h30, OCL_MACCH = 32'h40;\n"),
    ('  wire rst = !rst_n;\n',
     '''  wire rst = !rst_n;
  // reset of the machine and its cores only (register 0x30, bit 0): bridge and exchange go on. A level: the host writes 1, reads it back,
  // writes 0, reads it back. Only with the exchange off and `stopped` (SCAMBIO.md §4, rule 7): nothing here checks it
  logic rst_core;
'''),
    ('  fnx_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK), .NPREP(NPREP)) u_m (\n    .clk(clk), .rst(rst), ',
     '''  fnx_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK), .NPREP(NPREP),
                 .DP(DP), .DT(DT), .CP(CP), .XF(XF), .CN(CN), .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC), .NCON(NCON), .NRIGHE(NRIGHE), .P(P),
                 .CAS_STYLE(CAS_STYLE), .LANE(LANE), .LF(LF), .SC(SC), .LPC(LPC)) u_m (
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k), .tx_riga(tx_riga), .tx_ultima(tx_ultima),
    .tx_d(tx_d), .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto), .cred_v(cred_v), .cred_lotto(cred_lotto),
    .clk(clk), .rst(rst || rst_core), '''),
    ('''  logic [3:0]  err;                            // 0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst
  logic [3:0]  err_set;
''',
     '''  logic [4:0]  err;                            // 0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst, 4 request lost in the reset of the cores
  logic [4:0]  err_set;
'''),
    ('  logic [3:0]  err_spegni;\n',
     '''  logic [4:0]  err_spegni;
  // bit 4: a write, or a read of a core, that the reset of the cores can throw away. In the machine it goes through RIT registers, so the
  // ones of the last RIT cycles count too, like a PCIS write not finished yet
  wire         h_tocca = h_req && (h_we || !h_addr[31]);
  logic [RIT:1] h_in_viaggio;
  logic        rst_core_va;                    // this cycle the OCL writes 1 in 0x30
  always_ff @(posedge clk) h_in_viaggio <= rst ? '0 : {h_in_viaggio[RIT-1:1], h_tocca};
'''),
    ('err_spegni = w_d[3:0];\n',
     '''err_spegni = w_d[4:0];
    rst_core_va = os == O_LIBERO && aw_ok && w_ok && aw_a == OCL_RST_CORE && w_d[0];
    if (rst_core && h_tocca) err_set[4] = 1'b1;
    if (rst_core_va && (h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)) err_set[4] = 1'b1;
'''),
    ("      os <= O_LIBERO; aw_ok <= 1'b0; w_ok <= 1'b0; ar_ok <= 1'b0;\n",
     "      os <= O_LIBERO; aw_ok <= 1'b0; w_ok <= 1'b0; ar_ok <= 1'b0; rst_core <= 1'b0;\n"),
    ('              OCL_IND_WHI: ind_whi <= w_d;\n',
     '''              OCL_IND_WHI: ind_whi <= w_d;
              OCL_RST_CORE: rst_core <= w_d[0];
'''),
    ("              OCL_ERRORI: o_rdata <= {28'b0, err};\n",
     "              OCL_ERRORI: o_rdata <= {27'b0, err};\n"),
    ('              OCL_IND_RHI: o_rdata <= ind_rhi;\n',
     '''              OCL_IND_RHI: o_rdata <= ind_rhi;
              OCL_RST_CORE: o_rdata <= {31'b0, rst_core};
'''),
    # ---- The clock of the cores apart from the one of the shell (docs/rtl-fpga/cl-v4-clock/RISULTATI.md): register 0x30 goes out to the crossing, `write_ahead` comes in
    ('  input  logic          cred_v, input logic [15:0] cred_lotto,\n',
     '''  input  logic          cred_v, input logic [15:0] cred_lotto,
  output logic          o_rst_core,            // register 0x30, bit 0: who carries the lots must forget the ones of before
  input  logic          write_ahead,           // with the OCL write in progress: before it a PCIS write was waiting or not finished, out of our sight
'''),
    ('  logic rst_core;\n',
     '''  logic rst_core;
  assign o_rst_core = rst_core;
'''),
    ('  wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP;\n',
     '  wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP || write_ahead;\n'),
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
    return make_bridge.shorter(t)


if __name__ == '__main__':
    if '--controlla' in sys.argv:
        uguale = os.path.exists(MIO) and open(MIO).read() == fai()
        print('ponte: uguale a quello che esce da fase3/rtl/fnx_cl.sv' if uguale else 'DIVERSO: rtl/fnx4_cl.sv non è quello che esce da fai_ponte.py')
        sys.exit(not uguale)
    t = fai()                                                        # prima di aprire il file: se si ferma, quello di oggi resta
    with open(MIO, 'w') as f:
        f.write(t)
    print('fatto rtl/fnx4_cl.sv')

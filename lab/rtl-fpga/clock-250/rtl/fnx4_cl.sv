// Fatto da clock-250/make_bridge.py da core-v4-shell/rtl/fnx4_cl.sv: non si cambia a mano. La risposta della macchina arriva dopo, e le letture si chiedono in fila.
// CL della fase 3 senza la shell (P9, docs/rtl-fpga/fase3/P9-shell-F2-piano.md §3.1; contratto docs/rtl-fpga/contratti/CL.md).
//
// Mette fnx_macchina (così com'è) dietro le due interfacce della shell F2 che servono all'host:
//   - OCL: AXI-Lite a 32 bit (BAR0 dell'AppPF): registri della CL, accesso indiretto alla porta dell'host, registri
//     della macchina con un solo accesso;
//   - PCIS: AXI4 a 512 bit (BAR4 dell'AppPF e DMA XDMA): finestra indirizzo[34:3] = h_addr, una corsia da 8 byte = una
//     parola da 64 bit della porta.
// Tutto su un solo clock (clk_main_a0 della shell, 250 MHz) e un reset attivo basso sincrono (rst_main_n).
//
// Arbitro: una richiesta alla porta per ciclo; l'OCL prima del PCIS; la risposta (RIT cicli dopo) torna a chi l'ha chiesta.
// Il ponte PCIS fa una transazione alla volta (le scritture prima delle letture se arrivano insieme) e una parola per
// ciclo: 8 cicli per battuta in scrittura.
// Le risposte AXI sono sempre OKAY: gli errori si leggono nel registro 0x08 (la shell non porta gli errori AXI
// all'host, AWS_Shell_Interface_Specification.md r. 318).
module fnx_cl #(
  parameter int NX = 3, parameter int NY = 3,
  parameter int L = 14,
  parameter int W = 16384,
  parameter logic [2047:0] MEM_MASK = '1,
  parameter int NPREP = 4,
  parameter int DP = 3, parameter int DT = 2,
  parameter int CP = 256, parameter int XF = 512, parameter int CN = 8, parameter int NLOT = 64, parameter int NAG = 256,
  parameter int NRAC = 4096, parameter int NCON = 4096, parameter int NRIGHE = 1024, parameter int P = 4096, parameter CAS_STYLE = "block",
  parameter int LANE = 0, parameter int LF = 4, parameter int SC = 4, parameter int LPC = 4096
) (
  input  logic          clk,
  input  logic          rst_n,
  // OCL (AXI-Lite)
  input  logic [31:0]   ocl_awaddr,
  input  logic          ocl_awvalid,
  output logic          ocl_awready,
  input  logic [31:0]   ocl_wdata,
  input  logic          ocl_wvalid,
  output logic          ocl_wready,
  output logic [1:0]    ocl_bresp,
  output logic          ocl_bvalid,
  input  logic          ocl_bready,
  input  logic [31:0]   ocl_araddr,
  input  logic          ocl_arvalid,
  output logic          ocl_arready,
  output logic [31:0]   ocl_rdata,
  output logic [1:0]    ocl_rresp,
  output logic          ocl_rvalid,
  input  logic          ocl_rready,
  // PCIS (AXI4, 512 bit)
  input  logic [15:0]   pcis_awid,
  input  logic [63:0]   pcis_awaddr,
  input  logic [7:0]    pcis_awlen,
  input  logic [2:0]    pcis_awsize,
  input  logic [1:0]    pcis_awburst,
  input  logic          pcis_awvalid,
  output logic          pcis_awready,
  input  logic [511:0]  pcis_wdata,
  input  logic [63:0]   pcis_wstrb,
  input  logic          pcis_wlast,
  input  logic          pcis_wvalid,
  output logic          pcis_wready,
  output logic [15:0]   pcis_bid,
  output logic [1:0]    pcis_bresp,
  output logic          pcis_bvalid,
  input  logic          pcis_bready,
  input  logic [15:0]   pcis_arid,
  input  logic [63:0]   pcis_araddr,
  input  logic [7:0]    pcis_arlen,
  input  logic [2:0]    pcis_arsize,
  input  logic [1:0]    pcis_arburst,
  input  logic          pcis_arvalid,
  output logic          pcis_arready,
  output logic [15:0]   pcis_rid,
  output logic [511:0]  pcis_rdata,
  output logic [1:0]    pcis_rresp,
  output logic          pcis_rlast,
  output logic          pcis_rvalid,
  input  logic          pcis_rready,
  // lots and credits between the machine and the exchange (SCAMBIO.md §4)
  output logic          tx_v, input logic tx_pronto,
  output logic [7:0]    tx_a, output logic [15:0] tx_lotto, tx_corsa, output logic [31:0] tx_k,
  output logic [7:0]    tx_riga, output logic tx_ultima, output logic [511:0] tx_d,
  input  logic          rx_v,
  input  logic [15:0]   rx_lotto, rx_corsa, input logic [31:0] rx_k,
  input  logic [7:0]    rx_riga, input logic rx_ultima, input logic [511:0] rx_d,
  output logic          cr_v, input logic cr_pronto, output logic [7:0] cr_a, output logic [15:0] cr_lotto,
  input  logic          cred_v, input logic [15:0] cred_lotto,
  output logic          o_rst_core,            // register 0x30, bit 0: who carries the lots must forget the ones of before
  input  logic          write_ahead,           // with the OCL write in progress: before it a PCIS write was waiting or not finished, out of our sight
  // traccia del banco di prova (le stesse uscite di fnx_macchina; il top F2 le lascia scollegate)
  output logic        o_corre,
  output logic [1:0]  o_stato,
  output logic [31:0] o_ciclo,
  output logic [NX*NY-1:0]    t_wep, t_wen, t_mwe, t_xwe,
  output logic [NX*NY*11-1:0] t_wap,
  output logic [NX*NY*8-1:0]  t_wan,
  output logic [NX*NY*17-1:0] t_wdp, t_wdn,
  output logic [NX*NY*15-1:0] t_mwa,
  output logic [NX*NY*16-1:0] t_mwd, t_xslot, t_xval
);
  // ---------------------------------------------------------------- mappa dei registri OCL (offset in byte)
  // stessi valori in lab/rtl-fpga/fase3/host/fnx_cl_mappa.h e in CL.md (test_cl.py li confronta)
  localparam logic [31:0] OCL_ID = 32'h00, OCL_VERSIONE = 32'h04, OCL_ERRORI = 32'h08, OCL_PAROLE = 32'h0C,
                          OCL_IND_ADDR = 32'h10, OCL_IND_WLO = 32'h14, OCL_IND_WHI = 32'h18, OCL_IND_CMD = 32'h1C,
                          OCL_IND_RLO = 32'h20, OCL_IND_RHI = 32'h24, OCL_RST_CORE = 32'h30, OCL_MACCH = 32'h40;
  localparam logic [31:0] ID = 32'h464E_5833, VERSIONE = 32'd1;
  localparam logic [1:0] INCR = 2'b01;
  localparam logic [2:0] SIZE64 = 3'd6;
  localparam int RIT = 7;                      // cicli fra una richiesta alla porta e la sua risposta (fnx4_per_cl.sv)

  wire rst = !rst_n;
  // reset of the machine and its cores only (register 0x30, bit 0): bridge and exchange go on. A level: the host writes 1, reads it back,
  // writes 0, reads it back. Only with the exchange off and `stopped` (SCAMBIO.md §4, rule 7): nothing here checks it
  logic rst_core;
  assign o_rst_core = rst_core;

  // ---------------------------------------------------------------- porta dell'host e arbitro
  logic        h_req, h_we, h_ack;
  logic [31:0] h_addr;
  logic [63:0] h_wd, h_rd;
  logic        o_req, o_we;  logic [31:0] o_addr;  logic [63:0] o_wd;     // richiesta dell'OCL
  logic        p_req, p_we;  logic [31:0] p_addr;  logic [63:0] p_wd;     // richiesta del PCIS
  wire p_grant = p_req && !o_req;
  always_comb begin
    h_req = o_req || p_req;
    h_we = o_req ? o_we : p_we;
    h_addr = o_req ? o_addr : p_addr;
    h_wd = o_req ? o_wd : p_wd;
  end
  // la risposta della porta arriva RIT cicli dopo la richiesta: la prende chi l'ha chiesta (l'OCL la aspetta in O_RISPOSTA;
  // per il PCIS p_va segue le letture in viaggio, una per ciclo al più)

  fnx_macchina #(.NX(NX), .NY(NY), .L(L), .W(W), .MEM_MASK(MEM_MASK), .NPREP(NPREP),
                 .DP(DP), .DT(DT), .CP(CP), .XF(XF), .CN(CN), .NLOT(NLOT), .NAG(NAG), .NRAC(NRAC), .NCON(NCON), .NRIGHE(NRIGHE), .P(P),
                 .CAS_STYLE(CAS_STYLE), .LANE(LANE), .LF(LF), .SC(SC), .LPC(LPC)) u_m (
    .tx_v(tx_v), .tx_pronto(tx_pronto), .tx_a(tx_a), .tx_lotto(tx_lotto), .tx_corsa(tx_corsa), .tx_k(tx_k), .tx_riga(tx_riga), .tx_ultima(tx_ultima),
    .tx_d(tx_d), .rx_v(rx_v), .rx_lotto(rx_lotto), .rx_corsa(rx_corsa), .rx_k(rx_k), .rx_riga(rx_riga), .rx_ultima(rx_ultima), .rx_d(rx_d),
    .cr_v(cr_v), .cr_pronto(cr_pronto), .cr_a(cr_a), .cr_lotto(cr_lotto), .cred_v(cred_v), .cred_lotto(cred_lotto),
    .clk(clk), .rst(rst || rst_core), .h_req(h_req), .h_we(h_we), .h_addr(h_addr), .h_wd(h_wd), .h_ack(h_ack), .h_rd(h_rd),
    .o_corre(o_corre), .o_stato(o_stato), .o_ciclo(o_ciclo),
    .t_wep(t_wep), .t_wen(t_wen), .t_mwe(t_mwe), .t_xwe(t_xwe), .t_wap(t_wap), .t_wan(t_wan), .t_wdp(t_wdp),
    .t_wdn(t_wdn), .t_mwa(t_mwa), .t_mwd(t_mwd), .t_xslot(t_xslot), .t_xval(t_xval));

  // `avvio` della macchina: fnx_macchina guarda solo il bit 31 e i bit [3:0] (fnx_macchina.sv, filo `avvio`)
  /* verilator lint_off UNUSEDSIGNAL */
  function automatic logic e_avvio(input logic [31:0] a);
    return a[31] && a[3:0] == 4'd1;
  endfunction
  /* verilator lint_on UNUSEDSIGNAL */

  // ---------------------------------------------------------------- errori e contatore
  logic [4:0]  err;                            // 0 corsia parziale, 1 fuori finestra, 2 avvio rifiutato, 3 burst, 4 request lost in the reset of the cores
  logic [4:0]  err_set;
  logic [31:0] parole;                         // parole scritte dal PCIS
  logic        parola_scritta;
  logic [4:0]  err_spegni;
  // bit 4: a write, or a read of a core, that the reset of the cores can throw away. In the machine it goes through RIT registers, so the
  // ones of the last RIT cycles count too, like a PCIS write not finished yet
  wire         h_tocca = h_req && (h_we || !h_addr[31]);
  logic [RIT:1] h_in_viaggio;
  logic        rst_core_va;                    // this cycle the OCL writes 1 in 0x30
  always_ff @(posedge clk) h_in_viaggio <= rst ? '0 : {h_in_viaggio[RIT-1:1], h_tocca};
  always_ff @(posedge clk) begin
    if (rst) begin
      err <= '0; parole <= '0;
    end else begin
      err <= (err & ~err_spegni) | err_set;
      if (parola_scritta) parole <= parole + 1;
    end
  end

  // ---------------------------------------------------------------- ponte PCIS
  typedef enum logic [2:0] {P_LIBERO, P_WDATO, P_WCORSIE, P_BRESP, P_RCORSIE} p_stato_t;
  p_stato_t ps;
  logic [15:0]  p_id;
  logic [57:0]  p_riga;                        // indirizzo / 64 della battuta in corso
  logic [7:0]   p_len, p_battuta;
  logic         p_cattivo;                     // burst non INCR o AxSIZE diverso da 6: niente porta
  logic [511:0] p_dati;
  // i conti sulla battuta si fanno quando entra, quelli sull'indirizzo durante la battuta prima: qui si leggono solo registri
  logic [7:0]   p_piena, p_vuota;              // corsie con tutti i byte, e con nessuno: la [0] è quella in corso
  logic         p_fuori;                       // la battuta è sopra i 32 GiB della finestra
  logic         p_dentro;                      // !p_fuori && !p_cattivo
  logic [57:0]  p_riga_dopo;                   // p_riga + 1, buona dal ciclo dopo
  logic         p_fuori_dopo;                  // buona dal ciclo dopo ancora: una battuta ne dura almeno 8
  logic         p_finisce;                     // scrittura, corsia 7, non è l'ultima battuta
  logic         p_ultima;
  logic [2:0]   p_corsia;
  logic [511:0] p_rbuf;
  // letture: le richieste vanno avanti senza aspettare le risposte, al più due battute aperte (chieste e non ancora prese dalla shell):
  // una in p_rbuf e una che si compone in p_componi. Così una battuta costa sempre circa 8 cicli, qualunque sia RIT
  logic [RIT:1] p_va;                          // corsie chieste, in viaggio: la risposta della [RIT] arriva questo ciclo
  logic [RIT:1] p_va_porta;                    // 0: corsia non andata alla porta, vale zero
  logic [2:0]   p_va_corsia [1:RIT];
  logic [511:0] p_componi;
  logic         p_composta;                    // p_componi è intera
  logic         p_rv;                          // p_rbuf ha una battuta per la shell
  logic [7:0]   p_uscita;                      // battuta in p_rbuf
  logic [1:0]   p_aperte;
  logic         p_chiede;                      // una battuta si sta chiedendo
  logic         p_tutte;                       // tutte le battute chieste

  wire [31:0] parola_c = {p_riga[28:0], p_corsia};     // indirizzo / 8 della corsia
  wire        w_corsia_va = p_dentro && p_piena[0];      // questa corsia va alla porta
  wire        w_corsia_fatta = ps == P_WCORSIE && (!w_corsia_va || p_grant);
  wire        r_corsia_va = p_dentro;
  wire        r_corsia_fatta = ps == P_RCORSIE && p_chiede && (!r_corsia_va || p_grant);
  wire        r_presa = p_rv && pcis_rready;     // la shell prende una battuta
  wire [1:0]  aperte_n = p_aperte - {1'b0, r_presa};

  always_comb begin
    pcis_awready = ps == P_LIBERO && !rst;
    pcis_arready = ps == P_LIBERO && !pcis_awvalid && !rst;
    // un dato si prende in P_WDATO, o alla fine dell'ultima corsia se la battuta non era l'ultima (8 cicli per battuta)
    pcis_wready = (ps == P_WDATO) || (p_finisce && !(p_dentro && p_piena[0] && o_req));
    pcis_bvalid = ps == P_BRESP;
    pcis_bid = p_id;
    pcis_bresp = 2'b00;
    pcis_rvalid = p_rv;
    pcis_rid = p_id;
    pcis_rdata = p_rbuf;
    pcis_rresp = 2'b00;
    pcis_rlast = p_uscita == p_len;
    p_req = 1'b0; p_we = 1'b0; p_addr = parola_c; p_wd = p_dati[p_corsia*64 +: 64];
    if (ps == P_WCORSIE && w_corsia_va) begin p_req = 1'b1; p_we = 1'b1; end
    if (ps == P_RCORSIE && p_chiede && r_corsia_va) p_req = 1'b1;
  end

  always_ff @(posedge clk) begin
    p_riga_dopo <= p_riga + 1; p_fuori_dopo <= p_riga_dopo[57:29] != 0;
    if (rst) begin
      p_finisce <= 1'b0;
      ps <= P_LIBERO; p_corsia <= '0; p_battuta <= '0;
      p_va <= '0; p_composta <= 1'b0; p_rv <= 1'b0; p_aperte <= '0; p_chiede <= 1'b0;
    end else begin
      // risposte delle letture chieste RIT cicli prima; una battuta intera passa in p_rbuf appena è libero
      p_va <= {p_va[RIT-1:1], r_corsia_fatta};
      p_va_porta <= {p_va_porta[RIT-1:1], r_corsia_va};
      p_va_corsia[1] <= p_corsia;
      for (int d = 2; d <= RIT; d++) p_va_corsia[d] <= p_va_corsia[d-1];
      if (p_va[RIT]) p_componi[p_va_corsia[RIT]*64 +: 64] <= p_va_porta[RIT] ? h_rd : 64'b0;
      if (r_presa) begin p_rv <= 1'b0; p_uscita <= p_uscita + 1; end
      if (p_composta && (!p_rv || r_presa)) begin p_rbuf <= p_componi; p_rv <= 1'b1; p_composta <= 1'b0; end
      if (p_va[RIT] && p_va_corsia[RIT] == 3'd7) p_composta <= 1'b1;
      unique case (ps)
        P_LIBERO:
          if (pcis_awvalid) begin
            p_id <= pcis_awid; p_riga <= pcis_awaddr[63:6]; p_len <= pcis_awlen; p_battuta <= '0;
            p_cattivo <= pcis_awburst != INCR || pcis_awsize != SIZE64; p_fuori <= pcis_awaddr[63:35] != 0;
            p_dentro <= !(pcis_awburst != INCR || pcis_awsize != SIZE64 || pcis_awaddr[63:35] != 0);
            ps <= P_WDATO;
          end else if (pcis_arvalid) begin
            p_id <= pcis_arid; p_riga <= pcis_araddr[63:6]; p_len <= pcis_arlen; p_battuta <= '0;
            p_cattivo <= pcis_arburst != INCR || pcis_arsize != SIZE64; p_fuori <= pcis_araddr[63:35] != 0;
            p_dentro <= !(pcis_arburst != INCR || pcis_arsize != SIZE64 || pcis_araddr[63:35] != 0);
            p_corsia <= '0; p_uscita <= '0; p_aperte <= 2'd1; p_chiede <= 1'b1; p_tutte <= 1'b0;
            ps <= P_RCORSIE;
          end
        P_WDATO:
          if (pcis_wvalid) begin
            p_dati <= pcis_wdata; for (int i = 0; i < 8; i++) begin p_piena[i] <= &pcis_wstrb[i*8 +: 8]; p_vuota[i] <= ~|pcis_wstrb[i*8 +: 8]; end p_ultima <= pcis_wlast; p_corsia <= '0;
            ps <= P_WCORSIE;
          end
        P_WCORSIE:
          if (w_corsia_fatta) begin
            p_corsia <= p_corsia + 1;
            p_finisce <= p_corsia == 3'd6 && !p_ultima; p_piena <= p_piena >> 1; p_vuota <= p_vuota >> 1;
            if (p_corsia == 3'd7) begin
              if (p_ultima) ps <= P_BRESP;
              else begin
                p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;
                if (pcis_wvalid) begin          // battuta dopo presa subito (pcis_wready alto)
                  p_dati <= pcis_wdata; for (int i = 0; i < 8; i++) begin p_piena[i] <= &pcis_wstrb[i*8 +: 8]; p_vuota[i] <= ~|pcis_wstrb[i*8 +: 8]; end p_ultima <= pcis_wlast; p_corsia <= '0;
                end else ps <= P_WDATO;
              end
            end
          end
        P_BRESP:
          if (pcis_bready) ps <= P_LIBERO;
        P_RCORSIE: begin
          p_aperte <= aperte_n;
          if (r_corsia_fatta) begin
            p_corsia <= p_corsia + 1;
            if (p_corsia == 3'd7) begin                // battuta chiesta: la prossima, se c'è, appena c'è posto
              p_chiede <= 1'b0;
              if (p_battuta == p_len) p_tutte <= 1'b1;
              else begin
                p_riga <= p_riga_dopo; p_fuori <= p_fuori_dopo; p_dentro <= !p_cattivo && !p_fuori_dopo; p_battuta <= p_battuta + 1;
                if (aperte_n < 2'd2) begin p_chiede <= 1'b1; p_aperte <= aperte_n + 2'd1; end
              end
            end
          end else if (!p_chiede && !p_tutte && aperte_n < 2'd2) begin p_chiede <= 1'b1; p_aperte <= aperte_n + 2'd1; end
          if (r_presa && pcis_rlast) ps <= P_LIBERO;
        end
        default: ps <= P_LIBERO;
      endcase
    end
  end

  // una scrittura PCIS accettata e non finita, o il cui indirizzo è preso in questo ciclo (per `avvio` dall'OCL)
  wire p_scrittura_in_corso = (ps == P_LIBERO && pcis_awvalid) || ps == P_WDATO || ps == P_WCORSIE || ps == P_BRESP || write_ahead;

  // ---------------------------------------------------------------- ponte OCL
  typedef enum logic [2:0] {O_LIBERO, O_PORTA, O_RISPOSTA, O_BRESP, O_RRESP} o_stato_t;
  o_stato_t os;
  logic        aw_ok, w_ok, ar_ok, o_scrive;
  logic [31:0] w_d;
  logic [5:0]  aw_a, ar_a;                     // di un indirizzo da 0x40 in su che non è un registro della macchina: NESSUNO
  logic        aw_macch, ar_macch;             // registro della macchina: con l'indirizzo, così qui si guardano pochi bit
  logic [31:0] ind_addr, ind_wlo, ind_whi, ind_rlo, ind_rhi, o_rdata;
  logic        o_cmd_lettura;                  // la risposta della porta va in ind_rlo/ind_rhi (comando indiretto)
  logic [RIT:1] o_atteso;                      // la richiesta in viaggio: la risposta arriva quando è in [RIT]

  // decodifica di un accesso OCL all'indirizzo a
  /* verilator lint_off UNUSEDSIGNAL */
  function automatic logic e_macch(input logic [31:0] a);
    return a[31:6] == 26'(OCL_MACCH >> 6) && a[1:0] == 2'b00;
  endfunction
  localparam logic [5:0] NESSUNO = 6'h3F;      // nessun registro sta qui: tutti sono a multipli di 4
  function automatic logic [5:0] basso(input logic [31:0] a);
    return a[31:6] == 26'(OCL_MACCH >> 6) && a[1:0] == 2'b00 || a[31:6] == 0 ? a[5:0] : NESSUNO;
  endfunction
  /* verilator lint_on UNUSEDSIGNAL */

  always_comb begin
    ocl_awready = !aw_ok && !rst;
    ocl_wready = !w_ok && !rst;
    ocl_arready = !ar_ok && !rst;
    ocl_bvalid = os == O_BRESP;
    ocl_bresp = 2'b00;
    ocl_rvalid = os == O_RRESP;
    ocl_rdata = o_rdata;
    ocl_rresp = 2'b00;
  end

  // la richiesta alla porta dell'OCL dura un ciclo (in O_PORTA) ed è sempre servita (priorità)
  logic        o_q_we;
  logic [31:0] o_q_addr;
  logic [63:0] o_q_wd;
  always_comb begin
    o_req = os == O_PORTA; o_we = o_q_we; o_addr = o_q_addr; o_wd = o_q_wd;
  end

  always_comb begin
    err_set = '0;
    err_spegni = '0;
    parola_scritta = ps == P_WCORSIE && w_corsia_va && p_grant;
    if (ps == P_WCORSIE && p_dentro && !p_piena[0] && !p_vuota[0]) err_set[0] = 1'b1;
    if (ps == P_WCORSIE && !p_cattivo && p_fuori && !p_vuota[0]) err_set[1] = 1'b1;
    if (ps == P_RCORSIE && p_chiede && !p_cattivo && p_fuori) err_set[1] = 1'b1;
    if (ps == P_LIBERO && pcis_awvalid && (pcis_awburst != INCR || pcis_awsize != SIZE64)) err_set[3] = 1'b1;
    if (ps == P_LIBERO && !pcis_awvalid && pcis_arvalid && (pcis_arburst != INCR || pcis_arsize != SIZE64))
      err_set[3] = 1'b1;
    if (os == O_LIBERO && aw_ok && w_ok && !aw_macch && aw_a == OCL_ERRORI[5:0]) err_spegni = w_d[4:0];
    rst_core_va = os == O_LIBERO && aw_ok && w_ok && !aw_macch && aw_a == OCL_RST_CORE[5:0] && w_d[0];
    if (rst_core && h_tocca) err_set[4] = 1'b1;
    if (rst_core_va && (h_tocca || h_in_viaggio != 0 || p_scrittura_in_corso)) err_set[4] = 1'b1;
    // `avvio` dall'OCL con una scrittura PCIS non finita: rifiutato
    if (os == O_LIBERO && aw_ok && w_ok && p_scrittura_in_corso &&
        ((aw_macch && e_avvio(32'h8000_0000 | 32'(aw_a[5:2]))) ||
         (!aw_macch && aw_a == OCL_IND_CMD[5:0] && w_d[0] && e_avvio(ind_addr))))
      err_set[2] = 1'b1;
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      os <= O_LIBERO; aw_ok <= 1'b0; w_ok <= 1'b0; ar_ok <= 1'b0; rst_core <= 1'b0;
      ind_addr <= '0; ind_wlo <= '0; ind_whi <= '0; ind_rlo <= '0; ind_rhi <= '0; o_rdata <= '0;
      o_q_we <= 1'b0; o_q_addr <= '0; o_q_wd <= '0; o_cmd_lettura <= 1'b0; o_scrive <= 1'b0; o_atteso <= '0;
    end else begin
      o_atteso <= {o_atteso[RIT-1:1], o_req};
      if (ocl_awvalid && ocl_awready) begin aw_ok <= 1'b1; aw_a <= basso(ocl_awaddr); aw_macch <= e_macch(ocl_awaddr); end
      if (ocl_wvalid && ocl_wready) begin w_ok <= 1'b1; w_d <= ocl_wdata; end
      if (ocl_arvalid && ocl_arready) begin ar_ok <= 1'b1; ar_a <= basso(ocl_araddr); ar_macch <= e_macch(ocl_araddr); end
      unique case (os)
        O_LIBERO:
          if (aw_ok && w_ok) begin                     // le scritture prima delle letture
            o_scrive <= 1'b1;
            o_cmd_lettura <= 1'b0;
            os <= O_BRESP;
            if (aw_macch) begin
              o_q_we <= 1'b1; o_q_addr <= 32'h8000_0000 | 32'(aw_a[5:2]); o_q_wd <= {32'b0, w_d};
              if (!(p_scrittura_in_corso && e_avvio(32'h8000_0000 | 32'(aw_a[5:2])))) os <= O_PORTA;
            end else unique case (aw_a)
              OCL_IND_ADDR[5:0]: ind_addr <= w_d;
              OCL_IND_WLO[5:0]: ind_wlo <= w_d;
              OCL_IND_WHI[5:0]: ind_whi <= w_d;
              OCL_RST_CORE[5:0]: rst_core <= w_d[0];
              OCL_IND_CMD[5:0]: begin
                o_q_we <= w_d[0]; o_q_addr <= ind_addr; o_q_wd <= {ind_whi, ind_wlo};
                o_cmd_lettura <= !w_d[0];
                if (!(w_d[0] && p_scrittura_in_corso && e_avvio(ind_addr))) os <= O_PORTA;
              end
              default: ;                               // errori: spenti sopra (err_spegni); altro: niente
            endcase
          end else if (ar_ok) begin
            o_scrive <= 1'b0;
            os <= O_RRESP;
            if (ar_macch) begin
              o_q_we <= 1'b0; o_q_addr <= 32'h8000_0000 | 32'(ar_a[5:2]);
              o_cmd_lettura <= 1'b0;
              os <= O_PORTA;
            end else unique case (ar_a)
              OCL_ID[5:0]: o_rdata <= ID;
              OCL_VERSIONE[5:0]: o_rdata <= VERSIONE;
              OCL_ERRORI[5:0]: o_rdata <= {27'b0, err};
              OCL_PAROLE[5:0]: o_rdata <= parole;
              OCL_IND_ADDR[5:0]: o_rdata <= ind_addr;
              OCL_IND_WLO[5:0]: o_rdata <= ind_wlo;
              OCL_IND_WHI[5:0]: o_rdata <= ind_whi;
              OCL_IND_RLO[5:0]: o_rdata <= ind_rlo;
              OCL_IND_RHI[5:0]: o_rdata <= ind_rhi;
              OCL_RST_CORE[5:0]: o_rdata <= {31'b0, rst_core};
              default: o_rdata <= '0;
            endcase
          end
        O_PORTA: os <= O_RISPOSTA;                     // richiesta mandata in questo ciclo
        O_RISPOSTA: if (o_atteso[RIT]) begin           // h_ack e h_rd di questa richiesta
          if (o_cmd_lettura) begin ind_rlo <= h_rd[31:0]; ind_rhi <= h_rd[63:32]; end
          if (!o_scrive) o_rdata <= h_rd[31:0];
          os <= o_scrive ? O_BRESP : O_RRESP;
        end
        O_BRESP:
          if (ocl_bready) begin aw_ok <= 1'b0; w_ok <= 1'b0; os <= O_LIBERO; end
        O_RRESP:
          if (ocl_rready) begin ar_ok <= 1'b0; os <= O_LIBERO; end
        default: os <= O_LIBERO;
      endcase
    end
  end

  // h_ack qui non si usa: la risposta arriva sempre RIT cicli dopo la richiesta
  /* verilator lint_off UNUSEDSIGNAL */
  wire _non_usato = &{1'b0, h_ack, pcis_awaddr[5:0], pcis_araddr[5:0]};
  /* verilator lint_on UNUSEDSIGNAL */
endmodule

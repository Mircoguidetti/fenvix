// Scambio fra FPGA avviato dalle FPGA, attraverso la memoria dell'host (PCIM). Un modulo per FPGA, fra la macchina e il bus.
// Contratto (formato, porte, registri): docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Progetto: PROGETTO-scambio.md, stessa cartella.
//
// Qui: registri e contatori, ciò che la FPGA manda a sé stessa (torna indietro senza passare dal bus), unione delle due uscite.
// `rst` solo a bus fermo: per fermarsi si spegne (registro 2) e si aspetta `fermo`.
module fnxs_scambio #(
  parameter int BB = 9,                    // log2 delle righe di ognuno dei due buffer
  parameter int BS = 18,                   // errore 6: 2-3 volte 2^BS cicli senza andare avanti
  parameter logic [23:0] POS0 = '0         // prima posizione negli anelli: diversa da 0 solo nelle prove
) (
  input  logic         clk, rst,
  // dalla macchina
  input  logic         tx_v, output logic tx_pronto,
  input  logic [7:0]   tx_a, input logic [15:0] tx_lotto, tx_corsa, input logic [31:0] tx_k,
  input  logic [7:0]   tx_riga, input logic tx_ultima, input logic [511:0] tx_d,
  input  logic         cr_v, output logic cr_pronto, input logic [7:0] cr_a, input logic [15:0] cr_lotto,
  // alla macchina
  output logic         rx_v, input logic rx_pronto,
  output logic [15:0]  rx_lotto, rx_corsa, output logic [31:0] rx_k,
  output logic [7:0]   rx_riga, output logic rx_ultima, output logic [511:0] rx_d,
  output logic         cred_v, output logic [15:0] cred_lotto,
  // registri: una richiesta per ciclo, risposta al ciclo dopo
  input  logic         c_req, c_we, input logic [6:0] c_addr, input logic [31:0] c_wd, output logic [31:0] c_rd,
  // AXI4 verso la shell (PCIM). AxSIZE = 6, AxBURST = INCR, il resto a 0
  output logic         m_awvalid, input logic m_awready, output logic [15:0] m_awid,
  output logic [63:0]  m_awaddr, output logic [7:0] m_awlen, output logic [2:0] m_awsize, output logic [1:0] m_awburst,
  output logic         m_wvalid, input logic m_wready,
  output logic [511:0] m_wdata, output logic [63:0] m_wstrb, output logic m_wlast,
  input  logic         m_bvalid, output logic m_bready, input logic [15:0] m_bid, input logic [1:0] m_bresp,
  output logic         m_arvalid, input logic m_arready, output logic [15:0] m_arid,
  output logic [63:0]  m_araddr, output logic [7:0] m_arlen, output logic [2:0] m_arsize, output logic [1:0] m_arburst,
  input  logic         m_rvalid, output logic m_rready, input logic [15:0] m_rid,
  input  logic [511:0] m_rdata, input logic [1:0] m_rresp, input logic m_rlast
);
  // ================================================================ registri
  logic        acceso, fermo, niente;
  logic [6:0]  errori;
  logic [2:0]  me;
  logic [3:0]  anello_a;
  logic [15:0] sessione, cadenza, attesa;
  logic [63:0] camp_mio;
  logic [8:0][63:0] an_scrivo, an_leggo, camp;
  logic [8:0]  attivo_r;
  logic [7:0][31:0] conta;
  // me stesso non è un partecipante (contratto, regola 6)
  logic [8:0]  attivo;
  always_comb begin attivo = attivo_r; attivo[{1'b0, me}] = 1'b0; end

  wire       quieto_m, quieto_r;
  wire [6:0] eventi_e;                     // errori 1-6 in questo ciclo
  wire [7:0] eventi_n;                     // contatori
  assign eventi_e[0] = 1'b0;
  wire       scrivi = c_req && c_we;
  wire       sempre = c_addr == 7'd2 || c_addr == 7'd4 || c_addr == 7'd7;   // si possono scrivere anche da acceso
  wire       accendi = scrivi && c_addr == 7'd2 && c_wd[0] && !acceso;
  wire       no = (scrivi && !sempre && acceso) || (accendi && !fermo);
  wire [3:0] c_p = c_addr[6:3] - 4'd4;     // 32 + 8p
  wire       c_part = c_addr[6:3] >= 4'd4 && c_p <= 4'd8;
  always_ff @(posedge clk) begin
    fermo <= !rst && !acceso && !accendi && quieto_m && quieto_r;
    errori <= (errori & ~(scrivi && c_addr == 7'd4 ? c_wd[6:0] : 7'd0)) | eventi_e | {6'd0, no};
    for (int i = 0; i < 8; i++) if (eventi_n[i]) conta[i] <= conta[i] + 32'd1;
    if (scrivi && !no) begin
      case (c_addr)
        7'd2: begin
          acceso <= c_wd[0];
          if (accendi) begin errori <= '0; conta <= '0; end
        end
        7'd5: begin me <= c_wd[2:0]; anello_a <= c_wd[11:8]; end
        7'd6: sessione <= c_wd[15:0];
        7'd7: begin cadenza <= c_wd[15:0]; attesa <= c_wd[31:16]; end
        7'd8: camp_mio[31:0] <= c_wd;
        7'd9: camp_mio[63:32] <= c_wd;
        default: if (c_part) case (c_addr[2:0])
          3'd0: an_scrivo[c_p][31:0] <= c_wd;
          3'd1: an_scrivo[c_p][63:32] <= c_wd;
          3'd2: an_leggo[c_p][31:0] <= c_wd;
          3'd3: an_leggo[c_p][63:32] <= c_wd;
          3'd4: camp[c_p][31:0] <= c_wd;
          3'd5: camp[c_p][63:32] <= c_wd;
          3'd6: attivo_r[c_p] <= c_wd[0];
          default: ;
        endcase
      endcase
    end
    if (rst) begin
      acceso <= 1'b0; errori <= '0; conta <= '0; me <= '0; anello_a <= 4'd11; sessione <= '0; cadenza <= 16'd48; attesa <= 16'd64;
      attivo_r <= '0;
    end
  end
  always_ff @(posedge clk) if (c_req) begin
    c_rd <= '0;
    case (c_addr)
      7'd0: c_rd <= 32'h464E_5853;
      7'd1: c_rd <= 32'd1;
      7'd2: c_rd <= {31'd0, acceso};
      7'd3: c_rd <= {29'd0, niente, fermo, acceso};
      7'd4: c_rd <= {25'd0, errori};
      7'd5: c_rd <= {20'd0, anello_a, 5'd0, me};
      7'd6: c_rd <= {16'd0, sessione};
      7'd7: c_rd <= {attesa, cadenza};
      7'd8: c_rd <= camp_mio[31:0];
      7'd9: c_rd <= camp_mio[63:32];
      default:
        if (c_addr[6:3] == 4'd2) c_rd <= conta[c_addr[2:0]];
        else if (c_part) case (c_addr[2:0])
          3'd0: c_rd <= an_scrivo[c_p][31:0];
          3'd1: c_rd <= an_scrivo[c_p][63:32];
          3'd2: c_rd <= an_leggo[c_p][31:0];
          3'd3: c_rd <= an_leggo[c_p][63:32];
          3'd4: c_rd <= camp[c_p][31:0];
          3'd5: c_rd <= camp[c_p][63:32];
          3'd6: c_rd <= {31'd0, attivo_r[c_p]};
          default: ;
        endcase
    endcase
  end

  // ================================================================ a me stesso: una fila corta di righe, e i crediti
  localparam int LL = 4;
  localparam int BO = 512 + 1 + 8 + 32 + 16 + 16;
  wire           tx_mio = tx_a == {5'd0, me};
  wire           cr_mio = cr_a == {5'd0, me};
  wire           m_tx_pronto, m_cr_pronto;
  logic          l_posto;
  logic [BO-1:0] lf [0:(1<<LL)-1];
  logic [LL:0]   lw, lr;
  wire           mio_v, mio_ultima;
  wire [15:0]    mio_lotto, mio_corsa;
  wire [31:0]    mio_k;
  wire [7:0]     mio_riga;
  wire [511:0]   mio_d;
  wire           l_prende;
  assign tx_pronto = acceso && m_tx_pronto && l_posto;
  always_ff @(posedge clk) begin
    l_posto <= acceso && (lw - lr) < (LL+1)'((1 << LL) - 4);
    if (mio_v) lf[lw[LL-1:0]] <= {mio_corsa, mio_lotto, mio_k, mio_riga, mio_ultima, mio_d};
    if (rst || !acceso) begin lw <= '0; lr <= '0; end
    else begin
      if (mio_v) lw <= lw + 1'b1;
      if (l_prende) lr <= lr + 1'b1;
    end
  end

  // ================================================================ chi manda e chi riceve
  wire [8:0][23:0] letto_da, coda_da, letto_mio;
  wire         m_niente;
  wire         o_v, o_pronto, o_ultima, rc_v;
  wire [15:0]  o_lotto, o_corsa, rc_lotto;
  wire [31:0]  o_k;
  wire [7:0]   o_riga;
  wire [511:0] o_d;
  wire         cr_locale = acceso && cr_v && cr_mio;
  assign cr_pronto = acceso && (cr_mio || m_cr_pronto);
  fnxs_manda #(.BB(BB), .POS0(POS0)) manda (
    .clk, .rst, .acceso, .quieto(quieto_m), .niente(m_niente),
    .me, .anello_a, .sessione, .attivo, .attesa, .anello(an_scrivo), .camp,
    .tx_v(tx_v && tx_pronto), .tx_pronto(m_tx_pronto), .tx_mio, .tx_a, .tx_riga, .tx_lotto, .tx_corsa, .tx_k, .tx_ultima, .tx_d,
    .mio_v, .mio_lotto, .mio_corsa, .mio_k, .mio_riga, .mio_ultima, .mio_d,
    .cr_v(cr_v && !cr_mio), .cr_pronto(m_cr_pronto), .cr_a, .cr_lotto,
    .letto_da, .coda_da, .letto_mio,
    .e_bresp(eventi_e[1]), .e_spento(eventi_e[3]), .e_lotto(eventi_e[4]),
    .n_messaggio(eventi_n[0]), .n_riga(eventi_n[1]), .n_soli(eventi_n[2]), .n_campanello(eventi_n[3]), .n_pieno(eventi_n[7]),
    .m_awvalid, .m_awready, .m_awaddr, .m_awlen, .m_wvalid, .m_wready, .m_wdata, .m_wstrb, .m_wlast, .m_bvalid, .m_bresp);
  fnxs_ricevi #(.BB(BB), .BS(BS), .POS0(POS0)) ricevi (
    .clk, .rst, .acceso, .quieto(quieto_r),
    .me, .anello_a, .sessione, .attivo, .cadenza, .camp_mio, .anello(an_leggo),
    .letto_da, .coda_da, .letto_mio,
    .o_v, .o_pronto, .o_lotto, .o_corsa, .o_k, .o_riga, .o_ultima, .o_d,
    .cred_v(rc_v), .cred_pronto(!cr_locale), .cred_lotto(rc_lotto),
    .e_rresp(eventi_e[2]), .e_camp(eventi_e[5]), .e_fermo(eventi_e[6]),
    .n_messaggio(eventi_n[4]), .n_riga(eventi_n[5]), .n_rilettura(eventi_n[6]),
    .m_arvalid, .m_arready, .m_araddr, .m_arlen, .m_arid(m_arid[4:0]),
    .m_rvalid, .m_rid(m_rid[4:0]), .m_rdata, .m_rresp, .m_rlast);
  always_ff @(posedge clk) niente <= acceso && m_niente && lw == lr;

  // ================================================================ unione: prima quello che viene da me stesso (è poco: la fermata)
  wire rx_libero = !rx_v || rx_pronto;
  assign l_prende = rx_libero && lw != lr;
  assign o_pronto = rx_libero && lw == lr;
  always_ff @(posedge clk) begin
    if (rst || !acceso) begin rx_v <= 1'b0; cred_v <= 1'b0; end
    else begin
      if (rx_libero) rx_v <= lw != lr || o_v;
      cred_v <= cr_locale || rc_v;
    end
    if (rx_libero) {rx_corsa, rx_lotto, rx_k, rx_riga, rx_ultima, rx_d} <=
      lw != lr ? lf[lr[LL-1:0]] : {o_corsa, o_lotto, o_k, o_riga, o_ultima, o_d};
    cred_lotto <= cr_locale ? cr_lotto : rc_lotto;
  end

  // ================================================================ parti fisse del bus
  assign m_awid = 16'd0; assign m_awsize = 3'd6; assign m_awburst = 2'd1; assign m_bready = 1'b1;
  assign m_arid[15:5] = '0; assign m_arsize = 3'd6; assign m_arburst = 2'd1; assign m_rready = 1'b1;
  /* verilator lint_off UNUSEDSIGNAL */ wire inutili = &{1'b0, m_bid, m_rid[15:5]}; /* verilator lint_on UNUSEDSIGNAL */
endmodule

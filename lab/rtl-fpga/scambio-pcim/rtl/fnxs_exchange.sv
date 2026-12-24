// Exchange between FPGAs, started by the FPGAs, through the memory of the host (PCIM). One module per FPGA, between the machine and the bus.
// Contract (format, ports, registers): docs/rtl-fpga/scambio-pcim/SCAMBIO.md. Design: PROGETTO-scambio.md, same folder.
//
// Here: registers and counters, what the FPGA sends to itself (it turns back without going over the bus), merge of the two outputs.
// `rst` only with the bus stopped: to stop, turn it off (register 2) and wait for `stopped`.
module fnxs_exchange #(
  parameter int BB = 9,                    // log2 of the lines of each of the two buffers
  parameter int BS = 18,                   // error 6: 2-3 times 2^BS cycles without moving on
  parameter logic [23:0] POS0 = '0         // first position in the rings: not 0 only in the tests
) (
  input  logic         clk, rst,
  // from the machine
  input  logic         tx_v, output logic tx_pronto,
  input  logic [7:0]   tx_a, input logic [15:0] tx_lotto, tx_corsa, input logic [31:0] tx_k,
  input  logic [7:0]   tx_riga, input logic tx_ultima, input logic [511:0] tx_d,
  input  logic         cr_v, output logic cr_pronto, input logic [7:0] cr_a, input logic [15:0] cr_lotto,
  // to the machine
  output logic         rx_v, input logic rx_pronto,
  output logic [15:0]  rx_lotto, rx_corsa, output logic [31:0] rx_k,
  output logic [7:0]   rx_riga, output logic rx_ultima, output logic [511:0] rx_d,
  output logic         cred_v, output logic [15:0] cred_lotto,
  // registers: one request per cycle, answer on the next cycle
  input  logic         c_req, c_we, input logic [6:0] c_addr, input logic [31:0] c_wd, output logic [31:0] c_rd,
  // AXI4 to the shell (PCIM). AxSIZE = 6, AxBURST = INCR, the rest at 0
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
  // ================================================================ registers
  logic        on, stopped, idle;
  logic [6:0]  errors;
  logic [2:0]  me;
  logic [3:0]  ring_a;
  logic [15:0] session, cadence, credit_wait;
  logic [63:0] my_bell;
  logic [8:0][63:0] ring_write, ring_read, bell;
  logic [8:0]  active_r;
  logic [7:0][31:0] counters;
  // I am not a participant myself (contract, rule 6)
  logic [8:0]  active;
  always_comb begin active = active_r; active[{1'b0, me}] = 1'b0; end

  wire       quiet_m, quiet_r;
  wire [6:0] events_e;                     // errors 1-6 in this cycle
  wire [7:0] events_n;                     // counters
  assign events_e[0] = 1'b0;
  wire       write = c_req && c_we;
  wire       always_ok = c_addr == 7'd2 || c_addr == 7'd4 || c_addr == 7'd7;   // these can be written also when on
  wire       turn_on = write && c_addr == 7'd2 && c_wd[0] && !on;
  wire       refused = (write && !always_ok && on) || (turn_on && !stopped);
  wire [3:0] c_p = c_addr[6:3] - 4'd4;     // 32 + 8p
  wire       c_part = c_addr[6:3] >= 4'd4 && c_p <= 4'd8;
  always_ff @(posedge clk) begin
    stopped <= !rst && !on && !turn_on && quiet_m && quiet_r;
    errors <= (errors & ~(write && c_addr == 7'd4 ? c_wd[6:0] : 7'd0)) | events_e | {6'd0, refused};
    for (int i = 0; i < 8; i++) if (events_n[i]) counters[i] <= counters[i] + 32'd1;
    if (write && !refused) begin
      case (c_addr)
        7'd2: begin
          on <= c_wd[0];
          if (turn_on) begin errors <= '0; counters <= '0; end
        end
        7'd5: begin me <= c_wd[2:0]; ring_a <= c_wd[11:8]; end
        7'd6: session <= c_wd[15:0];
        7'd7: begin cadence <= c_wd[15:0]; credit_wait <= c_wd[31:16]; end
        7'd8: my_bell[31:0] <= c_wd;
        7'd9: my_bell[63:32] <= c_wd;
        default: if (c_part) case (c_addr[2:0])
          3'd0: ring_write[c_p][31:0] <= c_wd;
          3'd1: ring_write[c_p][63:32] <= c_wd;
          3'd2: ring_read[c_p][31:0] <= c_wd;
          3'd3: ring_read[c_p][63:32] <= c_wd;
          3'd4: bell[c_p][31:0] <= c_wd;
          3'd5: bell[c_p][63:32] <= c_wd;
          3'd6: active_r[c_p] <= c_wd[0];
          default: ;
        endcase
      endcase
    end
    if (rst) begin
      on <= 1'b0; errors <= '0; counters <= '0; me <= '0; ring_a <= 4'd11; session <= '0; cadence <= 16'd48; credit_wait <= 16'd64;
      active_r <= '0;
    end
  end
  always_ff @(posedge clk) if (c_req) begin
    c_rd <= '0;
    case (c_addr)
      7'd0: c_rd <= 32'h464E_5853;
      7'd1: c_rd <= 32'd1;
      7'd2: c_rd <= {31'd0, on};
      7'd3: c_rd <= {29'd0, idle, stopped, on};
      7'd4: c_rd <= {25'd0, errors};
      7'd5: c_rd <= {20'd0, ring_a, 5'd0, me};
      7'd6: c_rd <= {16'd0, session};
      7'd7: c_rd <= {credit_wait, cadence};
      7'd8: c_rd <= my_bell[31:0];
      7'd9: c_rd <= my_bell[63:32];
      default:
        if (c_addr[6:3] == 4'd2) c_rd <= counters[c_addr[2:0]];
        else if (c_part) case (c_addr[2:0])
          3'd0: c_rd <= ring_write[c_p][31:0];
          3'd1: c_rd <= ring_write[c_p][63:32];
          3'd2: c_rd <= ring_read[c_p][31:0];
          3'd3: c_rd <= ring_read[c_p][63:32];
          3'd4: c_rd <= bell[c_p][31:0];
          3'd5: c_rd <= bell[c_p][63:32];
          3'd6: c_rd <= {31'd0, active_r[c_p]};
          default: ;
        endcase
    endcase
  end

  // ================================================================ to myself: a short queue of lines, and the credits
  localparam int LL = 4;
  localparam int BO = 512 + 1 + 8 + 32 + 16 + 16;
  wire           tx_self = tx_a == {5'd0, me};
  wire           cr_self = cr_a == {5'd0, me};
  wire           m_tx_ready, m_cr_ready;
  logic          l_room;
  logic [BO-1:0] lf [0:(1<<LL)-1];
  logic [LL:0]   lw, lr;
  wire           self_v, self_last;
  wire [15:0]    self_lot, self_run;
  wire [31:0]    self_k;
  wire [7:0]     self_line;
  wire [511:0]   self_d;
  wire           l_takes;
  assign tx_pronto = on && m_tx_ready && l_room;
  always_ff @(posedge clk) begin
    l_room <= on && (lw - lr) < (LL+1)'((1 << LL) - 4);
    if (self_v) lf[lw[LL-1:0]] <= {self_run, self_lot, self_k, self_line, self_last, self_d};
    if (rst || !on) begin lw <= '0; lr <= '0; end
    else begin
      if (self_v) lw <= lw + 1'b1;
      if (l_takes) lr <= lr + 1'b1;
    end
  end

  // ================================================================ the sender and the receiver
  wire [8:0][23:0] head_to, tail_to, head_from;
  wire         m_idle;
  wire         o_v, o_ready, o_last, rc_v;
  wire [15:0]  o_lot, o_run, rc_lot;
  wire [31:0]  o_k;
  wire [7:0]   o_line;
  wire [511:0] o_d;
  wire         cr_local = on && cr_v && cr_self;
  assign cr_pronto = on && (cr_self || m_cr_ready);
  fnxs_send #(.BB(BB), .POS0(POS0)) sender (
    .clk, .rst, .on, .quiet(quiet_m), .idle(m_idle),
    .me, .ring_a, .session, .active, .credit_wait, .ring(ring_write), .bell,
    .tx_v(tx_v && tx_pronto), .tx_pronto(m_tx_ready), .tx_self, .tx_a, .tx_riga, .tx_lotto, .tx_corsa, .tx_k, .tx_ultima, .tx_d,
    .self_v, .self_lot, .self_run, .self_k, .self_line, .self_last, .self_d,
    .cr_v(cr_v && !cr_self), .cr_pronto(m_cr_ready), .cr_a, .cr_lotto,
    .head_to, .tail_to, .head_from,
    .e_bresp(events_e[1]), .e_off(events_e[3]), .e_lot(events_e[4]),
    .n_message(events_n[0]), .n_line(events_n[1]), .n_credits_only(events_n[2]), .n_bell(events_n[3]), .n_full(events_n[7]),
    .m_awvalid, .m_awready, .m_awaddr, .m_awlen, .m_wvalid, .m_wready, .m_wdata, .m_wstrb, .m_wlast, .m_bvalid, .m_bresp);
  fnxs_receive #(.BB(BB), .BS(BS), .POS0(POS0)) receiver (
    .clk, .rst, .on, .quiet(quiet_r),
    .me, .ring_a, .session, .active, .cadence, .my_bell, .ring(ring_read),
    .head_to, .tail_to, .head_from,
    .o_v, .o_ready, .o_lot, .o_run, .o_k, .o_line, .o_last, .o_d,
    .cred_v(rc_v), .cred_pronto(!cr_local), .cred_lotto(rc_lot),
    .e_rresp(events_e[2]), .e_bell(events_e[5]), .e_stuck(events_e[6]),
    .n_message(events_n[4]), .n_line(events_n[5]), .n_reread(events_n[6]),
    .m_arvalid, .m_arready, .m_araddr, .m_arlen, .m_arid(m_arid[4:0]),
    .m_rvalid, .m_rid(m_rid[4:0]), .m_rdata, .m_rresp, .m_rlast);
  always_ff @(posedge clk) idle <= on && m_idle && lw == lr;

  // ================================================================ merge: first what comes from myself (it is little: the stop word)
  wire rx_free = !rx_v || rx_pronto;
  assign l_takes = rx_free && lw != lr;
  assign o_ready = rx_free && lw == lr;
  always_ff @(posedge clk) begin
    if (rst || !on) begin rx_v <= 1'b0; cred_v <= 1'b0; end
    else begin
      if (rx_free) rx_v <= lw != lr || o_v;
      cred_v <= cr_local || rc_v;
    end
    if (rx_free) {rx_corsa, rx_lotto, rx_k, rx_riga, rx_ultima, rx_d} <=
      lw != lr ? lf[lr[LL-1:0]] : {o_run, o_lot, o_k, o_line, o_last, o_d};
    cred_lotto <= cr_local ? cr_lotto : rc_lot;
  end

  // ================================================================ fixed parts of the bus
  assign m_awid = 16'd0; assign m_awsize = 3'd6; assign m_awburst = 2'd1; assign m_bready = 1'b1;
  assign m_arid[15:5] = '0; assign m_arsize = 3'd6; assign m_arburst = 2'd1; assign m_rready = 1'b1;
  /* verilator lint_off UNUSEDSIGNAL */ wire unused = &{1'b0, m_bid, m_rid[15:5]}; /* verilator lint_on UNUSEDSIGNAL */
endmodule

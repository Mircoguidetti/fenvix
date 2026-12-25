// Between the 250 MHz side (shell ports and exchange_shell, clk_f) and the core side (bridge and machine, clk_c). docs/rtl-fpga/cl-v4-clock/PIANO.md §3.
// Names: f_* is the 250 MHz side, c_* the core side.
//
// CROSSING = 0: only wires, the circuit is the one of cl-v4-exchange cycle by cycle (clk_c must be clk_f).
// CROSSING = 1: every group of signals goes through a queue (fnxk_fifo).
//   tx, cr       machine -> exchange
//   rx           exchange -> machine; the machine always takes, so rx_pronto falls only while the queue is full
//   cred         exchange -> machine, cannot wait: the core has at most 7 credits per lot under way (fnx4_passo.sv, `viaggio`), NLOT * 8 rows
//   OCL          one request at a time, as exchange_ocl_tap gives them. With every request goes one bit: a PCIS write is waiting or not finished
//                on this side, where the bridge cannot see it (it must refuse to start the cores then, CL.md rule 10)
//   PCIS         one request at a time, as the bridge does: a read never overtakes a write
// Register 0x34 (read only) is answered here: bit 0 core side up, bit 1 its clock was lost, bits 31-16 the frequency asked for, in 0.1 MHz.
// With the core clock missing the host still gets answers: OCL reads DEAD_VALUE (not the ID, not 0, every error bit of 0x08 set), PCIS an
// error response. A request answered so never reaches the bridge, or its answer from the bridge is thrown away.
module fnxk_crossing #(
  parameter int CROSSING = 1,
  parameter int MHZ10 = 2000,
  parameter int NLOT = 64,
  parameter int RETRY = 16                     // fnxk_control: only the bench has less
) (
  input  logic          clk_f, rst_f_n,
  input  logic          clk_c, output logic rst_c_n,
  input  logic          locked, output logic mmcm_rst,
  // OCL, from exchange_ocl_tap
  input  logic [31:0]   f_ocl_awaddr, input logic f_ocl_awvalid, output logic f_ocl_awready,
  input  logic [31:0]   f_ocl_wdata, input logic f_ocl_wvalid, output logic f_ocl_wready,
  output logic [1:0]    f_ocl_bresp, output logic f_ocl_bvalid, input logic f_ocl_bready,
  input  logic [31:0]   f_ocl_araddr, input logic f_ocl_arvalid, output logic f_ocl_arready,
  output logic [31:0]   f_ocl_rdata, output logic [1:0] f_ocl_rresp, output logic f_ocl_rvalid, input logic f_ocl_rready,
  output logic [31:0]   c_ocl_awaddr, output logic c_ocl_awvalid, input logic c_ocl_awready,
  output logic [31:0]   c_ocl_wdata, output logic c_ocl_wvalid, input logic c_ocl_wready,
  input  logic [1:0]    c_ocl_bresp, input logic c_ocl_bvalid, output logic c_ocl_bready,
  output logic [31:0]   c_ocl_araddr, output logic c_ocl_arvalid, input logic c_ocl_arready,
  input  logic [31:0]   c_ocl_rdata, input logic [1:0] c_ocl_rresp, input logic c_ocl_rvalid, output logic c_ocl_rready,
  output logic          c_write_ahead,         // with the OCL request in progress: a PCIS write was waiting or not finished
  // PCIS, from the shell
  input  logic [15:0]   f_awid, input logic [63:0] f_awaddr, input logic [7:0] f_awlen, input logic [2:0] f_awsize, input logic [1:0] f_awburst,
  input  logic          f_awvalid, output logic f_awready,
  input  logic [511:0]  f_wdata, input logic [63:0] f_wstrb, input logic f_wlast, input logic f_wvalid, output logic f_wready,
  output logic [15:0]   f_bid, output logic [1:0] f_bresp, output logic f_bvalid, input logic f_bready,
  input  logic [15:0]   f_arid, input logic [63:0] f_araddr, input logic [7:0] f_arlen, input logic [2:0] f_arsize, input logic [1:0] f_arburst,
  input  logic          f_arvalid, output logic f_arready,
  output logic [15:0]   f_rid, output logic [511:0] f_rdata, output logic [1:0] f_rresp, output logic f_rlast, f_rvalid, input logic f_rready,
  output logic [15:0]   c_awid, output logic [63:0] c_awaddr, output logic [7:0] c_awlen, output logic [2:0] c_awsize, output logic [1:0] c_awburst,
  output logic          c_awvalid, input logic c_awready,
  output logic [511:0]  c_wdata, output logic [63:0] c_wstrb, output logic c_wlast, output logic c_wvalid, input logic c_wready,
  input  logic [15:0]   c_bid, input logic [1:0] c_bresp, input logic c_bvalid, output logic c_bready,
  output logic [15:0]   c_arid, output logic [63:0] c_araddr, output logic [7:0] c_arlen, output logic [2:0] c_arsize, output logic [1:0] c_arburst,
  output logic          c_arvalid, input logic c_arready,
  input  logic [15:0]   c_rid, input logic [511:0] c_rdata, input logic [1:0] c_rresp, input logic c_rlast, c_rvalid, output logic c_rready,
  // machine and exchange
  input  logic          c_rst_core,            // register 0x30, bit 0
  input  logic          c_tx_v, output logic c_tx_pronto, input logic [7:0] c_tx_a, input logic [15:0] c_tx_lotto, c_tx_corsa,
  input  logic [31:0]   c_tx_k, input logic [7:0] c_tx_riga, input logic c_tx_ultima, input logic [511:0] c_tx_d,
  output logic          f_tx_v, input logic f_tx_pronto, output logic [7:0] f_tx_a, output logic [15:0] f_tx_lotto, f_tx_corsa,
  output logic [31:0]   f_tx_k, output logic [7:0] f_tx_riga, output logic f_tx_ultima, output logic [511:0] f_tx_d,
  input  logic          c_cr_v, output logic c_cr_pronto, input logic [7:0] c_cr_a, input logic [15:0] c_cr_lotto,
  output logic          f_cr_v, input logic f_cr_pronto, output logic [7:0] f_cr_a, output logic [15:0] f_cr_lotto,
  input  logic          f_rx_v, output logic f_rx_pronto, input logic [15:0] f_rx_lotto, f_rx_corsa, input logic [31:0] f_rx_k,
  input  logic [7:0]    f_rx_riga, input logic f_rx_ultima, input logic [511:0] f_rx_d,
  output logic          c_rx_v, output logic [15:0] c_rx_lotto, c_rx_corsa, output logic [31:0] c_rx_k,
  output logic [7:0]    c_rx_riga, output logic c_rx_ultima, output logic [511:0] c_rx_d,
  input  logic          f_cred_v, input logic [15:0] f_cred_lotto,
  output logic          c_cred_v, output logic [15:0] c_cred_lotto
);
  if (CROSSING == 0) begin : g_wires
    assign rst_c_n = rst_f_n;
    assign mmcm_rst = 1'b0;
    assign c_write_ahead = 1'b0;
    assign {c_ocl_awaddr, c_ocl_awvalid, c_ocl_wdata, c_ocl_wvalid, c_ocl_araddr, c_ocl_arvalid} =
           {f_ocl_awaddr, f_ocl_awvalid, f_ocl_wdata, f_ocl_wvalid, f_ocl_araddr, f_ocl_arvalid};
    assign {f_ocl_awready, f_ocl_wready, f_ocl_arready} = {c_ocl_awready, c_ocl_wready, c_ocl_arready};
    assign {f_ocl_bresp, f_ocl_bvalid, f_ocl_rdata, f_ocl_rresp, f_ocl_rvalid} = {c_ocl_bresp, c_ocl_bvalid, c_ocl_rdata, c_ocl_rresp, c_ocl_rvalid};
    assign {c_ocl_bready, c_ocl_rready} = {f_ocl_bready, f_ocl_rready};
    assign {c_awid, c_awaddr, c_awlen, c_awsize, c_awburst, c_awvalid} = {f_awid, f_awaddr, f_awlen, f_awsize, f_awburst, f_awvalid};
    assign {c_arid, c_araddr, c_arlen, c_arsize, c_arburst, c_arvalid} = {f_arid, f_araddr, f_arlen, f_arsize, f_arburst, f_arvalid};
    assign {c_wdata, c_wstrb, c_wlast, c_wvalid} = {f_wdata, f_wstrb, f_wlast, f_wvalid};
    assign {f_awready, f_arready, f_wready} = {c_awready, c_arready, c_wready};
    assign {f_bid, f_bresp, f_bvalid} = {c_bid, c_bresp, c_bvalid};
    assign {f_rid, f_rdata, f_rresp, f_rlast, f_rvalid} = {c_rid, c_rdata, c_rresp, c_rlast, c_rvalid};
    assign {c_bready, c_rready} = {f_bready, f_rready};
    assign {f_tx_v, f_tx_a, f_tx_lotto, f_tx_corsa, f_tx_k, f_tx_riga, f_tx_ultima, f_tx_d} =
           {c_tx_v, c_tx_a, c_tx_lotto, c_tx_corsa, c_tx_k, c_tx_riga, c_tx_ultima, c_tx_d};
    assign {f_cr_v, f_cr_a, f_cr_lotto} = {c_cr_v, c_cr_a, c_cr_lotto};
    assign {c_tx_pronto, c_cr_pronto} = {f_tx_pronto, f_cr_pronto};
    assign {c_rx_v, c_rx_lotto, c_rx_corsa, c_rx_k, c_rx_riga, c_rx_ultima, c_rx_d} = {f_rx_v, f_rx_lotto, f_rx_corsa, f_rx_k, f_rx_riga, f_rx_ultima, f_rx_d};
    assign f_rx_pronto = 1'b1;
    assign {c_cred_v, c_cred_lotto} = {f_cred_v, f_cred_lotto};
    /* verilator lint_off UNUSEDSIGNAL */
    wire unused = &{1'b0, clk_f, clk_c, locked, c_rst_core};
    /* verilator lint_on UNUSEDSIGNAL */
  end else begin : g_queues
    localparam logic [31:0] STATUS = 32'h34, DEAD_VALUE = 32'hBAAD_C1DF;
    localparam logic [1:0] SLVERR = 2'b10;
    wire  rst_f = !rst_f_n;
    logic open, dead, lost, clr_f, rst_c;
    logic closed_c, clr_xc, closed_f;
    assign rst_c_n = !rst_c;
    // the reading ends of this side forget at once what they were showing: after a reset of the shell it is not an answer to anything. The
    // writing ends wait for CLEAR: a pointer that jumped now would make the core side, not yet in reset, take old rows again
    wire  rclr_f = rst_f || clr_f;
    fnxk_control #(.RETRY(RETRY)) u_control (.clk_f(clk_f), .rst_f(rst_f), .clk_c(clk_c), .locked(locked), .mmcm_rst(mmcm_rst),
                            .open(open), .dead(dead), .lost(lost), .clr_f(clr_f), .rst_c(rst_c));
    fnxk_flush u_flush (.clk_c(clk_c), .rst_c(rst_c), .rst_core(c_rst_core), .closed_c(closed_c), .clr_c(clr_xc), .clk_f(clk_f), .closed_f(closed_f));

    // ------------------------------------------------------------ machine and exchange
    localparam int TXW = 8 + 16 + 16 + 32 + 8 + 1 + 512, RXW = 16 + 16 + 32 + 8 + 1 + 512;
    wire  xopen_f = open && !closed_f;         // the four queues work, on the 250 side
    wire  xclr_f = clr_f || closed_f;
    logic tx_room, tx_v, cr_room, cr_v, rx_room, rx_v, cred_room, cred_v;
    assign c_tx_pronto = tx_room && !closed_c;
    assign c_cr_pronto = cr_room && !closed_c;
    assign f_tx_v = tx_v && xopen_f;
    assign f_cr_v = cr_v && xopen_f;
    assign f_rx_pronto = rx_room || !xopen_f;  // with the queues closed what arrives is thrown away, as the machine in reset does
    assign c_rx_v = rx_v && !closed_c;
    assign c_cred_v = cred_v && !closed_c;
    fnxk_fifo #(.W(TXW)) u_tx (
      .w_clk(clk_c), .w_clr(clr_xc), .w_valid(c_tx_v && !closed_c), .w_ready(tx_room),
      .w_data({c_tx_a, c_tx_lotto, c_tx_corsa, c_tx_k, c_tx_riga, c_tx_ultima, c_tx_d}),
      .r_clk(clk_f), .r_clr(rst_f || xclr_f), .r_open(xopen_f), .r_valid(tx_v), .r_ready(f_tx_pronto && xopen_f),
      .r_data({f_tx_a, f_tx_lotto, f_tx_corsa, f_tx_k, f_tx_riga, f_tx_ultima, f_tx_d}));
    fnxk_fifo #(.W(24)) u_cr (
      .w_clk(clk_c), .w_clr(clr_xc), .w_valid(c_cr_v && !closed_c), .w_ready(cr_room), .w_data({c_cr_a, c_cr_lotto}),
      .r_clk(clk_f), .r_clr(rst_f || xclr_f), .r_open(xopen_f), .r_valid(cr_v), .r_ready(f_cr_pronto && xopen_f), .r_data({f_cr_a, f_cr_lotto}));
    fnxk_fifo #(.W(RXW)) u_rx (
      .w_clk(clk_f), .w_clr(xclr_f), .w_valid(f_rx_v && xopen_f), .w_ready(rx_room),
      .w_data({f_rx_lotto, f_rx_corsa, f_rx_k, f_rx_riga, f_rx_ultima, f_rx_d}),
      .r_clk(clk_c), .r_clr(clr_xc), .r_open(!closed_c), .r_valid(rx_v), .r_ready(1'b1),
      .r_data({c_rx_lotto, c_rx_corsa, c_rx_k, c_rx_riga, c_rx_ultima, c_rx_d}));
    fnxk_fifo #(.W(16), .A($clog2(NLOT * 8))) u_cred (
      .w_clk(clk_f), .w_clr(xclr_f), .w_valid(f_cred_v && xopen_f), .w_ready(cred_room), .w_data(f_cred_lotto),
      .r_clk(clk_c), .r_clr(clr_xc), .r_open(!closed_c), .r_valid(cred_v), .r_ready(1'b1), .r_data(c_cred_lotto));
`ifndef SYNTHESIS
    always_ff @(posedge clk_f) if (rst_f_n && f_cred_v && xopen_f && !cred_room) $error("fnxk_crossing: the queue of the credits is full");
`endif
    /* verilator lint_off UNUSEDSIGNAL */
    wire unused = cred_room;
    /* verilator lint_on UNUSEDSIGNAL */

    // ------------------------------------------------------------ PCIS, 250 MHz side
    typedef enum logic [1:0] {P_FREE, P_WRITE, P_ANSWER, P_READ} pstate_t;
    pstate_t     ps;
    logic        p_dead;                       // this request was taken with the clock missing: not the bridge's
    logic [15:0] p_id;
    logic [7:0]  p_left;                       // reads: beats after this one
    logic        cmd_room, w_room, b_v, r_v, r_last;
    logic [15:0] b_id, r_id;
    logic [1:0]  b_resp, r_resp;
    logic [511:0] r_data;
    wire         p_takes = ps == P_FREE && !rst_f && (open || dead);
    wire         p_none = p_dead || dead;      // answered here
    wire         p_aw = f_awvalid && f_awready, p_ar = f_arvalid && f_arready;
    assign f_awready = p_takes;
    assign f_arready = p_takes && !f_awvalid;
    assign f_wready = ps == P_WRITE && (p_none || (open && w_room));
    // an answer of the bridge that is already in the output register is good, and may have been shown to the shell: it goes first
    assign f_bvalid = ps == P_ANSWER && (b_v || p_none);
    assign {f_bid, f_bresp} = b_v ? {b_id, b_resp} : {p_id, SLVERR};
    assign f_rvalid = ps == P_READ && (r_v || p_none);
    assign {f_rid, f_rdata, f_rresp, f_rlast} = r_v ? {r_id, r_data, r_resp, r_last} : {p_id, 512'('1), SLVERR, p_left == 0};
    always_ff @(posedge clk_f) begin
      if (rst_f) begin
        ps <= P_FREE; p_dead <= 1'b0;
      end else begin
        case (ps)
          P_FREE: begin
            p_dead <= dead;
            if (p_aw) begin ps <= P_WRITE; p_id <= f_awid; end
            else if (p_ar) begin ps <= P_READ; p_id <= f_arid; p_left <= f_arlen; end
          end
          P_WRITE: if (f_wvalid && f_wready && f_wlast) ps <= P_ANSWER;
          P_ANSWER: if (f_bready && f_bvalid) ps <= P_FREE;
          P_READ: if (f_rready && f_rvalid) begin
            p_left <= p_left - 1'b1;
            if (f_rlast) ps <= P_FREE;
          end
        endcase
      end
    end
    wire write_ahead = f_awvalid || ps == P_WRITE || ps == P_ANSWER;

    // ------------------------------------------------------------ PCIS, queues and core side
    logic         cmd_v, cmd_we;
    logic [15:0]  cmd_id;
    logic [63:0]  cmd_addr;
    logic [7:0]   cmd_len;
    logic [2:0]   cmd_size;
    logic [1:0]   cmd_burst;
    logic         b_room, r_room;
    fnxk_fifo #(.W(94)) u_cmd (
      .w_clk(clk_f), .w_clr(clr_f), .w_valid(open && (p_aw || p_ar)), .w_ready(cmd_room),
      .w_data(f_awvalid ? {1'b1, f_awid, f_awaddr, f_awlen, f_awsize, f_awburst} : {1'b0, f_arid, f_araddr, f_arlen, f_arsize, f_arburst}),
      .r_clk(clk_c), .r_clr(rst_c), .r_open(1'b1), .r_valid(cmd_v), .r_ready(cmd_we ? c_awready : c_arready),
      .r_data({cmd_we, cmd_id, cmd_addr, cmd_len, cmd_size, cmd_burst}));
    assign c_awvalid = cmd_v && cmd_we;
    assign c_arvalid = cmd_v && !cmd_we;
    assign {c_awid, c_awaddr, c_awlen, c_awsize, c_awburst} = {cmd_id, cmd_addr, cmd_len, cmd_size, cmd_burst};
    assign {c_arid, c_araddr, c_arlen, c_arsize, c_arburst} = {cmd_id, cmd_addr, cmd_len, cmd_size, cmd_burst};
    fnxk_fifo #(.W(577)) u_wdata (
      .w_clk(clk_f), .w_clr(clr_f), .w_valid(open && !p_dead && ps == P_WRITE && f_wvalid), .w_ready(w_room), .w_data({f_wdata, f_wstrb, f_wlast}),
      .r_clk(clk_c), .r_clr(rst_c), .r_open(1'b1), .r_valid(c_wvalid), .r_ready(c_wready), .r_data({c_wdata, c_wstrb, c_wlast}));
    fnxk_fifo #(.W(18)) u_b (
      .w_clk(clk_c), .w_clr(rst_c), .w_valid(c_bvalid), .w_ready(b_room), .w_data({c_bid, c_bresp}),
      .r_clk(clk_f), .r_clr(rclr_f), .r_open(open), .r_valid(b_v), .r_ready(ps == P_ANSWER && f_bready), .r_data({b_id, b_resp}));
    fnxk_fifo #(.W(531)) u_rdata (
      .w_clk(clk_c), .w_clr(rst_c), .w_valid(c_rvalid), .w_ready(r_room), .w_data({c_rid, c_rdata, c_rresp, c_rlast}),
      .r_clk(clk_f), .r_clr(rclr_f), .r_open(open), .r_valid(r_v), .r_ready(ps == P_READ && f_rready), .r_data({r_id, r_data, r_resp, r_last}));
    assign c_bready = b_room;
    assign c_rready = r_room;

    // ------------------------------------------------------------ OCL, 250 MHz side
    typedef enum logic [1:0] {O_FREE, O_WAIT, O_ANSWER} ostate_t;
    ostate_t     os;
    logic        o_we, ask_room, rsp_v;
    logic [31:0] o_data, rsp_data;
    logic [1:0]  o_resp, rsp_resp;
    wire         o_write = f_ocl_awvalid && f_ocl_wvalid, o_read = f_ocl_arvalid;
    wire         o_status = (o_write ? f_ocl_awaddr : f_ocl_araddr) == STATUS;
    wire         o_takes = os == O_FREE && (o_write || o_read) && (o_status || open || dead);
    wire         o_asks = o_takes && !o_status && open;
    assign f_ocl_awready = o_takes && o_write;
    assign f_ocl_wready = o_takes && o_write;
    assign f_ocl_arready = o_takes && !o_write;
    assign f_ocl_bvalid = os == O_ANSWER && o_we;
    assign f_ocl_rvalid = os == O_ANSWER && !o_we;
    assign f_ocl_bresp = o_resp;
    assign f_ocl_rresp = o_resp;
    assign f_ocl_rdata = o_data;
    always_ff @(posedge clk_f) begin
      if (rst_f) begin
        os <= O_FREE;
      end else case (os)
        O_FREE: if (o_takes) begin
          o_we <= o_write; o_resp <= 2'b00;
          o_data <= o_status ? {16'(MHZ10), 14'b0, lost, open} : DEAD_VALUE;
          os <= o_asks ? O_WAIT : O_ANSWER;
        end
        O_WAIT: if (rsp_v) begin o_data <= rsp_data; o_resp <= rsp_resp; os <= O_ANSWER; end
                else if (dead) begin o_data <= DEAD_VALUE; os <= O_ANSWER; end
        O_ANSWER: if (o_we ? f_ocl_bready : f_ocl_rready) os <= O_FREE;
        default: os <= O_FREE;
      endcase
    end

    // ------------------------------------------------------------ OCL, queues and core side
    logic        ask_v, ask_we, ask_ahead, ask_next, rsp_room;
    logic [31:0] ask_addr, ask_data;
    fnxk_fifo #(.W(66)) u_ask (
      .w_clk(clk_f), .w_clr(clr_f), .w_valid(o_asks), .w_ready(ask_room), .w_data({o_write, write_ahead, o_write ? f_ocl_awaddr : f_ocl_araddr, f_ocl_wdata}),
      .r_clk(clk_c), .r_clr(rst_c), .r_open(1'b1), .r_valid(ask_v), .r_ready(ask_next), .r_data({ask_we, ask_ahead, ask_addr, ask_data}));
    // the request stays in the output register of the queue until the bridge has answered; `sent`: address (and data) taken by the bridge
    // After a write of 1 in register 0x30 the bridge gets the next request only when the queues work again: so when the host has read 0x30 back,
    // whatever the frequencies, it may turn the exchange on. It cannot cut a request in half: the write that closes has been taken whole
    logic aw_sent, w_sent, ar_sent;
    wire  ask_goes = ask_v && !closed_c;
    assign c_ocl_awvalid = ask_goes && ask_we && !aw_sent;
    assign c_ocl_wvalid = ask_goes && ask_we && !w_sent;
    assign c_ocl_arvalid = ask_goes && !ask_we && !ar_sent;
    assign {c_ocl_awaddr, c_ocl_araddr, c_ocl_wdata} = {ask_addr, ask_addr, ask_data};
    assign c_write_ahead = ask_v && ask_we && ask_ahead;
    assign {c_ocl_bready, c_ocl_rready} = {rsp_room, rsp_room};
    assign ask_next = (c_ocl_bvalid || c_ocl_rvalid) && rsp_room;
    always_ff @(posedge clk_c) begin
      if (rst_c || ask_next) begin
        aw_sent <= 1'b0; w_sent <= 1'b0; ar_sent <= 1'b0;
      end else begin
        if (c_ocl_awvalid && c_ocl_awready) aw_sent <= 1'b1;
        if (c_ocl_wvalid && c_ocl_wready) w_sent <= 1'b1;
        if (c_ocl_arvalid && c_ocl_arready) ar_sent <= 1'b1;
      end
    end
    fnxk_fifo #(.W(34)) u_rsp (
      .w_clk(clk_c), .w_clr(rst_c), .w_valid(ask_next), .w_ready(rsp_room), .w_data({ask_we ? c_ocl_bresp : c_ocl_rresp, c_ocl_rdata}),
      .r_clk(clk_f), .r_clr(rclr_f), .r_open(open), .r_valid(rsp_v), .r_ready(os == O_WAIT), .r_data({rsp_resp, rsp_data}));
    /* verilator lint_off UNUSEDSIGNAL */
    wire unused_room = &{1'b0, cmd_room, ask_room};    // one request at a time: there is always room
    /* verilator lint_on UNUSEDSIGNAL */
  end
endmodule

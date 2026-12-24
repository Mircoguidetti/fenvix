// exchange_ocl_tap between a shell and a CL that do everything AXI4-Lite allows.
// Assumed: VALID stays up, with the same payload, until READY; a response comes only after both halves of its write, or the address of
// its read, have been taken (also in the same cycle). Nothing is assumed on how long anyone waits, except where a_*_time says so.
`ifndef WAIT
`define WAIT 2
`endif
module tap_props (
  input logic clk, rst,
  input logic [31:0] s_awaddr, s_wdata, s_araddr, input logic [3:0] s_wstrb,
  input logic s_awvalid, s_wvalid, s_bready, s_arvalid, s_rready,
  input logic m_awready, m_wready, m_bvalid, m_arready, m_rvalid, input logic [1:0] m_bresp, m_rresp, input logic [31:0] m_rdata, c_rd
);
  logic s_awready, s_wready, s_bvalid, s_arready, s_rvalid, m_awvalid, m_wvalid, m_bready, m_arvalid, m_rready, c_req, c_we;
  logic [1:0] s_bresp, s_rresp; logic [31:0] s_rdata, m_awaddr, m_wdata, m_araddr, c_wd; logic [3:0] m_wstrb; logic [6:0] c_addr;
  exchange_ocl_tap dut (.*);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);
  logic p_rst; always_ff @(posedge clk) p_rst <= rst;
  wire on = started && !p_rst && !rst;

  wire aw = s_awvalid && s_awready, w = s_wvalid && s_wready, b = s_bvalid && s_bready, ar = s_arvalid && s_arready, r = s_rvalid && s_rready;
  wire maw = m_awvalid && m_awready, mw = m_wvalid && m_wready, mb = m_bvalid && m_bready, mar = m_arvalid && m_arready, mr = m_rvalid && m_rready;

  // ---------------------------------------------------------------- the environment
  logic e_aw, e_w, e_b, e_ar, e_r; logic [31:0] e_awaddr, e_wdata, e_araddr, e_rdata; logic [3:0] e_wstrb; logic [1:0] e_bresp, e_rresp;
  always_ff @(posedge clk) begin
    e_aw <= !rst && s_awvalid && !s_awready; e_awaddr <= s_awaddr;
    e_w <= !rst && s_wvalid && !s_wready; e_wdata <= s_wdata; e_wstrb <= s_wstrb;
    e_ar <= !rst && s_arvalid && !s_arready; e_araddr <= s_araddr;
    e_b <= !rst && m_bvalid && !m_bready; e_bresp <= m_bresp;
    e_r <= !rst && m_rvalid && !m_rready; e_rdata <= m_rdata; e_rresp <= m_rresp;
  end
  logic c_aw, c_w, c_ar;                       // the CL has taken this half and has not answered yet
  always_ff @(posedge clk) begin
    c_aw <= !rst && (c_aw || maw) && !mb; c_w <= !rst && (c_w || mw) && !mb; c_ar <= !rst && (c_ar || mar) && !mr;
  end
  always_comb if (started && !p_rst) begin
    if (e_aw) assume (s_awvalid && s_awaddr == e_awaddr);
    if (e_w) assume (s_wvalid && s_wdata == e_wdata && s_wstrb == e_wstrb);
    if (e_ar) assume (s_arvalid && s_araddr == e_araddr);
    if (e_b) assume (m_bvalid && m_bresp == e_bresp);
    if (e_r) assume (m_rvalid && m_rdata == e_rdata && m_rresp == e_rresp);
    if (m_bvalid) assume ((c_aw || maw) && (c_w || mw));
    if (m_rvalid) assume (c_ar || mar);
  end

  // ---------------------------------------------------------------- the write in progress, as the shell knows it
  logic aw_in, w_in; logic [31:0] waddr, wdata; logic [3:0] wstrb;
  logic [1:0] n_maw, n_mw, n_creq; logic [1:0] got_bresp; logic got_b;
  wire  own_write = waddr[31:9] == 23'd1;      // 0x200-0x3FF
  always_ff @(posedge clk) begin
    if (rst || b) begin aw_in <= 1'b0; w_in <= 1'b0; n_maw <= '0; n_mw <= '0; n_creq <= '0; got_b <= 1'b0; end
    if (!rst) begin
      if (aw) begin aw_in <= 1'b1; waddr <= s_awaddr; end
      if (w) begin w_in <= 1'b1; wdata <= s_wdata; wstrb <= s_wstrb; end
      if (!b) begin n_maw <= n_maw + 2'(maw); n_mw <= n_mw + 2'(mw); n_creq <= n_creq + 2'(c_req && c_we); end
      if (mb) begin got_b <= 1'b1; got_bresp <= m_bresp; end
    end
  end
  always_comb if (on) begin
    a_one_aw: assert (!(aw && aw_in)); a_one_w: assert (!(w && w_in));
    if (m_awvalid) a_pass_aw: assert (aw_in && w_in && !own_write && m_awaddr == waddr && n_maw == 0);
    if (m_wvalid) a_pass_w: assert (aw_in && w_in && !own_write && m_wdata == wdata && m_wstrb == wstrb && n_mw == 0);
    if (c_req && c_we) a_own_w: assert (aw_in && w_in && own_write && wstrb == 4'hF && c_addr == waddr[8:2] && c_wd == wdata && n_creq == 0);
    if (s_bvalid) begin
      a_b_real: assert (aw_in && w_in);
      if (own_write) a_b_own: assert (s_bresp == 2'd0 && n_maw == 0 && n_mw == 0 && !got_b && n_creq == 2'(wstrb == 4'hF));
      else a_b_pass: assert (got_b && s_bresp == got_bresp && n_maw == 1 && n_mw == 1 && n_creq == 0);
    end
  end

  // ---------------------------------------------------------------- the read in progress
  logic ar_in, got_r, asked, own_p; logic [31:0] raddr, rdata; logic [1:0] n_mar, n_rreq, rresp;
  wire  own_read = raddr[31:9] == 23'd1;
  always_ff @(posedge clk) begin
    own_p <= c_req && !c_we;
    if (rst || r) begin ar_in <= 1'b0; got_r <= 1'b0; n_mar <= '0; n_rreq <= '0; end
    if (!rst) begin
      if (ar) begin ar_in <= 1'b1; raddr <= s_araddr; end
      if (!r) begin n_mar <= n_mar + 2'(mar); n_rreq <= n_rreq + 2'(c_req && !c_we); end
      if (mr) begin got_r <= 1'b1; rdata <= m_rdata; rresp <= m_rresp; end
      if (own_p) begin got_r <= 1'b1; rdata <= c_rd; rresp <= 2'd0; end      // the answer of the registers comes on the next cycle
    end
  end
  always_comb if (on) begin
    a_one_ar: assert (!(ar && ar_in));
    if (m_arvalid) a_pass_ar: assert (ar_in && !own_read && m_araddr == raddr && n_mar == 0);
    if (c_req && !c_we) a_own_r: assert (ar_in && own_read && c_addr == raddr[8:2] && n_rreq == 0);
    if (s_rvalid) a_r_data: assert (ar_in && got_r && s_rdata == rdata && s_rresp == rresp && n_mar == 2'(!own_read) && n_rreq == 2'(own_read));
  end

  // ---------------------------------------------------------------- order: the read after the writes already seen, before the later ones
  logic [2:0] shown;                           // writes seen by now (even one half only) and not answered: 0, 1, 2
  logic [1:0] before;                          // of those, how many go before the read
  always_comb shown = 3'((aw_in || w_in || s_awvalid || s_wvalid)) + 3'((aw_in && s_awvalid) || (w_in && s_wvalid));
  logic [1:0] done_after;                      // writes answered since the read was taken
  logic       pending;                         // read taken, its effect not seen yet
  wire        read_acts = (c_req && !c_we) || m_arvalid;
  wire        write_acts = (c_req && c_we) || m_awvalid || m_wvalid;
  always_ff @(posedge clk) begin
    if (rst) pending <= 1'b0;
    else if (ar) begin pending <= 1'b1; before <= 2'(shown) - 2'(b); done_after <= '0; end
    else begin
      if (read_acts) pending <= 1'b0;
      if (b && pending) done_after <= done_after + 2'd1;
    end
  end
  always_comb if (on && pending) begin
    if (read_acts) a_read_after: assert (done_after == before);
    if (write_acts) a_write_later: assert (done_after < before);
  end

  // ---------------------------------------------------------------- AXI: what is offered stays the same until it is taken
  logic h_aw, h_w, h_ar, h_b, h_r; logic [31:0] h_awaddr, h_wdata, h_araddr, h_rdata; logic [3:0] h_wstrb; logic [1:0] h_bresp, h_rresp;
  always_ff @(posedge clk) begin
    h_aw <= !rst && m_awvalid && !m_awready; h_w <= !rst && m_wvalid && !m_wready; h_ar <= !rst && m_arvalid && !m_arready;
    h_b <= !rst && s_bvalid && !s_bready; h_r <= !rst && s_rvalid && !s_rready;
    h_awaddr <= m_awaddr; h_wdata <= m_wdata; h_wstrb <= m_wstrb; h_araddr <= m_araddr; h_bresp <= s_bresp; h_rdata <= s_rdata; h_rresp <= s_rresp;
  end
  always_comb if (on) begin
    if (h_aw) a_st_aw: assert (m_awvalid && m_awaddr == h_awaddr);
    if (h_w) a_st_w: assert (m_wvalid && m_wdata == h_wdata && m_wstrb == h_wstrb);
    if (h_ar) a_st_ar: assert (m_arvalid && m_araddr == h_araddr);
    if (h_b) a_st_b: assert (s_bvalid && s_bresp == h_bresp);
    if (h_r) a_st_r: assert (s_rvalid && s_rdata == h_rdata && s_rresp == h_rresp);
  end
  always_comb if (started && p_rst) a_reset: assert (!m_awvalid && !m_wvalid && !m_arvalid && !s_bvalid && !s_rvalid && !c_req);

`ifdef TIME
  // ---------------------------------------------------------------- it does not block: when nobody waits more than WAIT cycles, answers have a limit
  function automatic logic [3:0] count(input logic v, input logic [3:0] n); count = v ? n + 4'd1 : 4'd0; endfunction
  logic [3:0] q_half, q_b, q_r, q_maw, q_mw, q_mar, q_mb, q_mr;
  always_ff @(posedge clk) begin
    q_half <= rst ? 4'd0 : count((aw_in || s_awvalid) != (w_in || s_wvalid), q_half);
    q_b <= rst ? 4'd0 : count(s_bvalid && !s_bready, q_b); q_r <= rst ? 4'd0 : count(s_rvalid && !s_rready, q_r);
    q_maw <= rst ? 4'd0 : count(m_awvalid && !m_awready, q_maw); q_mw <= rst ? 4'd0 : count(m_wvalid && !m_wready, q_mw);
    q_mar <= rst ? 4'd0 : count(m_arvalid && !m_arready, q_mar);
    q_mb <= rst ? 4'd0 : count(c_aw && c_w && !m_bvalid, q_mb); q_mr <= rst ? 4'd0 : count(c_ar && !m_rvalid, q_mr);
  end
  always_comb assume (q_half <= `WAIT && q_b <= `WAIT && q_r <= `WAIT && q_maw <= `WAIT && q_mw <= `WAIT && q_mar <= `WAIT && q_mb <= `WAIT && q_mr <= `WAIT);
  logic [6:0] t_w, t_r;
  always_ff @(posedge clk) begin
    t_w <= rst || b || !(aw_in && w_in) ? 7'd0 : t_w + 7'd1;
    t_r <= rst || r || !ar_in ? 7'd0 : t_r + 7'd1;
  end
  always_comb if (on) begin a_w_time: assert (t_w <= `TW); a_r_time: assert (t_r <= `TR); end
`endif

  always_comb if (on) begin
    c_own_w: cover (b && own_write && wstrb == 4'hF); c_part_w: cover (b && own_write && wstrb == 4'h7);
    c_pass_w: cover (b && !own_write && s_bresp == 2'd2); c_own_r: cover (r && own_read && s_rdata == 32'h1234);
    c_pass_r: cover (r && !own_read && s_rresp == 2'd3);
    c_two_before: cover (pending && read_acts && before == 2'd2); c_later: cover (pending && read_acts && aw_in && w_in && before == 0);
    c_half: cover (ar && !aw_in && w_in && !s_awvalid);
  end
endmodule

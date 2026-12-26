// Made by hand once from the ports of fnx4_cl.sv: the bridge of today (old_cl) and the new one with the same random AXI on both interfaces, a fake machine behind each one (macchina_finta.sv).
// Every output is compared at every cycle, and with it what goes to the port of the machine (the fake one shows it on o_corre, o_stato, o_ciclo and t_*).
module bench;
  logic clk = 0;
  always #1 clk = !clk;
  logic rst_n = '0;
  logic [31:0] ocl_awaddr = '0;
  logic ocl_awvalid = '0;
  logic [31:0] ocl_wdata = '0;
  logic ocl_wvalid = '0;
  logic ocl_bready = '0;
  logic [31:0] ocl_araddr = '0;
  logic ocl_arvalid = '0;
  logic ocl_rready = '0;
  logic [15:0] pcis_awid = '0;
  logic [63:0] pcis_awaddr = '0;
  logic [7:0] pcis_awlen = '0;
  logic [2:0] pcis_awsize = '0;
  logic [1:0] pcis_awburst = '0;
  logic pcis_awvalid = '0;
  logic [511:0] pcis_wdata = '0;
  logic [63:0] pcis_wstrb = '0;
  logic pcis_wlast = '0;
  logic pcis_wvalid = '0;
  logic pcis_bready = '0;
  logic [15:0] pcis_arid = '0;
  logic [63:0] pcis_araddr = '0;
  logic [7:0] pcis_arlen = '0;
  logic [2:0] pcis_arsize = '0;
  logic [1:0] pcis_arburst = '0;
  logic pcis_arvalid = '0;
  logic pcis_rready = '0;
  logic tx_pronto = '0;
  logic rx_v = '0;
  logic [15:0] rx_lotto = '0;
  logic [15:0] rx_corsa = '0;
  logic [31:0] rx_k = '0;
  logic [7:0] rx_riga = '0;
  logic rx_ultima = '0;
  logic [511:0] rx_d = '0;
  logic cr_pronto = '0;
  logic cred_v = '0;
  logic [15:0] cred_lotto = '0;
  logic write_ahead = '0;
  typedef struct packed {
    logic ocl_awready;
    logic ocl_wready;
    logic [1:0] ocl_bresp;
    logic ocl_bvalid;
    logic ocl_arready;
    logic [31:0] ocl_rdata;
    logic [1:0] ocl_rresp;
    logic ocl_rvalid;
    logic pcis_awready;
    logic pcis_wready;
    logic [15:0] pcis_bid;
    logic [1:0] pcis_bresp;
    logic pcis_bvalid;
    logic pcis_arready;
    logic [15:0] pcis_rid;
    logic [511:0] pcis_rdata;
    logic [1:0] pcis_rresp;
    logic pcis_rlast;
    logic pcis_rvalid;
    logic tx_v;
    logic [7:0] tx_a;
    logic [15:0] tx_lotto;
    logic [15:0] tx_corsa;
    logic [31:0] tx_k;
    logic [7:0] tx_riga;
    logic tx_ultima;
    logic [511:0] tx_d;
    logic cr_v;
    logic [7:0] cr_a;
    logic [15:0] cr_lotto;
    logic o_rst_core;
    logic o_corre;
    logic [1:0] o_stato;
    logic [31:0] o_ciclo;
    logic [1-1:0] t_wep;
    logic [1-1:0] t_wen;
    logic [1-1:0] t_mwe;
    logic [1-1:0] t_xwe;
    logic [1*11-1:0] t_wap;
    logic [1*8-1:0] t_wan;
    logic [1*17-1:0] t_wdp;
    logic [1*17-1:0] t_wdn;
    logic [1*15-1:0] t_mwa;
    logic [1*16-1:0] t_mwd;
    logic [1*16-1:0] t_xslot;
    logic [1*16-1:0] t_xval;
  } out_t;
  out_t a, b, a_raw, b_raw;
  // the data of a read counts only when it is there: before the first one the registers have what they had at the power-on
  always_comb begin
    a = a_raw; b = b_raw;
    if (!a.pcis_rvalid) {a.pcis_rdata, a.pcis_rlast} = '0;
    if (!b.pcis_rvalid) {b.pcis_rdata, b.pcis_rlast} = '0;
  end
  old_cl #(.NX(1), .NY(1)) u_a (.clk, .rst_n, .ocl_awaddr, .ocl_awvalid, .ocl_wdata, .ocl_wvalid, .ocl_bready, .ocl_araddr, .ocl_arvalid, .ocl_rready, .pcis_awid, .pcis_awaddr, .pcis_awlen, .pcis_awsize, .pcis_awburst, .pcis_awvalid, .pcis_wdata, .pcis_wstrb, .pcis_wlast, .pcis_wvalid, .pcis_bready, .pcis_arid, .pcis_araddr, .pcis_arlen, .pcis_arsize, .pcis_arburst, .pcis_arvalid, .pcis_rready, .tx_pronto, .rx_v, .rx_lotto, .rx_corsa, .rx_k, .rx_riga, .rx_ultima, .rx_d, .cr_pronto, .cred_v, .cred_lotto, .write_ahead,
    .ocl_awready(a_raw.ocl_awready), .ocl_wready(a_raw.ocl_wready), .ocl_bresp(a_raw.ocl_bresp), .ocl_bvalid(a_raw.ocl_bvalid), .ocl_arready(a_raw.ocl_arready), .ocl_rdata(a_raw.ocl_rdata), .ocl_rresp(a_raw.ocl_rresp), .ocl_rvalid(a_raw.ocl_rvalid), .pcis_awready(a_raw.pcis_awready), .pcis_wready(a_raw.pcis_wready), .pcis_bid(a_raw.pcis_bid), .pcis_bresp(a_raw.pcis_bresp), .pcis_bvalid(a_raw.pcis_bvalid), .pcis_arready(a_raw.pcis_arready), .pcis_rid(a_raw.pcis_rid), .pcis_rdata(a_raw.pcis_rdata), .pcis_rresp(a_raw.pcis_rresp), .pcis_rlast(a_raw.pcis_rlast), .pcis_rvalid(a_raw.pcis_rvalid), .tx_v(a_raw.tx_v), .tx_a(a_raw.tx_a), .tx_lotto(a_raw.tx_lotto), .tx_corsa(a_raw.tx_corsa), .tx_k(a_raw.tx_k), .tx_riga(a_raw.tx_riga), .tx_ultima(a_raw.tx_ultima), .tx_d(a_raw.tx_d), .cr_v(a_raw.cr_v), .cr_a(a_raw.cr_a), .cr_lotto(a_raw.cr_lotto), .o_rst_core(a_raw.o_rst_core), .o_corre(a_raw.o_corre), .o_stato(a_raw.o_stato), .o_ciclo(a_raw.o_ciclo), .t_wep(a_raw.t_wep), .t_wen(a_raw.t_wen), .t_mwe(a_raw.t_mwe), .t_xwe(a_raw.t_xwe), .t_wap(a_raw.t_wap), .t_wan(a_raw.t_wan), .t_wdp(a_raw.t_wdp), .t_wdn(a_raw.t_wdn), .t_mwa(a_raw.t_mwa), .t_mwd(a_raw.t_mwd), .t_xslot(a_raw.t_xslot), .t_xval(a_raw.t_xval));
  fnx_cl #(.NX(1), .NY(1)) u_b (.clk, .rst_n, .ocl_awaddr, .ocl_awvalid, .ocl_wdata, .ocl_wvalid, .ocl_bready, .ocl_araddr, .ocl_arvalid, .ocl_rready, .pcis_awid, .pcis_awaddr, .pcis_awlen, .pcis_awsize, .pcis_awburst, .pcis_awvalid, .pcis_wdata, .pcis_wstrb, .pcis_wlast, .pcis_wvalid, .pcis_bready, .pcis_arid, .pcis_araddr, .pcis_arlen, .pcis_arsize, .pcis_arburst, .pcis_arvalid, .pcis_rready, .tx_pronto, .rx_v, .rx_lotto, .rx_corsa, .rx_k, .rx_riga, .rx_ultima, .rx_d, .cr_pronto, .cred_v, .cred_lotto, .write_ahead,
    .ocl_awready(b_raw.ocl_awready), .ocl_wready(b_raw.ocl_wready), .ocl_bresp(b_raw.ocl_bresp), .ocl_bvalid(b_raw.ocl_bvalid), .ocl_arready(b_raw.ocl_arready), .ocl_rdata(b_raw.ocl_rdata), .ocl_rresp(b_raw.ocl_rresp), .ocl_rvalid(b_raw.ocl_rvalid), .pcis_awready(b_raw.pcis_awready), .pcis_wready(b_raw.pcis_wready), .pcis_bid(b_raw.pcis_bid), .pcis_bresp(b_raw.pcis_bresp), .pcis_bvalid(b_raw.pcis_bvalid), .pcis_arready(b_raw.pcis_arready), .pcis_rid(b_raw.pcis_rid), .pcis_rdata(b_raw.pcis_rdata), .pcis_rresp(b_raw.pcis_rresp), .pcis_rlast(b_raw.pcis_rlast), .pcis_rvalid(b_raw.pcis_rvalid), .tx_v(b_raw.tx_v), .tx_a(b_raw.tx_a), .tx_lotto(b_raw.tx_lotto), .tx_corsa(b_raw.tx_corsa), .tx_k(b_raw.tx_k), .tx_riga(b_raw.tx_riga), .tx_ultima(b_raw.tx_ultima), .tx_d(b_raw.tx_d), .cr_v(b_raw.cr_v), .cr_a(b_raw.cr_a), .cr_lotto(b_raw.cr_lotto), .o_rst_core(b_raw.o_rst_core), .o_corre(b_raw.o_corre), .o_stato(b_raw.o_stato), .o_ciclo(b_raw.o_ciclo), .t_wep(b_raw.t_wep), .t_wen(b_raw.t_wen), .t_mwe(b_raw.t_mwe), .t_xwe(b_raw.t_xwe), .t_wap(b_raw.t_wap), .t_wan(b_raw.t_wan), .t_wdp(b_raw.t_wdp), .t_wdn(b_raw.t_wdn), .t_mwa(b_raw.t_mwa), .t_mwd(b_raw.t_mwd), .t_xslot(b_raw.t_xslot), .t_xval(b_raw.t_xval));

  int bad = 0, checked = 0, beats = 0, reads = 0, words = 0, chained = 0, held = 0, ocl = 0, resets = 0, last_wready = 0;
  logic [4:0] seen = 0;
  bit look = 0;
  string what [7] = '{"the port of the machine", "pcis_wready", "the PCIS writes", "the PCIS reads", "the OCL", "the reset of the cores", "something else"};
  always @(posedge clk) if (look) begin
    checked++;
    if (a !== b) begin
      int k;
      k = {a.o_corre, a.o_stato, a.o_ciclo, a.t_mwd, a.t_xslot, a.t_xval, a.t_wdp} !== {b.o_corre, b.o_stato, b.o_ciclo, b.t_mwd, b.t_xslot, b.t_xval, b.t_wdp} ? 0 : a.pcis_wready !== b.pcis_wready ? 1 :
          {a.pcis_awready, a.pcis_bvalid, a.pcis_bid} !== {b.pcis_awready, b.pcis_bvalid, b.pcis_bid} ? 2 : {a.pcis_arready, a.pcis_rvalid, a.pcis_rid, a.pcis_rlast, a.pcis_rdata} !== {b.pcis_arready, b.pcis_rvalid, b.pcis_rid, b.pcis_rlast, b.pcis_rdata} ? 3 :
          {a.ocl_awready, a.ocl_wready, a.ocl_bvalid, a.ocl_arready, a.ocl_rvalid, a.ocl_rdata} !== {b.ocl_awready, b.ocl_wready, b.ocl_bvalid, b.ocl_arready, b.ocl_rvalid, b.ocl_rdata} ? 4 : a.o_rst_core !== b.o_rst_core ? 5 : 6;
      if (bad < 5) $display("WRONG at %0t: %s", $time, what[k]);
      bad++;
    end
    if (u_a.err !== u_b.err) begin if (bad < 5) $display("WRONG at %0t: the errors %b, the new one %b", $time, u_a.err, u_b.err); bad++; end
    seen |= u_a.err;
    if (a.o_corre) words++;
    if (pcis_wvalid && a.pcis_wready) begin beats++; if (u_a.ps == 2) chained++; end
    if (u_a.ps == 2 && u_a.w_corsia_va && u_a.o_req && u_a.p_corsia == 7) held++;       // the OCL takes the port on the last lane
    if (a.pcis_rvalid && pcis_rready) reads++;
    if (a.ocl_bvalid && ocl_bready || a.ocl_rvalid && ocl_rready) ocl++;
  end

  function automatic int r(int x, int y); return int'($urandom_range(y, x)); endfunction
  // inside the window almost always; sometimes over it, or on the row before its end
  function automatic logic [63:0] where();
    logic [63:0] x;
    x = {29'b0, 35'({$urandom, $urandom})};
    case (r(0, 11))
      0: x[35 + r(0, 28)] = 1'b1;
      1: x = 64'h7_FFFF_FFC0 - 64'(64 * r(0, 3));
      2: x = '1;
      default: ;
    endcase
    if (r(0, 3) == 0) x[34] = 1'b1;
    return x;
  endfunction
  function automatic logic [63:0] strobes();
    logic [63:0] x;
    x = '1;
    if (r(0, 2) == 0) for (int i = 0; i < 8; i++) case (r(0, 5)) 0: x[i*8 +: 8] = 8'h00; 1: x[i*8 +: 8] = 8'($urandom); 2: x[i*8 +: 8] = ~(8'(1) << r(0, 7)); 3: x[i*8 +: 8] = 8'(1) << r(0, 7); default: ; endcase
    return x;
  endfunction
  int writing = -1;                                // beats still to be sent, -1: no write
  int waiting = 0;                                 // answers of the writes on the way
  int often = 100, chat = 10;
  // a master that keeps to AXI: what it offers stays until it is taken
  task automatic cycle(bit go_on);
    bit aw, w, ar, oaw, ow, oar;
    @(posedge clk);
    aw = pcis_awvalid && a.pcis_awready; w = pcis_wvalid && a.pcis_wready; ar = pcis_arvalid && a.pcis_arready;
    oaw = ocl_awvalid && a.ocl_awready; ow = ocl_wvalid && a.ocl_wready; oar = ocl_arvalid && a.ocl_arready;
    @(negedge clk);
    if (aw) pcis_awvalid = 0;
    if (ar) pcis_arvalid = 0;
    if (w) begin pcis_wvalid = 0; writing--; if (writing == 0) writing = -1; end
    if (oaw) ocl_awvalid = 0;
    if (ow) ocl_wvalid = 0;
    if (oar) ocl_arvalid = 0;
    if (go_on && !pcis_awvalid && writing < 0 && r(0, 9) < 3) begin
      pcis_awvalid = 1; pcis_awaddr = where(); pcis_awlen = 8'(r(0, 3) == 0 ? 0 : r(0, 9)); pcis_awid = 16'($urandom);
      pcis_awsize = r(0, 9) == 0 ? 3'($urandom) : 3'd6; pcis_awburst = r(0, 9) == 0 ? 2'($urandom) : 2'b01; writing = int'(pcis_awlen) + 1;
    end
    if (!pcis_wvalid && writing > 0 && r(1, 100) <= often) begin
      pcis_wvalid = 1; pcis_wlast = writing == 1; pcis_wstrb = strobes(); for (int i = 0; i < 16; i++) pcis_wdata[i*32 +: 32] = $urandom;
    end
    if (go_on && !pcis_arvalid && r(0, 9) < 2) begin
      pcis_arvalid = 1; pcis_araddr = where(); pcis_arlen = 8'(r(0, 5)); pcis_arid = 16'($urandom);
      pcis_arsize = r(0, 9) == 0 ? 3'($urandom) : 3'd6; pcis_arburst = r(0, 9) == 0 ? 2'($urandom) : 2'b01;
    end
    pcis_bready = r(1, 100) <= often; pcis_rready = r(1, 100) <= often; ocl_bready = r(0, 9) < 9; ocl_rready = r(0, 9) < 9;
    if (go_on && !ocl_awvalid && !ocl_wvalid && r(1, 100) <= chat) begin
      ocl_awvalid = 1; ocl_awaddr = place(); ocl_wdata = r(0, 2) == 0 ? {$urandom} : r(0, 1) == 1 ? 32'h8000_0001 : 32'(r(0, 1));
    end
    if (ocl_awvalid || r(0, 1) == 1) if (!ocl_wvalid && oaw_done()) ocl_wvalid = ocl_awvalid;
    if (go_on && !ocl_arvalid && r(1, 100) <= chat) begin ocl_arvalid = 1; ocl_araddr = place(); end
    write_ahead = r(0, 30) == 0;
  endtask
  function automatic bit oaw_done(); return !u_a.w_ok; endfunction
  // every register, the ones that are not there, and addresses that look like a register but have a bit too many
  function automatic logic [31:0] place();
    logic [31:0] x;
    x = 32'(4 * r(0, 31));
    case (r(0, 9))
      0: x[r(6, 31)] = 1'b1;
      1: x[1:0] = 2'($urandom);
      2: x = 32'h10;
      3: x = 32'h1C;
      4: x = 32'h08;
      default: ;
    endcase
    return x;
  endfunction
  int seed, turns;
  initial begin
    if (!$value$plusargs("seed=%d", seed)) seed = 1;
    if (!$value$plusargs("turns=%d", turns)) turns = 40;
    void'($urandom(seed));
    for (int k = 0; k < turns; k++) begin
      // a reset of 1 to 4 cycles, with everything on the way
      look = 0; rst_n = 0; writing = -1;
      {pcis_awvalid, pcis_wvalid, pcis_arvalid, ocl_awvalid, ocl_wvalid, ocl_arvalid} = '0;
      repeat (k == 0 ? 10 : r(1, 4)) @(negedge clk);
      if (k == 0) begin rst_n = 1; pcis_arvalid = 0; repeat (12) @(negedge clk); end       // the registers that no reset touches have a value from here on
      rst_n = 1; look = k > 0; resets++;
      often = r(0, 1) == 1 ? 100 : r(20, 90); chat = r(0, 1) == 1 ? 60 : r(1, 20);
      repeat (k == 0 ? 200 : 1500) cycle(1);
      if (r(0, 1) == 1) repeat (400) cycle(0);
    end
    $display("%s seed %0d: %0d cycles compared, %0d words to the port, %0d beats written, %0d one behind the other, %0d last lanes held by the OCL, %0d beats read, %0d OCL answers, errors seen %b, %0d resets, %0d wrong",
             bad == 0 && chained > 100 && held > 10 && reads > 100 && ocl > 1000 && seen == '1 ? "SAME" : "NOT THE SAME", seed, checked, words, beats, chained, held, reads, ocl, seen, resets, bad);
    $finish;
  end
endmodule

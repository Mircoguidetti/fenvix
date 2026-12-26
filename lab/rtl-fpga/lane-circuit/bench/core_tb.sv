// The core alone in a machine whose lane has the number LANE: one SEND to every number from 0 to 2,047. Only the one with the number of the lane goes there,
// with its port; all the others go into the torus. The machines of prove5.py have 50 cores at most, so the high bits of the number are compared here.
module core_tb #(parameter int LANE = 306, parameter int L = 5);
  localparam int N = 2048;
  logic clk = 0, prep_inizio = 0, prep_fine = 0, attivo = 0, av = 0, fine = 0, h_v = 0;
  logic [1:0] h_sp = 0; logic [17:0] h_off = 0; logic [63:0] h_wd = 0;
  logic inj_v, lane_v; logic [10:0] inj_dst; logic [7:0] inj_rd; logic [2:0] lane_port;
  int seen = 0, wrong = 0, t = 0;
  always #1 clk = !clk;
  fnx4_core #(.L(L), .W(64), .LANE(LANE)) core (.clk, .prep_inizio, .prep_fine, .attivo, .av, .fine, .j0(1'b0), .rnd('0), .h_v, .h_we(h_v), .h_sp, .h_off, .h_wd,
    .inj_v, .inj_dst, .inj_rd, .lane_v, .lane_port, .arr_v(1'b0), .arr_rd('0), .arr_val('0), .x_togli(1'b0), .cw_v(1'b0), .cw_a('0), .cw_d('0));
  // SEND number i: to the core i, register 1,792 + i % 256; to the lane, register 256 * port + i % 256
  function automatic logic [2:0] port(input int i); port = i == LANE ? 3'(LANE % 7) : 3'd7; endfunction
  initial begin
    repeat (4) @(posedge clk);
    for (int i = 0; i < N; i++) begin
      h_v <= 1; h_sp <= 2; h_off <= 18'(i); h_wd <= {5'd23, port(i), 8'(i), 11'd0, 11'(i), 26'd0}; @(posedge clk);
    end
    h_sp <= 3; h_off <= 18'd32; h_wd <= 64'(N); @(posedge clk);
    h_v <= 0; repeat (4) @(posedge clk);
    attivo <= 1; prep_inizio <= 1; @(posedge clk);
    prep_inizio <= 0; repeat (12) @(posedge clk);
    prep_fine <= 1; @(posedge clk);
    prep_fine <= 0; av <= 1; repeat (N) @(posedge clk);
    av <= 0; repeat (L + 8) @(posedge clk);
    $display("LANE %0d: %0d messages seen, %0d wrong", LANE, seen, wrong);
    if (wrong != 0 || seen != N) $display("BENCH WRONG");
    $finish;
  end
  always @(posedge clk) if (inj_v || lane_v) begin
    seen <= seen + 1; t <= t + 1;
    if (lane_v != (t == LANE) || inj_v == lane_v || inj_rd != 8'(t) || (inj_v && inj_dst != 11'(t)) || (lane_v && lane_port != port(t))) wrong <= wrong + 1;
  end
endmodule

// Column and row of every core number: the lane alone, whose slots send to each core that a torus with NX columns can have (row and column of 8 bits, at most
// 2,047 cores). The machines of prove5.py have 50 cores at most, so there the high part of the number is always 0. NX, LF and the order of the numbers change.
module numbers_tb #(parameter int NX = 18, parameter int LF = 4, parameter int STEP = 1);
  localparam int N = NX * 256 < 2047 ? NX * 256 : 2047;
  localparam int EACH = (N + 7) / 8;                        // SENDs of a slot, one per cycle
  logic clk = 0, rst = 1, prep_inizio = 0, prep_fine = 0, attivo = 0, av = 0, fine = 0, h_v = 0;
  logic [1:0] h_sp = 0; logic [17:0] h_off = 0; logic [63:0] h_wd = 0, h_rd;
  logic [7:0] a_v = 0, a_rd [8] = '{default: 0}, s_v, s_x [8], s_y [8], s_rd [8];
  logic [15:0] a_val [8] = '{default: 0}, s_val [8], x_testa;
  logic e_vuota, e_piena, e_secca, e_two;
  int seen = 0, wrong = 0;
  always #1 clk = !clk;
  fnx5_lane #(.NX(NX), .LF(LF), .DP(2)) lane (.*, .drain(!attivo), .h_we(h_v), .x_togli(1'b0));
  // number sent by slot s in its word i: all of them once, in the order that STEP (odd) gives
  function automatic int number(input int s, input int i);
    number = ((i * 8 + s) * STEP) % N;
  endfunction
  task automatic write(input logic [1:0] sp, input int off, input logic [63:0] d);
    h_v <= 1; h_sp <= sp; h_off <= 18'(off); h_wd <= d; @(posedge clk);
  endtask
  initial begin
    repeat (4) @(posedge clk);
    rst <= 0;
    for (int s = 0; s < 8; s++) begin
      for (int i = 0; i < EACH; i++) begin                  // SEND: rd = 1792 + s, a = 0, core in the field b
        logic [71:0] w;
        w = {5'd23, 12'(1792 + s), 12'd0, 12'(number(s, i)), 31'd0};
        write(2, s * 8192 + 2 * i, w[63:0]); write(2, s * 8192 + 2 * i + 1, 64'(w[71:64]));
      end
      write(3, 32 + s, 64'(EACH));
    end
    h_v <= 0; repeat (4) @(posedge clk);
    attivo <= 1; prep_inizio <= 1; @(posedge clk);
    prep_inizio <= 0; repeat (12) @(posedge clk);
    prep_fine <= 1; @(posedge clk);
    prep_fine <= 0; av <= 1; repeat (EACH) @(posedge clk);
    av <= 0; repeat (LF + 8) @(posedge clk);
    $display("NX %0d, LF %0d, step %0d: %0d SENDs seen, %0d wrong", NX, LF, STEP, seen, wrong);
    if (wrong != 0 || seen != 8 * EACH) $display("NUMBERS WRONG");
    $finish;
  end
  int t = 0;                                                // cycle of issue of what is in the output registers
  always @(posedge clk) begin
    if (s_v != 0) begin
      for (int s = 0; s < 8; s++) begin
        seen <= seen + $countones(s_v);
        if (!s_v[s] || int'(s_x[s]) != number(s, t) % NX || int'(s_y[s]) != number(s, t) / NX || s_rd[s] != 8'(s)) begin
          wrong <= wrong + 1;
          if (wrong == 0) $display("slot %0d, core %0d: column %0d row %0d", s, number(s, t), s_x[s], s_y[s]);
        end
      end
      t <= t + 1;
    end
  end
endmodule

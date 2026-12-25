// A sender which breaks the credit rule, with Q = 1: a second copy of a lot comes when the first has not been given back. Says how many times `e_arrivo` (error 7, "lot beyond Q") is raised and
// how many words of the first copy are wrong. The lot has 8 rows and 16 steps; step s gives word 0 of row s/2, so that the delivery lasts longer than the arrival of the second copy.
// Case 1: the first copy still waits for its Vcycle. Case 2: the first copy is being given to the cassettes. Original file, default sizes.
module consegna_overrun;
  localparam int N = 9;
  logic clk = 1'b0; always #5 clk = ~clk;
  logic rst = 1'b1, rx_v = 1'b0, rx_ultima = 1'b0, tc_we = 1'b0, da_we = 1'b0; logic [1:0] stato = 2'd0; logic [15:0] corsa = 16'd1, rx_lotto = '0, rx_corsa = 16'd1; logic [31:0] j_ap = '0, rx_k = '0;
  logic [7:0] rx_riga = '0; logic [511:0] rx_d = '0; logic [13:0] tc_wa = '0; logic [6:0] da_wa = '0; logic [63:0] tc_wd = '0, da_wd = '0;
  logic [N-1:0] cw_v; logic [11:0] cw_a [N]; logic [15:0] cw_d [N];
  /* verilator lint_off UNUSEDSIGNAL */
  logic pronto_v, pronto_stato, ferm_v, ferm_k0, ferma, e_arrivo, cr_v; logic [5:0] pronto_l; logic [15:0] ferm_w, cr_lotto; logic [7:0] cr_a;
  /* verilator lint_on UNUSEDSIGNAL */
  fnx4_consegna dut (.*, .j_ap_su(1'b0), .q_max(3'd1), .cr_pronto(1'b1));
  int seen, given, wrong;
  always @(posedge clk) if (!rst) begin
    seen <= seen + 32'(e_arrivo);
    if (cw_v[0]) begin given <= given + 1; if (given < 16 && cw_d[0] != 16'hA000 + 16'(given / 2)) wrong <= wrong + 1; end
  end
  task automatic copy(input logic [15:0] v); for (int r = 0; r < 8; r++) begin rx_v = 1'b1; rx_riga = 8'(r); rx_ultima = r == 7; rx_d = 512'(v + 16'(r)); @(negedge clk); end rx_v = 1'b0; endtask
  initial begin
    for (int c = 1; c <= 2; c++) begin
      rst = 1'b1; stato = 2'd0; repeat (8) @(negedge clk); rst = 1'b0; seen = 0; given = 0; wrong = 0; @(negedge clk);
      da_we = 1'b1; da_wa = '0; da_wd = {4'd0, 16'd16, 16'd0, 10'd8, 16'd0, 2'd1}; @(negedge clk); da_wa = 7'd1; da_wd = 64'd0; @(negedge clk); da_we = 1'b0;
      tc_we = 1'b1; for (int s = 0; s < 16; s++) for (int p = 0; p < 4; p++) begin tc_wa = {12'(s), 2'(p)}; tc_wd = p == 0 ? 64'(s / 2) | 64'd1 << 10 | 64'(s) << 22 : 64'd0; @(negedge clk); end
      tc_we = 1'b0; rx_k = c == 1 ? 32'd5 : 32'd0; stato = 2'd1; @(negedge clk); stato = 2'd2; repeat (3) @(negedge clk);        // Vcycle 5 is not open yet, Vcycle 0 is
      copy(16'hA000); repeat (2) @(negedge clk); copy(16'hB000); repeat (60) @(negedge clk);
      $display("case %0d (first copy %s): e_arrivo raised %0d times, words of the first copy given %0d, wrong %0d", c, c == 1 ? "waits" : "being given", seen, given < 16 ? given : 16, wrong);
    end
    $finish;
  end
endmodule

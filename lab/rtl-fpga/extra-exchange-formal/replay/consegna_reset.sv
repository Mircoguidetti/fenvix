// Replay in Verilator of what the bounded check of fnx4_consegna found, on the original file: a reset of 1 or 2 cycles, given while a lot is being written into the
// cassettes, lets 2 or 1 more write steps come out just AFTER the reset (e2_cv and e3_cv have no reset). From 3 cycles on: nothing.
// Run: replay/run.sh consegna_reset
module consegna_reset;
  localparam int N = 9, CN = 8, NLOT = 64, NCON = 4096;
  logic clk = 1'b0, rst = 1'b1; always #1 clk = !clk;
  logic [1:0] stato = '0; logic [15:0] corsa = '0; logic [31:0] j_ap = '0; logic rx_v = 1'b0; logic [15:0] rx_lotto = '0, rx_corsa = 16'd1; logic [31:0] rx_k = '0; logic [7:0] rx_riga = '0; logic rx_ultima = 1'b1; logic [511:0] rx_d = '1;
  logic tc_we = 1'b0, da_we = 1'b0; logic [$clog2(NCON)+1:0] tc_wa; logic [63:0] tc_wd, da_wd; logic [$clog2(NLOT):0] da_wa;
  logic [N-1:0] cw_v; logic [11:0] cw_a [N]; logic [15:0] cw_d [N];
  /* verilator lint_off UNUSEDSIGNAL */
  logic pronto_v, pronto_stato, ferm_v, ferm_k0, ferma, e_arrivo, cr_v; logic [5:0] pronto_l; logic [15:0] ferm_w, cr_lotto; logic [7:0] cr_a;
  /* verilator lint_on UNUSEDSIGNAL */
  fnx4_consegna dut (.*, .j_ap_su(1'b0), .q_max(3'd1), .cr_pronto(1'b1));
  task automatic beat; @(negedge clk); endtask
  initial begin
    for (int len = 1; len <= 4; len++) begin
      automatic int after = 0;
      rst = 1'b1; stato = 2'd0; corsa = 16'd0; repeat (8) beat(); rst = 1'b0; beat();
      // lot 0, arrival of state: 1 row, 16 steps from step 0, base 0; every step gives one word to core 0
      da_we = 1'b1; da_wa = '0; da_wd = {4'd0, 16'd16, 16'd0, 10'd1, 16'd0, 2'd0}; beat(); da_wa = 7'd1; da_wd = 64'd0; beat(); da_we = 1'b0;
      tc_we = 1'b1; for (int s = 0; s < 16; s++) for (int p = 0; p < 4; p++) begin tc_wa = {12'(s), 2'(p)}; tc_wd = p == 0 ? 64'd1 << 10 : 64'd0; beat(); end
      tc_we = 1'b0; corsa = 16'd1; stato = 2'd1; beat(); stato = 2'd2; beat();
      rx_v = 1'b1; beat(); rx_v = 1'b0;
      while (cw_v == 0) beat();
      rst = 1'b1; stato = 2'd0; repeat (len) beat(); rst = 1'b0;            // the machine goes back to "still" with the same reset
      repeat (12) begin beat(); after += 32'(cw_v != 0); end
      $display("reset of %0d cycles in the middle of a delivery: %0d cycles with a write after its end", len, after);
    end
    $finish;
  end
endmodule

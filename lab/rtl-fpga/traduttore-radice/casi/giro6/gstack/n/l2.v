module l2(input clk, output reg last);
  reg eop;
  /* verilator lint_off LINT */
  always @(*) eop = 1'b1;
  always @(posedge clk) last <= eop;
endmodule

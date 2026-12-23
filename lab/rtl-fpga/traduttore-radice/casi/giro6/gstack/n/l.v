module l(input clk, output reg last);
  reg eop;
  /* verilator lint_off ALWNEVER */
  always @(*) eop = 1'b1;
  /* verilator lint_on ALWNEVER */
  always @(posedge clk) last <= eop;
endmodule

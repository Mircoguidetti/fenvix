// verilator lint_off
module l3(input clk, output reg last);
  reg eop;
  always @(*) eop = 1'b1;
  always @(posedge clk) last <= eop;
endmodule

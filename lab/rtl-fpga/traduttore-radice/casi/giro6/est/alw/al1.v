// lint_off del cliente
module al1(input clk, input a, output reg q);
  // verilator lint_off ALWNEVER
  reg eop;
  always @(*) eop = 1'b1;
  // verilator lint_on ALWNEVER
  always @(posedge clk) q <= eop ^ a;
endmodule

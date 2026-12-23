module m6(input clk, input [31:0] i, input [35:4] v, output reg z);
  always @(posedge clk) z <= v[i];
endmodule

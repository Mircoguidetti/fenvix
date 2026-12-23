module idx_meno_tre(input clk, input [31:0] v, input [2:0] i, output reg z);
  always @(posedge clk) z <= v[i - 3];
endmodule

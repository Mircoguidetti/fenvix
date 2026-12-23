module idx_bit(input clk, input [25:0] v, input [5:0] i, output reg z);
  always @(posedge clk) z <= v[i];
endmodule

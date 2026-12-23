module a1(input clk, input signed [2:0] n, input [31:0] v, output reg z);
  always @(posedge clk) z <= v[n];
endmodule

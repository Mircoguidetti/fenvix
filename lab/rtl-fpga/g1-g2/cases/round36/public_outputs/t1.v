module t1_tie(output ready); assign ready = 1'b1; endmodule
module t1(input clk, input [3:0] d, output ready, output reg [3:0] q);
  t1_tie u(.ready(ready));
  initial q = 0;
  always @(posedge clk) q <= d;
endmodule

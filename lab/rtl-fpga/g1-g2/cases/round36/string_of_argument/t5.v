`define STR(x) `"x`"
module t5(input wire clk, output reg [15:0] q);
  initial q = 0;
  always @(posedge clk) q <= q + `STR(ab);
endmodule

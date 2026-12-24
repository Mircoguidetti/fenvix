module ckdata(input clk, input clk2, input [3:0] d, output reg [3:0] q, output o);
  always @(posedge clk) q <= d;
  assign o = clk2 & q[0];
endmodule
module ckpass(input clk, input sclk, input d, output reg q, output sclk_o);
  always @(posedge clk) q <= d;
  assign sclk_o = sclk;
endmodule

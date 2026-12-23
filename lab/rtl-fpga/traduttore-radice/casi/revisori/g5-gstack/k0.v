module t(input clk, input rst, input a, input [3:0] x, output reg [3:0] q, output [3:0] y);
  reg [3:0] cfg;
  always @(posedge clk) if (rst) cfg <= 4'd0;
  always @(posedge clk) if (rst) q <= 4'd0; else if (a) q <= x;
  assign y = q ^ cfg;
endmodule

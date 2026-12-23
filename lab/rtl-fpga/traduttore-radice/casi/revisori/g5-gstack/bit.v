module t(input clk, input [1:0] rst_n, input a, input [3:0] x, output reg [3:0] q);
  always @(posedge clk or negedge rst_n[1]) if (!rst_n[1]) q <= 4'd5; else if (a) q <= x;
endmodule

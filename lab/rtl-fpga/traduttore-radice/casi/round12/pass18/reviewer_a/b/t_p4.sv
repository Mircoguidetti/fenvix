module t_p4(input clk, input signed [7:0] x, y, input [31:0] u, output reg [31:0] q);
  always @(posedge clk) q <= q + (x**2 + y**2);
endmodule

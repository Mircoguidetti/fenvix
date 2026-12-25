module t_p3(input clk, input signed [7:0] x, input [31:0] u, output reg [31:0] q);
  always @(posedge clk) q += x**2;
endmodule

module t_x8(input clk, input [7:0] a, b, output reg [15:0] y, z, q, w);
  always @* begin y = a - b; z = {a - b}; q = (a - b) >> 4; w = a * b >> 8; end
endmodule

module t_g8(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] v = 7; reg [1:0] m [0:1]; initial begin m[0] = 1; m[1] = 2; end always @(*) v = m[0]; assign y = v ^ a;
endmodule

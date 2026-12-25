module t_i7(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] m [2] = '{3, 4}; reg [7:0] v = 7; always @* v = m[0] + m[1]; assign y = v ^ a;
endmodule

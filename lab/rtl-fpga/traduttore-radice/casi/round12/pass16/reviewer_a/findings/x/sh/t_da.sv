module t_da(input clk, input [7:0] a, b, input [2:0] c, output reg [7:0] y, z); reg t; always @* begin t = clk & c[0]; y = {8{t}}; end always @* begin t = c[1]; z = t; end endmodule

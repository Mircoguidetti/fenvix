module t_s2(input [7:0] a, b, input s, output reg [7:0] y, z); 
always @(a) y = a & b; always @(s) if (s) z = b; endmodule

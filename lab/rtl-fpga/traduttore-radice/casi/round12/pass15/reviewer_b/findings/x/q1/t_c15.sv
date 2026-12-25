module t_c15(input clk, input en, input [7:0] a, output logic [7:0] y); reg l; always @(clk or en) if (!clk) l <= en; wire g = l & clk; always @(posedge g) y <= a; endmodule

module t_s1(input clk, input [3:0] a, output logic [3:0] y); logic [1:0] m [2] = '{2'd1, 2'd0}; wire t = m[0][0]; always_ff @(posedge clk) m[0] <= a; always_ff @(posedge t) y <= y + 1; endmodule

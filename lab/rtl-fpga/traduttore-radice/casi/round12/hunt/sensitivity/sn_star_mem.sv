module sn_star_mem(input clk, input [1:0] i, input [7:0] a, output logic [7:0] y); logic [7:0] m [0:3]; always_ff @(posedge clk) m[i] <= a; always @* y = m[~i] + m[0]; endmodule

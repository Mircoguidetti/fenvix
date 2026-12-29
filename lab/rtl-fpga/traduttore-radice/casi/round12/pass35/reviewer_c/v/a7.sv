module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] y); logic [3:0] m[4]; wire ck = clk & m[0][0]; always_ff @(posedge clk) m[i] <= a; always_ff @(posedge ck) y <= y + 1; endmodule

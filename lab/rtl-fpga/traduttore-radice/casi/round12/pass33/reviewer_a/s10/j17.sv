module s(input clk, input [1:0] i, output [7:0] q); logic [7:0] m[4]; assign q = m[i]; always_ff @(posedge clk) m[i] <= q + 1; endmodule
module t(input clk, input [1:0] i, output [7:0] y); s u(clk, i, y); initial for (int k=0;k<4;k++) u.m[k] = 8'd10*k; endmodule

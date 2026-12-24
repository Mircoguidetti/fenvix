module ctr4096(input clk, rst, input [15:0] a, input up, output [1:0] q); logic [1:0] m[4096]; assign q = m[a % 4096];
always_ff @(posedge clk) if (rst) for (int i=0;i<4096;i++) m[i] <= 0; else if (up && m[a % 4096] != 3) m[a % 4096] <= m[a % 4096] + 1; else if (!up && m[a % 4096] != 0) m[a % 4096] <= m[a % 4096] - 1; endmodule

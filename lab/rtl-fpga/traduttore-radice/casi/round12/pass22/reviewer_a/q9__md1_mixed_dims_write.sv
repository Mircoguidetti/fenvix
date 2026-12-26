// md1 mixed dims write
module t(input clk, input [31:0] a, output [31:0] g, h); logic [3:0][7:0] m [2]; always_ff @(posedge clk) begin m[a[0]][a[2:1]][a[5:3]] <= a[6]; m[1][3:2] <= a[31:16]; end assign g = m[0] ^ m[1]; logic [63:0] f; always_ff @(posedge clk) begin f[a[0] * 32 + a[2:1] * 8 + a[5:3]] <= a[6]; f[63:48] <= a[31:16]; end assign h = f[31:0] ^ f[63:32]; endmodule

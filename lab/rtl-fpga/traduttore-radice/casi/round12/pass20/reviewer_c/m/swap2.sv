module t_swap2(input clk, input [7:0] a, input [1:0] i, j, output logic [7:0] o); logic [7:0] m [4]; always_ff @(posedge clk) begin {m[i], m[j]} = {m[j], m[i] ^ a}; o <= m[a[1:0]]; end endmodule

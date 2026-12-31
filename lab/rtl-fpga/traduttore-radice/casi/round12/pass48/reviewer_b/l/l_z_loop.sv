module t(input clk, input [1:0] k, input [31:0] d, input en, output logic [31:0] q, output logic [31:0] q2); logic [95:0] m[4];  logic [1:0] p, z; always_comb begin z = m[k][1:0]; p = d[1:0]; end
 always_ff @(posedge clk) begin for (int i=0;i<2;i++) m[p][i*48 +: 48] = {d[15:0], d}; end assign q = m[k][31:0] ^ m[~k][95:64], q2 = m[d[1:0]][63:32]; endmodule

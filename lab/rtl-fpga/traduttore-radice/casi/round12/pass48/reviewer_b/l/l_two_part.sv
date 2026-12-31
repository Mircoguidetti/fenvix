module t(input clk, input [1:0] k, input [31:0] d, input en, output logic [31:0] q, output logic [31:0] q2); logic [95:0] m[4];  wire [1:0] o = m[k][1:0]; wire [1:0] p = m[o][33:32];
 always_ff @(posedge clk) begin m[p][80:20] = {d, d[28:0]}; end assign q = m[k][31:0] ^ m[~k][95:64], q2 = m[d[1:0]][63:32]; endmodule

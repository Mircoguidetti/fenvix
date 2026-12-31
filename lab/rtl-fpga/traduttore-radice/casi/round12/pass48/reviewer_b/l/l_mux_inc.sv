module t(input clk, input [1:0] k, input [31:0] d, input en, output logic [31:0] q, output logic [31:0] q2); logic [95:0] m[4];  logic [1:0] p; always_comb begin p = k; if (en) p = m[k][33:32]; end
 always_ff @(posedge clk) begin m[p] = m[p] + {64'd1, d}; end assign q = m[k][31:0] ^ m[~k][95:64], q2 = m[d[1:0]][63:32]; endmodule

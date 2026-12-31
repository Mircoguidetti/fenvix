module t(input clk, input [1:0] k, input [31:0] d, input en, output logic [31:0] q, output logic [31:0] q2); logic [95:0] m[4];  
 always_ff @(posedge clk) begin if (en) m[m[m[k][1:0]][33:32]] = {d, ~d, d}; else m[k] = m[m[m[k][1:0]][33:32]] ^ {3{d}}; end assign q = m[k][31:0] ^ m[~k][95:64], q2 = m[d[1:0]][63:32]; endmodule

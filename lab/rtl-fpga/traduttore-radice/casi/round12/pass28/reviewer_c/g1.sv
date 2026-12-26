module _pe #(parameter ID = 0, W = 8)(input clk, input [W-1:0] d, input [3:0] i, output logic [W-1:0] q); always_ff @(posedge clk) if (i < W) q[i] <= d[0] ^ ID[0]; endmodule
module g1(input clk, input [15:0] d, input [3:0] i, output [15:0] o); _pe #(0, 8) a(clk, d[7:0], i, o[7:0]); _pe #(1, 5) b(clk, d[4:0], i, o[12:8]); _pe #(2, 3) c(clk, d[2:0], i, o[15:13]); endmodule
module _q #(parameter W = 8)(input clk, input [15:0] d, input [4:0] i, output logic [15:0] q); logic [W-1:0] v; always_ff @(posedge clk) begin v <= v + d; if (i < W) v[i] <= d[1]; if (i + 1 < W) v[i + 1] <= d[2]; end assign q = v; endmodule
module g2(input clk, input [15:0] d, input [4:0] i, output [31:0] o); _q #(9) a(clk, d, i, o[15:0]); _q #(16) b(clk, d, i, o[31:16]); endmodule
module g3(input clk, input [15:0] d, input [4:0] i, output logic [15:0] o); logic [3:0] m [5]; always_ff @(posedge clk) begin for (int k = 0; k < 3; k++) if (i + k < 5) m[i + k] <= d[4*k +: 4]; end assign o = {m[0], m[1], m[2], m[4] ^ m[3]}; endmodule
module g4(input clk, input [15:0] d, input [4:0] i, output logic [15:0] o); always_ff @(posedge clk) if (i <= 16) o[15 - i] <= d[0]; endmodule
module g5(input clk, input [15:0] d, input [4:0] i, output logic [79:0] o); always_ff @(posedge clk) if (i <= 9) o[i * 8 +: 8] <= d; else if (i < 12) o[i * 8 - 16 +: 16] <= d; endmodule
module g6(input clk, input [15:0] d, input [4:0] i, output logic [79:0] o); always_ff @(posedge clk) if (i <= 9) o[79 - i * 8 -: 8] <= d; endmodule
module g7(input clk, input [15:0] d, input [4:0] i, j, output logic [15:0] o); always_ff @(posedge clk) begin automatic logic [4:0] k = i; if (k < 16) o[k] <= 0; k = j; if (i < 16) o[k] <= 1; end endmodule
module g8(input clk, input [15:0] d, input [4:0] i, j, output logic [15:0] o); logic [4:0] k; always_ff @(posedge clk) begin k <= i; if (k < 16) begin o[k] <= 0; end end endmodule
module g9(input clk, input [15:0] d, input [4:0] i, j, output logic [15:0] o); logic [4:0] k; always_ff @(posedge clk) begin k = i; if (k < 16) begin k = k + 1; o[k] <= 0; end end endmodule
module g10(input clk, input [15:0] d, input [4:0] i, j, output logic [15:0] o); function automatic logic [4:0] f(input logic [4:0] x); return x < 16 ? x : 5'd0; endfunction always_ff @(posedge clk) o[f(i)] <= d[0]; endmodule
module g11(input clk, input [15:0] d, input signed [4:0] i, output logic [15:0] o); always_ff @(posedge clk) if (i < 8) o[i + 8] <= d[0]; endmodule
module g12(input clk, input [15:0] d, input signed [4:0] i, output logic [15:0] o); always_ff @(posedge clk) if (i >= -8 && i < 8) o[i + 8] <= d[0]; endmodule

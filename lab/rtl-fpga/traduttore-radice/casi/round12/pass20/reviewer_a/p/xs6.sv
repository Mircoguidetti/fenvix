
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin o = 0; for (int i = 0; i < 8; i++) unique if (a[i]) o[i] = 1; else if (b[i]) o[i+8] = 1; end logic [31:0] z; always_comb begin z = 0; z[7:0] = a; z[15:8] = b & ~a; end assign e = z;
endmodule

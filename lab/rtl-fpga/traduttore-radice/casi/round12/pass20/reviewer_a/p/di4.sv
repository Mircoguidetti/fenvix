
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin : top o = 0; for (int i = 0; i < 8; i++) begin : lp if (a[i]) disable lp; o = o + i; end end logic [31:0] z; always_comb begin z = 0; for (int i = 0; i < 8; i++) if (!a[i]) z += i; end assign e = z;
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin : top o = 0; begin : lp for (int i = 0; i < 8; i++) begin if (a[i]) disable lp; o = o + i; end end o = o + 100; end logic [31:0] z; logic s1; always_comb begin z = 0; s1 = 0; for (int i = 0; i < 8; i++) begin s1 |= a[i]; if (!s1) z += i; end z += 100; end assign e = z;
endmodule

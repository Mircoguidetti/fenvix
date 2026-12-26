// e9 define with same as names, line continuation
`define F(a, b) begin \
   g = a; \
   g[0] = b; \
 end
module t(input [7:0] a, output logic [7:0] g, h); always_comb `F(a + 1, a[7]) assign h = {7'((a + 1) >> 1), a[7]}; endmodule

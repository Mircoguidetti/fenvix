module s35(input clk, input [31:0] a, b, output logic [31:0] q, output logic [31:0] r); // restoring divider comb loop
 always_comb begin logic [32:0] p; p = 0; q = 0; for (int i=31;i>=0;i--) begin p = {p[31:0], a[i]}; if (p >= {1'b0,b}) begin p = p - b; q[i] = 1'b1; end end r = p[31:0]; end endmodule

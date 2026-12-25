module hr(input clk, input [3:0] a); logic [3:0] r; always_ff @(posedge clk) r <= a ^ r; endmodule
module g_hier_ref(input clk, input [3:0] a, output [3:0] y, z); hr u(clk, a); hr v(clk, u.r); assign y = v.r; genvar i; for (i = 0; i < 2; i++) begin : g logic [3:0] q; always_ff @(posedge clk) q <= a + 4'(i); end assign z = g[0].q ^ g[1].q; endmodule

//# p14
module t(input clk, input [7:0] a, output logic [15:0] o); wire [7:0] w = u.k + 1; sub u(a); always_ff @(posedge clk) begin o <= {w, u.g[2].z}; end endmodule
module sub(input [7:0] a); logic [7:0] k; always @* k = a * 3; genvar i; for (i = 0; i < 4; i = i + 1) begin: g wire [7:0] z = a + i + (i > 0 ? k : 0); end endmodule

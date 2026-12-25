module hr(input clk, input [7:0] a); logic [7:0] m; always_ff @(posedge clk) m <= a; endmodule
module rf_hier_ref(input clk, input [7:0] a, output logic [7:0] q); hr u(clk, a); always_ff @(posedge clk) begin q <= u.m; if (a == 3) u.m <= 8'h1; end endmodule

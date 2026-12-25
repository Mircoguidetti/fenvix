module ga #(parameter K = 0)(input [7:0] a, output [7:0] y); if (K == 0) begin : g wire [7:0] t = a + 1; end else if (K == 1) begin : g wire [7:0] t = a - 1; end else begin : g wire [3:0] t = a[7:4]; end assign y = g.t; endmodule
module nn_gen_alternatives(input clk, input [7:0] a, output [7:0] q, r, s); ga #(0) u(a, q); ga #(1) v(a, r); ga #(2) w(a, s); endmodule

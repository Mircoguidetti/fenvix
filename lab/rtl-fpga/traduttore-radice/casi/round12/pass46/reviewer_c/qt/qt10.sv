module s2(input x, c, output logic [7:0] q); always @(x or posedge c) q = 5; endmodule
module qt10(input clk, input [3:0] a, b, input c, output logic [7:0] q [2]); logic [3:0] r; always_ff @(posedge clk) r <= a; wire w0 = |(r ^ r); wire [1:0] s = {w0, r[0]}; wire n0 = clk & ~clk; wire [1:0] cc = {n0, clk}; for (genvar i = 0; i < 2; i++) begin : g s2 u(.x(s[i]), .c(cc[i]), .q(q[i])); end endmodule

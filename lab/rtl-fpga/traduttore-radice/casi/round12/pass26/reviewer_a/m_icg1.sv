module cg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module icg1(input clk, en, te, input [7:0] d, output logic [7:0] q, p); wire g, h; cg u(clk, en, te, g); cg w(g, d[0], 1'b0, h); always_ff @(posedge g) q <= d; always_ff @(posedge h) p <= q; endmodule

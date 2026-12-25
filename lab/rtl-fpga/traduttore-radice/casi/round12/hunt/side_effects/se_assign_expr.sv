module se_assign_expr(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
  always_ff @(posedge clk) begin automatic logic [7:0] t, u; q = (t = a + b) ^ (u = t - a); r = t; s = u; if ((t = b) == 3) s = t; end
endmodule

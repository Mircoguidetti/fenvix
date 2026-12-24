module case_10000871(input clk, input [1:0] a, b, input [0:0] s, c, output [3:0] o);
  logic [1:0] t0; logic [1:0] y0; always @* begin y0 = t0; if (s[0]) begin y0 = y0 | t0; end else begin t0[0] = a[0]; end end
  assign o = {y0, t0[1], t0[0]};
endmodule

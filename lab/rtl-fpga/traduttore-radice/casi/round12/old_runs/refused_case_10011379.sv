module case_10011379(input clk, input [1:0] a, b, input [0:0] s, c, output [3:0] o);
  logic [1:0] t0; logic [1:0] y0; always @* begin if (y0[1]) begin t0[c[0]] = a[1]; end else begin t0[0] = a[0]; end if (s[0]) begin y0[0] = t0[1]; end else begin y0 = t0; end end
  assign o = {y0, t0[1], t0[0]};
endmodule

module x2(input [1:0] a, b, input s, output [3:0] o);
  logic [1:0] t0; logic [1:0] y0; always @* begin if (s) y0 = a; else y0 = y0 | t0; if (s) t0 = b; else t0 = b; end
  assign o = {y0, t0};
endmodule

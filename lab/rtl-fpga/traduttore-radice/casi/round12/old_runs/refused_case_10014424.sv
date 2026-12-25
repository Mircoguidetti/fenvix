module case_10014424(input clk, input [1:0] a, b, input [0:0] s, c, output [3:0] o);
  logic [1:0] t0; logic [1:0] y0; always @* begin if (t0[0]) begin t0[0] = a[0]; end else begin t0 = b[1:0]; end if (y0[1]) begin y0[0] = t0[1]; end else begin t0 = t0 ^ b[1:0]; end end
  assign o = {y0, t0[1], t0[0]};
endmodule

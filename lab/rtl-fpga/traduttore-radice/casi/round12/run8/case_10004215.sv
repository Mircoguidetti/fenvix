// 2 processes of 5
module case_10004215(input clk, input [3:0] a, b, input [1:0] s, c, output [7:0] o);
  logic t0 [0:1]; logic [1:0] y0; always @* begin if (s[0]) begin t0[1] = b[0]; end else begin t0[0] = a[0]; end if (y0[1]) begin y0[0] = t0[1]; end else begin y0[0] = t0[1]; end end
  logic t1 [0:1]; logic [1:0] y1; always @* begin if (s[1]) begin t1[1] = b[2]; end else begin t1[0] = a[2]; end if (y1[1]) begin y1 = y1 | {t1[1], t1[0]}; end end
  assign o = {y0, t0[1], t0[0], y1, t1[1], t1[0]};
endmodule

// 5 processes of 5
module case_10005051(input clk, input [9:0] a, b, input [4:0] s, c, output [19:0] o);
  logic t0 [0:1]; logic [1:0] y0; always @* begin if (s[0]) begin t0[c[0]] = a[1]; end else begin t0[1] = b[0]; end if (s[0]) begin y0 = {t0[1], t0[0]}; end else begin y0[0] = t0[1]; end end
  logic t1 [0:1]; logic [1:0] y1; always @* begin if (s[1]) begin t1[c[1]] = a[3]; end else begin t1[1] = b[2]; end if (s[1]) begin y1 = {t1[1], t1[0]}; end else begin y1 = y1 | {t1[1], t1[0]}; end end
  logic t2 [0:1]; logic [1:0] y2; always @* begin if (s[2]) begin t2[c[2]] = a[5]; end else begin t2[1] = b[4]; end if (s[2]) begin y2 = a[5:4]; end end
  logic t3 [0:1]; logic [1:0] y3; always @* begin if (s[3]) begin t3[c[3]] = a[7]; end else begin t3[1] = b[6]; end if (s[3]) begin y3 = a[7:6]; end else begin {t3[1], t3[0]} = a[7:6]; end end
  logic t4 [0:1]; logic [1:0] y4; always @* begin if (s[4]) begin t4[c[4]] = a[9]; end else begin t4[1] = b[8]; end if (s[4]) begin y4 = a[9:8]; end else begin {t4[1], t4[0]} = b[9:8]; end end
  assign o = {y0, t0[1], t0[0], y1, t1[1], t1[0], y2, t2[1], t2[0], y3, t3[1], t3[0], y4, t4[1], t4[0]};
endmodule

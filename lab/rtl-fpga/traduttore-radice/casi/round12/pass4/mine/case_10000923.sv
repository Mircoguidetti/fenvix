// 1 processes of 5
module case_10000923(input clk, input [1:0] a, b, input [0:0] s, c, output [3:0] o);
  logic t0 [0:1]; logic [1:0] y0; always @* begin if (s[0]) begin  end else begin t0[0] = a[0]; end if (t0[0]) begin t0[1] = b[0]; end else begin t0[1] = b[0]; end end
  assign o = {y0, t0[1], t0[0]};
endmodule

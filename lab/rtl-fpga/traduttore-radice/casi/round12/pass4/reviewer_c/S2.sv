module S2(input clk, input [3:0] a, input s, output [5:0] o);
  logic [5:0] t;
  always @* begin t[3:2] = a[1:0]; t[3:2] = {t[4],t[5]}; if (s) t[2] = a[0]; t[5:4] = a[3:2]; end
  assign o = t;
endmodule

module T2(input clk, input [3:0] a, input s, output [3:0] o);
  logic [4:0] t;
  always @* begin t[0] = a[0]; if (s) t[3:2] = a[1:0]; else t[3:2] = {t[4],t[3]}; end
  always @* t[4] = a[3];
  assign o = {t[4:2],t[0]};
endmodule

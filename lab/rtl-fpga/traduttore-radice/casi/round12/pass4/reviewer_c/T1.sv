module T1(input clk, input [3:0] a, input [1:0] s, output [5:0] o);
  logic [5:0] t; logic q;
  always @* begin t[1:0] = 0; t[3:2] = {t[4],t[3]}; if (s[1]) begin t[3:2] = a[1:0]; if (s[0]) q = t[2:0]!=0; end end
  always @* t[5:4] = a[3:2];
  assign o = {q,t[4:0]};
endmodule

module T3(input clk, input [3:0] a, input s, output [3:0] o);
  logic [3:0] t;
  always @* begin t[0] = a[0]; if (s) t[3:2] = a[2:1]; else t[3:2] = {a[3],t[3]}; end
  assign o = {t[3:2],1'b0,t[0]};
endmodule

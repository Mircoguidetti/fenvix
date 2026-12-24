module T4(input clk, input [3:0] a, input s, output [3:0] o);
  logic [3:0] t; logic q;
  always @* begin t[0] = a[0]; t[1]=1'b0; if (s) begin t[3:2] = a[2:1]; q = t[2]; end else t[3:2] = {a[3],t[3]}; end
  assign o = {t[3:2],q,t[0]};
endmodule

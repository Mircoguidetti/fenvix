module S6(input clk, input [3:0] a, input s, output [3:0] o);
  logic [3:0] t;
  always @* begin t[0] = a[0]; t[2] = t[3]; t[3] = t[1]; t[1] = a[1]; end
  assign o = t;
endmodule

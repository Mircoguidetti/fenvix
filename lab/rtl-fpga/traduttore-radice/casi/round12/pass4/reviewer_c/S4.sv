module S4(input clk, input [3:0] a, input s, output [5:0] o);
  logic [5:0] t;
  always @* begin t[2] = t[4]; t[3] = a[0]; t[4] = a[2]; end
  assign o = t;
endmodule

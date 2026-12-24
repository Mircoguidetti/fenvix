module A2c_minimo(input clk, input [3:0] a, input [3:0] b, output reg q, output [3:0] w);
  reg [3:0] t;
  always @* begin t[1:0] = b[1:0]; q = |(a & t); t[0] = a[3]; end
  assign w = t & 3;
endmodule

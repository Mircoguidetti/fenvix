module c6(input clk, input [7:0] x, input [7:0] y, input d, input [7:0] e, output reg [255:0] w);
  always @* begin w[255:8] = '0; if ({x, y, x} >= 24'd8) w[x] = d; end
  always @* w[7:0] = e;
endmodule

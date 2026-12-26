module c7(input clk, input [7:0] x, input [7:0] y, input d, input [7:0] e, output reg [255:0] w);
  always @(posedge clk) if ({x, y, x} >= 24'd8) w[x] <= d;
  always @(posedge clk) w[7:0] <= e;
endmodule

module n01(input clk, input [15:0] a, output [15:0] s);
  wire [15:0] four = 4;
  assign s = a / four;
endmodule

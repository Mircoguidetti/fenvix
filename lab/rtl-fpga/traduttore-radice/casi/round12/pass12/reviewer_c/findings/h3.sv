`define RATIO(x, a, b) \
  (((x) / (a)) \
   + ((x) / (b)))
module h3(input clk, input [3:0] a, b, output logic [3:0] y);
  always_ff @(posedge clk) y <= `RATIO({a[3:2], a[1:0]}, a, b);
endmodule

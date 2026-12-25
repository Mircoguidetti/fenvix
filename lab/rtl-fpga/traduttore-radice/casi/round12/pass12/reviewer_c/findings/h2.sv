`define RATIO(x, a, b) (((x) / (a)) + ((x) / (b)))
module h2(input clk, input [3:0] a, b, output logic [3:0] y);
  assign y = `RATIO({a[3:2], a[1:0]}, a, 4'd8);
endmodule

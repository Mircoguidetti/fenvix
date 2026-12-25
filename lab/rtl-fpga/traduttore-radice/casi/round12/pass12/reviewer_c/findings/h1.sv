`define RATIO(x, a, b) (((x) / (a)) + ((x) / (b)))
module h1(input clk, input [3:0] a, b, output logic [3:0] y, output logic [3:0] z, output logic [3:0] w);
  assign y = `RATIO({a[3:2], a[1:0]}, a, 4'd8);
  assign z = `RATIO({a[3:2], a[1:0]}, a, b);
  assign w = `RATIO(a, b, 4'd4);
endmodule

`define D(x,y) ((x)/(y))
module d5(input clk, input [7:0] a, b, output logic [7:0] y);
  assign y = `D(a,a) ^ `D(a,b);
endmodule

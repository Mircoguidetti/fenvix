// X=4'b1x01 if (X[0] == 1)
module v39(input clk, input [7:0] a, output [7:0] o);
  localparam [3:0] X = 4'b1x01; if (X[0] == 1) assign o=a; else assign o=~a;
endmodule

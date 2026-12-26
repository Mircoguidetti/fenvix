// X=2'bx1 if (X || 0)
module v20(input clk, input [7:0] a, output [7:0] o);
  localparam [1:0] X = 2'bx1; if (X || 0) assign o=a; else assign o=~a;
endmodule

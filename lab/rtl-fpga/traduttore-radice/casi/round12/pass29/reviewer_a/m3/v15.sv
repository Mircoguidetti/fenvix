// X=2'bx1 if (!X)
module v15(input clk, input [7:0] a, output [7:0] o);
  localparam [1:0] X = 2'bx1; if (!X) assign o=a; else assign o=~a;
endmodule

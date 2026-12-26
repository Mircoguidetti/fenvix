// X=1'bx if (X || 0)
module v7(input clk, input [7:0] a, output [7:0] o);
  localparam X = 1'bx; if (X || 0) assign o=a; else assign o=~a;
endmodule

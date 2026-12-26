// X=1'bx if (X ? 1 : 0)
module v11(input clk, input [7:0] a, output [7:0] o);
  localparam X = 1'bx; if (X ? 1 : 0) assign o=a; else assign o=~a;
endmodule

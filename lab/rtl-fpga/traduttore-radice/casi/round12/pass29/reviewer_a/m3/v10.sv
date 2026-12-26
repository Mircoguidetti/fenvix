// X=1'bx if (^X)
module v10(input clk, input [7:0] a, output [7:0] o);
  localparam X = 1'bx; if (^X) assign o=a; else assign o=~a;
endmodule

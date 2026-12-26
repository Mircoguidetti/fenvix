// X=1'bz if (X + 1 > 0)
module v53(input clk, input [7:0] a, output [7:0] o);
  localparam X = 1'bz; if (X + 1 > 0) assign o=a; else assign o=~a;
endmodule

// X=1'bz if (~X)
module v50(input clk, input [7:0] a, output [7:0] o);
  localparam X = 1'bz; if (~X) assign o=a; else assign o=~a;
endmodule

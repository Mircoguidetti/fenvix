// X=1'bz if (X <= 3)
module v54(input clk, input [7:0] a, output [7:0] o);
  localparam X = 1'bz; if (X <= 3) assign o=a; else assign o=~a;
endmodule

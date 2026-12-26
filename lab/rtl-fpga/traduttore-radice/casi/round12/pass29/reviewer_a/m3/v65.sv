// X=2'bxx if (X ? 1 : 0)
module v65(input clk, input [7:0] a, output [7:0] o);
  localparam [1:0] X = 2'bxx; if (X ? 1 : 0) assign o=a; else assign o=~a;
endmodule

// if: (x != 6'd3) == 1'b0
module w91(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  if ((P[9:4] != 6'd3) == 1'b0) assign o=a; else assign o=~a;
endmodule

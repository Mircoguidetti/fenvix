// if: $clog2(x) == 2
module w124(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  if ($clog2(P[9:4]) == 2) assign o=a; else assign o=~a;
endmodule

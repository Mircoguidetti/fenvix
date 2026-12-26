// if: (x & 6'd48) != 0
module w19(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  if ((P[9:4] & 6'd48) != 0) assign o=a; else assign o=~a;
endmodule

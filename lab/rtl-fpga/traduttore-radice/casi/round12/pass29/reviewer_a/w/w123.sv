// tern: $countones(x) == 2
module w123(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  localparam int K = ($countones(P[9:4]) == 2) ? 7 : 9; assign o = a + 8'(K);
endmodule

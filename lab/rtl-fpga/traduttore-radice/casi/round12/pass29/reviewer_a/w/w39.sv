// tern: 6'(x) == 3
module w39(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  localparam int K = (6'(P[9:4]) == 3) ? 7 : 9; assign o = a + 8'(K);
endmodule

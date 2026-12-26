// lp: (x + 1) == 4
module w11(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  localparam bit K = ((P[9:4] + 1) == 4) ? 1 : 0; assign o = K ? a : ~a;
endmodule

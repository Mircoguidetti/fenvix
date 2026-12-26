// lp: (x & 6'd15) == 3
module w23(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  localparam bit K = ((P[9:4] & 6'd15) == 3) ? 1 : 0; assign o = K ? a : ~a;
endmodule

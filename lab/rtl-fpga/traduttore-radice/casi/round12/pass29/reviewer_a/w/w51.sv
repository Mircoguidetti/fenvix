// tern: (N == 0 ? x : 6'd0) == 6'd3
module w51(input clk, input [7:0] a, output [7:0] o);
 localparam [7:0] P = 8'h35; localparam int N = 0;
 function automatic logic [5:0] f(input logic [5:0] v); return v; endfunction
  localparam int K = ((N == 0 ? P[9:4] : 6'd0) == 6'd3) ? 7 : 9; assign o = a + 8'(K);
endmodule

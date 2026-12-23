module real_time_literal(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam time T = 1.5ns; always @(posedge clk) q <= T + d;
endmodule


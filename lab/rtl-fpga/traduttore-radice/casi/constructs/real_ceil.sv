module real_ceil(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam integer M = $ceil(7.2 / 2) + $floor(3.9); always @(posedge clk) q <= M + d;
endmodule


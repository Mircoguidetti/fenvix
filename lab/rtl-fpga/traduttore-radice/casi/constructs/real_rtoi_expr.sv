module real_rtoi_expr(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real R = 2.9; always @(posedge clk) q <= $rtoi(R * 3) + d;
endmodule


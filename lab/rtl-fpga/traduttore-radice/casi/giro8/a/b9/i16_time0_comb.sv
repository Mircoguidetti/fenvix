module i16_time0_comb(input clk, input [3:0] a, output reg [3:0] q, output [3:0] y); reg [3:0] t = 4'd6; assign y = t ^ a; always @(posedge clk) begin t <= y; q <= y; end endmodule

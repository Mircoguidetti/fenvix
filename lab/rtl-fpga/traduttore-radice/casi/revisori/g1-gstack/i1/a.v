`default_nettype none
module s(input wire clk, input wire [3:0] x, output wire [3:0] y); reg [3:0] k; always @(posedge clk) k <= x; assign y = k; endmodule

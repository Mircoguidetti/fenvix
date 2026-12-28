// l6 implicit net initial
module t(input clk, input [3:0] a, output [3:0] y); wire [3:0] w = a + 1; logic [3:0] r = w; always_ff @(posedge clk) r <= r + 1; assign y = r; endmodule

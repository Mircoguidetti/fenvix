module t(input clk, input rst, input [3:0] x, output [3:0] z); wire [3:0] w; wire [3:0] v; assign v[3:0] = x; assign w = v; reg [3:0] m; always @(posedge clk) m <= w; assign z = m; endmodule

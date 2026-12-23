module t(input clk, input [3:0] x, output [3:0] z); wire [3:0] w; assign w[1:0] = x[3:2]; assign w[3:2] = x[1:0] ^ 2'd1; reg [3:0] m; always @(posedge clk) m <= w; assign z = m;  endmodule

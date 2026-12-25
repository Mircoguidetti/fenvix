module t(input clk, input [1:0] a, b, input [7:0] d, input we, output [7:0] o); reg [7:0] m [0:7]; always @(posedge clk) if (we) m[a+b] <= d; assign o = m[a*b]; endmodule

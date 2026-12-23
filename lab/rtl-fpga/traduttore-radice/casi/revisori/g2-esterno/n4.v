module t(input clk, input [3:0] x, output [3:0] z); reg [3:0] m; wire a, b; assign {a,b} = x[1:0]; always @(posedge clk) m <= {x[1:0],b,a}; assign z = m; endmodule

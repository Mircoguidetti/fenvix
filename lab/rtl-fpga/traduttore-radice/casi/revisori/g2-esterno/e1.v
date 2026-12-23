module t(input clk, input a, input [1:0] x, output [3:0] y); reg [3:0] n; initial n = 4'd9; always @(posedge clk) if (a) n[1:0] <= x; assign y = n; endmodule

module t(input clk, input [2:0] n, input [1:0] b, output reg [8:1] q, output [1:0] y); always @(posedge clk) q[n -: 2]<=b; assign y=q[n+:2]; endmodule

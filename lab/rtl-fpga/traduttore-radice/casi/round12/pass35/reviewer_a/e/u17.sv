module t(input clk, input [3:0] a, output reg [3:0] y); tri [3:0] b; assign b=a[0]?a:'z; assign b=a[0]?'z:~a; always @(posedge clk) y<=b; endmodule

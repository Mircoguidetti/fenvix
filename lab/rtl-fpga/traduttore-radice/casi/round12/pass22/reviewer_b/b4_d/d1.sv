module t(input clk, input a, output y, output y1, output reg y2); wire #3 w; assign w=a; assign y=w; wire #2 v=~a; assign y1=v; always @(posedge clk) y2<=w; endmodule

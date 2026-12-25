module t(input clk, input signed [31:0] v, input signed [40:0] q, input [71:0] n, input [63:0] m, output signed [7:0] y1, output signed [11:0] y2, output signed [7:0] y3, output [7:0] y4);
 assign y1 = v >>> n; assign y2 = q >>> n; assign y3 = 8'(v >>> {40'd0, n[4:0]}); assign y4 = 8'(q >>> m);
endmodule

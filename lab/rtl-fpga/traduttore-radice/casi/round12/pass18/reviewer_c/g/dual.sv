module t(input clk, input [3:0] a, output [7:0] q); reg [3:0] p, n; always @(posedge clk) p <= a; always @(negedge clk) n <= p ^ a; assign q = {n, p}; endmodule

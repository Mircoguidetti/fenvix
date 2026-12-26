//# i
module t(input clk, input [7:0] a, output [7:0] o); reg [7:0] q; wire [7:0] n = q + 1; always @(posedge clk or posedge a[7]) if (a[7]) q <= 0; else q <= n; assign o = q; endmodule

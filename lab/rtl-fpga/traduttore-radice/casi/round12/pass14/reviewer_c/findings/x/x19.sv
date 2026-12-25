module x19(input clk, c, input [7:0] a, b, output [7:0] o); logic [3:0][7:0] m; assign o = m[b[1:0]]; always_ff @(posedge clk) m[a[1:0] + 1] <= b; endmodule

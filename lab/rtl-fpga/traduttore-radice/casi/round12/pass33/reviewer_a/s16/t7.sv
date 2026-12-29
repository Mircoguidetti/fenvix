module t(input clk, input [3:0] a, output [3:0] y); for (genvar i=0;i<4;i++) begin : g reg r; initial r = i & 1; always @(posedge clk) r <= a[i] ^ r; assign y[i] = r; end endmodule

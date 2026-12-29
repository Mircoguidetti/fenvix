
module t(input clk, input [6:0] d, output [6:0] q);
real z [0:1][0:2]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
always_latch if (d[0]) z[0][1] = d*1.5;
endmodule

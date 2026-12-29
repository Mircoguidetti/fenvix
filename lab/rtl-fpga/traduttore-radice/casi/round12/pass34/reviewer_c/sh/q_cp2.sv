
module t(input clk, input [6:0] d, output [6:0] q);
int z [$]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
int y  [$]; assign z[0] = y[0];
endmodule

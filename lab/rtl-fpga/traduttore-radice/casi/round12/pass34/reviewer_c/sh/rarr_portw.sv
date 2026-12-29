
module pw(output real o [0:1]); endmodule
module t(input clk, input [6:0] d, output [6:0] q);
real z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
pw u(z);
endmodule

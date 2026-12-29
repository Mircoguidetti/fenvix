
module pp(output real o); initial o = 7*1.5; endmodule
module t(input clk, input [6:0] d, output [6:0] q);
real z [0:1][0:2]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
pp u(z[0][1]);
endmodule

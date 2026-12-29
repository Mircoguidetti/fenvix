
module t(input clk, input [6:0] d, output [6:0] q);
chandle z [0:1]; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
chandle y  [0:1]; assign z = d[0] ? y : z;
endmodule

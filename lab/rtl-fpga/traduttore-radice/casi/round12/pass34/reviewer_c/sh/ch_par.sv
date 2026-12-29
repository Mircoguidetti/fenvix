
module t(input clk, input [6:0] d, output [6:0] q);
chandle z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
chandle y ; always_ff @(posedge clk) z <= y;
endmodule

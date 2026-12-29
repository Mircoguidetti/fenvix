class K; int a; endclass
module t(input clk, input [6:0] d, output [6:0] q);
K z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
always_ff @(posedge clk) z <= null;
endmodule

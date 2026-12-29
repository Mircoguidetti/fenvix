
module t(input clk, input [6:0] d, output [6:0] q);
real z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
assign z = d*1.5; always @(posedge clk) $display("%p", z);
endmodule

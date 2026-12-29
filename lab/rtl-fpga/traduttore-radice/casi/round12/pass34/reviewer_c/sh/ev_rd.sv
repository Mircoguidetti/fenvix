
module t(input clk, input [6:0] d, output [6:0] q);
event z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
assign z = cc; wire b = z == z; logic [6:0] r2; always @(posedge clk) r2 <= {7{b}};
endmodule

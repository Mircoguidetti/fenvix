interface ii; real f; endinterface
module sub(input [6:0] i, output [6:0] o); assign o = i; endmodule
module sr(input [6:0] i, output real o); assign o = i; endmodule
module t(input clk, input [6:0] d, output [6:0] q);
real v; logic [6:0] r = 1; always @(posedge clk) r <= d; assign v = d * 1.5; assign q = r;
endmodule

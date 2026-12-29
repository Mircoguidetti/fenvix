
module t(input clk, input [6:0] d, output [6:0] q);
event z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
task tk; z = cc; endtask always @(posedge clk) tk;
endmodule

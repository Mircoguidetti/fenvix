
module t(input clk, input [6:0] d, output [6:0] q);
chandle z; logic [6:0] r = 1; always @(posedge clk) r <= d; assign q = r;
task tk; z = null; endtask always @(posedge clk) tk;
endmodule

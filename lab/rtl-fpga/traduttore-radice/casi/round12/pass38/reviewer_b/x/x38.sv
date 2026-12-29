
module x38(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [7:0] h, y; always_ff @(negedge clk) h <= a; always_ff @(posedge clk) y <= h; assign q = clk ? y : h; assign r = 0;
endmodule

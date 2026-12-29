
module x13(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic signed [7:0] x, y; assign x = a, y = b; assign q = x >= 0 ? x : -x; assign r = x * y + 32'sd5 - (x >>> 2);
endmodule

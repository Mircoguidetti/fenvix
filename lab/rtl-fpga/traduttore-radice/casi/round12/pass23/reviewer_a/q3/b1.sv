//# b1
module t(input clk, input [7:0] a, output logic [31:0] o); byte b; assign b = a; assign o = a ^ 32'(b >>> 1); endmodule

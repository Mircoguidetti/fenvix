//# m10
module t(input clk, input [7:0] a, output logic [31:0] o); wire [31:0] x = a * 32'h01010101; assign o = x / (a[0] ? 7 : 3) + x % 10 - (x >> a[4:0]) + $signed(x) / -5; endmodule

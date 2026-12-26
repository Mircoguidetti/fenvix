
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [-1:-4] x; assign x = a[3:0]; assign o = x[-2] + 2 * x[-3 +: 2]; assign e = a[2] + 2 * a[2:1];
endmodule

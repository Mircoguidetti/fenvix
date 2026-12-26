
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire x = a[0], y = b[0]; always_comb if (x + y) o = 1; else o = 0; assign e = x ^ y;
endmodule

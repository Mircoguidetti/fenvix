
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb if (a[3:0] == 4'bx) o = 1; else o = 2; assign e = 2;
endmodule

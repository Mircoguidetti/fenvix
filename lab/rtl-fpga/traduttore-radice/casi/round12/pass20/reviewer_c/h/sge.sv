module t_sge(input clk, input [7:0] a, input signed [7:0] s, output [5:0] o); assign o = {s >= 0, s > a, $signed(a) > s, s < 4'sd3, s + a > 0, s[7:4] > 4'sd0}; endmodule

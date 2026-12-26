
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] g, bn; assign g = a ^ (a >> 1); always_comb for (int i = 0; i < 8; i++) bn[i] = ^(g >> i); assign o = bn; assign e = a;
endmodule

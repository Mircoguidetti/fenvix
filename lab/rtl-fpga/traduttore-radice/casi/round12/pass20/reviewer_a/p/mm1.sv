
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4]; assign m = '{a, b, s, q}; assign o = m.or() ^ m.and(); assign e = (a | b | 8'(s) | 8'(q)) ^ (a & b & s & q);
endmodule

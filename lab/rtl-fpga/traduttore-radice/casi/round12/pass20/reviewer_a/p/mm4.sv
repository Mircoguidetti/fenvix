
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [2], n [2]; assign m = '{a, b}; assign n = '{s, q}; assign o = {m != n, m == n}; assign e = {a} == s && b == {q} ? 1 : 2;
endmodule

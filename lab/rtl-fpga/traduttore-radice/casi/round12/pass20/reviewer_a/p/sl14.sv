
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [2], n [2]; always_comb begin m = '{a, b}; n = '{a, s}; end assign o = m == n; assign e = b == s;
endmodule

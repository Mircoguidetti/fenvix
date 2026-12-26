
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4]; always_comb begin m = '{4{a}}; m[2:3] = '{b, s}; end assign o = {m[0], m[1], m[2], m[3]}; assign e = {a, a, b, s};
endmodule

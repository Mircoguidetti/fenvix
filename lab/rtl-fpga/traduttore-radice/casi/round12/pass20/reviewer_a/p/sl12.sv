
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4]; logic [7:0] n [2]; always_comb begin m = '{a, b, s, q}; n = m[1:2]; end assign o = {n[0], n[1]}; assign e = {b, s[7:0]};
endmodule

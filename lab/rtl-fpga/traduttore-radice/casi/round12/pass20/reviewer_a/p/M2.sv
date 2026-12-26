`define BODY logic [7:0] v [3]; always_comb begin v = '{a, b, s}; v = '{q, v[0], v[1]}; end assign o = {v[0], v[1], v[2]}; assign e = {q, a, b};
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule

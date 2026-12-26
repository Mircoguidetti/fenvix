
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [3:0]; always_comb begin m = '{a, b, s, q}; o = 0; foreach (m[i]) o = o * 5 + m[i]; end assign e = ((a * 32'd5 + b) * 5 + m[1]) * 5 + m[0];
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [3:0] m [2]; always_comb begin m[0] = a; m[1] = b; end assign o = m[c]; assign e = c ? {{28{b[3]}}, b[3:0]} : {{28{a[3]}}, a[3:0]};
endmodule

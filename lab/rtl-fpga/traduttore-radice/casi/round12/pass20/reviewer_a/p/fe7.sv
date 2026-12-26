
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [0:3]; always_comb begin m = '{a, b, s, q}; o = 0; foreach (m[i]) if (m[i] == 0) break; else o = o + 1; end assign e = a == 0 ? 0 : b == 0 ? 1 : s == 0 ? 2 : q == 0 ? 3 : 4;
endmodule

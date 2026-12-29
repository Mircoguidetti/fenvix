module m #(parameter int K=1)(input [2:0] a, input [0:15] v, output y); assign y = v[a + K]; endmodule
module t(input clk, input [2:0] a, input [0:15] v, output [1:0] y); m #(1) i(a, v, y[0]); m #(5) j(a, v, y[1]); endmodule

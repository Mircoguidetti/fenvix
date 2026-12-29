module m #(parameter logic signed [2:0] K = 0)(input signed [2:0] n, input [7:-8] w, output y); assign y = w[n + K]; endmodule
module t(input clk, input signed [2:0] n, input [15:0] v, output [2:0] y); m #(0) i(n, v, y[0]); m #(3) j(n, v, y[1]); m #(-4) k(n, v, y[2]); endmodule

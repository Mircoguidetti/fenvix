module t(input clk, input [3:0] a, output y); wire [1:0][1:0] w; assign w = a; function f(input x); f = x ^ w[0][0]; endfunction assign y = f(w[0][1]); endmodule

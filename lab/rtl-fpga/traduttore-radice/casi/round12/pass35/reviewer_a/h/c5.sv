module t(input [7:0] a, c, input b, output y); wire [1:0][3:0] m; assign m=a; function f(input x); f = x ^ m[1][3]; endfunction assign y=f(m[1][0]); endmodule

module t(input [7:0] a, c, input b, output reg y); wire [3:0] m [0:1]; assign m[1]=a; assign m[0]=c; function f(input x); f = x ^ m[1][3]; endfunction always @* y=f(m[1][0]); endmodule
